import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/call_model.dart';
import '../config/app_constants.dart';

class WebRTCService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  MediaStream? _remoteStream;
  String? _currentCallId;
  bool _isCallActive = false;
  bool _isMuted = false;
  bool _isVideoEnabled = true;

  // Getters
  MediaStream? get localStream => _localStream;
  MediaStream? get remoteStream => _remoteStream;
  bool get isCallActive => _isCallActive;
  bool get isMuted => _isMuted;
  bool get isVideoEnabled => _isVideoEnabled;
  String? get currentCallId => _currentCallId;

  // ICE servers configuration
  final Map<String, dynamic> _configuration = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {'urls': 'stun:stun2.l.google.com:19302'},
    ],
    'sdpSemantics': 'unified-plan',
  };

  // Media constraints
  final Map<String, dynamic> _mediaConstraints = {
    'audio': true,
    'video': {
      'mandatory': {
        'minWidth': '640',
        'minHeight': '480',
        'minFrameRate': '30',
      },
      'facingMode': 'user',
      'optional': [],
    }
  };

  // Initialize WebRTC
  Future<void> initialize() async {
    try {
      _peerConnection = await createPeerConnection(_configuration);
      
      _peerConnection!.onIceCandidate = (RTCIceCandidate candidate) {
        _onIceCandidate(candidate);
      };

      _peerConnection!.onTrack = (RTCTrackEvent event) {
        if (event.streams.isNotEmpty) {
          _remoteStream = event.streams[0];
          notifyListeners();
        }
      };

      _peerConnection!.onConnectionState = (RTCPeerConnectionState state) {
        debugPrint('Connection state: $state');
        if (state == RTCPeerConnectionState.RTCPeerConnectionStateDisconnected ||
            state == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
            state == RTCPeerConnectionState.RTCPeerConnectionStateClosed) {
          endCall();
        }
      };
    } catch (e) {
      debugPrint('Error initializing WebRTC: $e');
    }
  }

  // Start voice call
  Future<String?> startVoiceCall(String callerId, String receiverId) async {
    try {
      // Get local audio stream only
      _localStream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': false,
      });

      // Add tracks to peer connection
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      // Create call document in Firestore
      final callId = _uuid.v4();
      _currentCallId = callId;

      final call = CallModel(
        id: callId,
        callerId: callerId,
        receiverId: receiverId,
        callType: AppConstants.callTypeVoice,
        callStatus: AppConstants.callStatusRinging,
        startTime: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.callsCollection)
          .doc(callId)
          .set(call.toMap());

      // Create and send offer
      await _createOffer(callId);

      _isCallActive = true;
      notifyListeners();

      return callId;
    } catch (e) {
      debugPrint('Error starting voice call: $e');
      return null;
    }
  }

  // Start video call
  Future<String?> startVideoCall(String callerId, String receiverId) async {
    try {
      // Get local audio and video stream
      _localStream = await navigator.mediaDevices.getUserMedia(_mediaConstraints);

      // Add tracks to peer connection
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      // Create call document in Firestore
      final callId = _uuid.v4();
      _currentCallId = callId;

      final call = CallModel(
        id: callId,
        callerId: callerId,
        receiverId: receiverId,
        callType: AppConstants.callTypeVideo,
        callStatus: AppConstants.callStatusRinging,
        startTime: DateTime.now(),
      );

      await _firestore
          .collection(AppConstants.callsCollection)
          .doc(callId)
          .set(call.toMap());

      // Create and send offer
      await _createOffer(callId);

      _isCallActive = true;
      _isVideoEnabled = true;
      notifyListeners();

      return callId;
    } catch (e) {
      debugPrint('Error starting video call: $e');
      return null;
    }
  }

  // Answer call
  Future<void> answerCall(String callId, bool isVideoCall) async {
    try {
      _currentCallId = callId;

      // Get local stream
      if (isVideoCall) {
        _localStream = await navigator.mediaDevices.getUserMedia(_mediaConstraints);
      } else {
        _localStream = await navigator.mediaDevices.getUserMedia({
          'audio': true,
          'video': false,
        });
      }

      // Add tracks to peer connection
      _localStream!.getTracks().forEach((track) {
        _peerConnection!.addTrack(track, _localStream!);
      });

      // Get call document
      final callDoc = await _firestore
          .collection(AppConstants.callsCollection)
          .doc(callId)
          .get();

      if (callDoc.exists) {
        final call = CallModel.fromSnapshot(callDoc);

        // Set remote description from offer
        if (call.offer != null) {
          await _peerConnection!.setRemoteDescription(
            RTCSessionDescription(
              call.offer!['sdp'],
              call.offer!['type'],
            ),
          );

          // Create and send answer
          await _createAnswer(callId);

          // Update call status
          await _firestore
              .collection(AppConstants.callsCollection)
              .doc(callId)
              .update({
            'callStatus': AppConstants.callStatusAnswered,
          });

          _isCallActive = true;
          _isVideoEnabled = isVideoCall;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error answering call: $e');
    }
  }

  // Create offer
  Future<void> _createOffer(String callId) async {
    try {
      RTCSessionDescription offer = await _peerConnection!.createOffer();
      await _peerConnection!.setLocalDescription(offer);

      // Save offer to Firestore
      await _firestore
          .collection(AppConstants.callsCollection)
          .doc(callId)
          .update({
        'offer': {
          'sdp': offer.sdp,
          'type': offer.type,
        },
      });

      // Listen for answer
      _listenForAnswer(callId);
    } catch (e) {
      debugPrint('Error creating offer: $e');
    }
  }

  // Create answer
  Future<void> _createAnswer(String callId) async {
    try {
      RTCSessionDescription answer = await _peerConnection!.createAnswer();
      await _peerConnection!.setLocalDescription(answer);

      // Save answer to Firestore
      await _firestore
          .collection(AppConstants.callsCollection)
          .doc(callId)
          .update({
        'answer': {
          'sdp': answer.sdp,
          'type': answer.type,
        },
      });
    } catch (e) {
      debugPrint('Error creating answer: $e');
    }
  }

  // Listen for answer
  void _listenForAnswer(String callId) {
    _firestore
        .collection(AppConstants.callsCollection)
        .doc(callId)
        .snapshots()
        .listen((snapshot) async {
      if (snapshot.exists) {
        final call = CallModel.fromSnapshot(snapshot);
        
        if (call.answer != null && _peerConnection != null) {
          await _peerConnection!.setRemoteDescription(
            RTCSessionDescription(
              call.answer!['sdp'],
              call.answer!['type'],
            ),
          );
        }

        // Process ICE candidates
        if (call.iceCandidates != null) {
          for (var candidateMap in call.iceCandidates!) {
            if (candidateMap['candidate'] != null) {
              RTCIceCandidate candidate = RTCIceCandidate(
                candidateMap['candidate'],
                candidateMap['sdpMid'],
                candidateMap['sdpMLineIndex'],
              );
              await _peerConnection!.addCandidate(candidate);
            }
          }
        }
      }
    });
  }

  // Handle ICE candidate
  void _onIceCandidate(RTCIceCandidate candidate) async {
    if (_currentCallId != null) {
      try {
        await _firestore
            .collection(AppConstants.callsCollection)
            .doc(_currentCallId)
            .update({
          'iceCandidates': FieldValue.arrayUnion([
            {
              'candidate': candidate.candidate,
              'sdpMid': candidate.sdpMid,
              'sdpMLineIndex': candidate.sdpMLineIndex,
            }
          ]),
        });
      } catch (e) {
        debugPrint('Error adding ICE candidate: $e');
      }
    }
  }

  // Toggle mute
  void toggleMute() {
    if (_localStream != null) {
      final audioTrack = _localStream!.getAudioTracks().first;
      audioTrack.enabled = !audioTrack.enabled;
      _isMuted = !audioTrack.enabled;
      notifyListeners();
    }
  }

  // Toggle video
  void toggleVideo() {
    if (_localStream != null) {
      final videoTracks = _localStream!.getVideoTracks();
      if (videoTracks.isNotEmpty) {
        final videoTrack = videoTracks.first;
        videoTrack.enabled = !videoTrack.enabled;
        _isVideoEnabled = videoTrack.enabled;
        notifyListeners();
      }
    }
  }

  // Switch camera (front/back)
  Future<void> switchCamera() async {
    if (_localStream != null) {
      final videoTrack = _localStream!.getVideoTracks().first;
      await Helper.switchCamera(videoTrack);
      notifyListeners();
    }
  }

  // Reject call
  Future<void> rejectCall(String callId) async {
    try {
      await _firestore
          .collection(AppConstants.callsCollection)
          .doc(callId)
          .update({
        'callStatus': AppConstants.callStatusRejected,
        'endTime': DateTime.now().toIso8601String(),
      });

      await _cleanup();
    } catch (e) {
      debugPrint('Error rejecting call: $e');
    }
  }

  // End call
  Future<void> endCall() async {
    if (_currentCallId != null) {
      try {
        final callDoc = await _firestore
            .collection(AppConstants.callsCollection)
            .doc(_currentCallId)
            .get();

        if (callDoc.exists) {
          final call = CallModel.fromSnapshot(callDoc);
          final duration = DateTime.now().difference(call.startTime).inSeconds;

          await _firestore
              .collection(AppConstants.callsCollection)
              .doc(_currentCallId)
              .update({
            'callStatus': AppConstants.callStatusEnded,
            'endTime': DateTime.now().toIso8601String(),
            'duration': duration,
          });
        }
      } catch (e) {
        debugPrint('Error ending call: $e');
      }
    }

    await _cleanup();
  }

  // Cleanup resources
  Future<void> _cleanup() async {
    try {
      // Stop local stream
      if (_localStream != null) {
        _localStream!.getTracks().forEach((track) {
          track.stop();
        });
        await _localStream!.dispose();
        _localStream = null;
      }

      // Stop remote stream
      if (_remoteStream != null) {
        _remoteStream!.getTracks().forEach((track) {
          track.stop();
        });
        await _remoteStream!.dispose();
        _remoteStream = null;
      }

      // Close peer connection
      if (_peerConnection != null) {
        await _peerConnection!.close();
        await _peerConnection!.dispose();
        _peerConnection = null;
      }

      _currentCallId = null;
      _isCallActive = false;
      _isMuted = false;
      _isVideoEnabled = true;

      notifyListeners();
    } catch (e) {
      debugPrint('Error cleaning up: $e');
    }
  }

  // Listen for incoming calls
  Stream<CallModel> listenForIncomingCalls(String userId) {
    return _firestore
        .collection(AppConstants.callsCollection)
        .where('receiverId', isEqualTo: userId)
        .where('callStatus', isEqualTo: AppConstants.callStatusRinging)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return CallModel.fromSnapshot(snapshot.docs.first);
      }
      throw Exception('No incoming calls');
    });
  }

  // Get call history
  Future<List<CallModel>> getCallHistory(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.callsCollection)
          .where('participants', arrayContains: userId)
          .orderBy('startTime', descending: true)
          .limit(50)
          .get();

      return snapshot.docs
          .map((doc) => CallModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      debugPrint('Error getting call history: $e');
      return [];
    }
  }

  @override
  void dispose() {
    _cleanup();
    super.dispose();
  }
}
