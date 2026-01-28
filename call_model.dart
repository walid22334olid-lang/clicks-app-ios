import 'package:cloud_firestore/cloud_firestore.dart';

class CallModel {
  final String id;
  final String callerId;
  final String receiverId;
  final String callType; // 'voice' or 'video'
  final String callStatus; // 'ringing', 'answered', 'ended', 'missed', 'rejected'
  final DateTime startTime;
  final DateTime? endTime;
  final int? duration; // in seconds
  final Map<String, dynamic>? offer; // WebRTC offer
  final Map<String, dynamic>? answer; // WebRTC answer
  final List<Map<String, dynamic>>? iceCandidates; // ICE candidates
  final bool isGroupCall;
  final List<String>? participants; // For group calls

  CallModel({
    required this.id,
    required this.callerId,
    required this.receiverId,
    required this.callType,
    required this.callStatus,
    required this.startTime,
    this.endTime,
    this.duration,
    this.offer,
    this.answer,
    this.iceCandidates,
    this.isGroupCall = false,
    this.participants,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'callerId': callerId,
      'receiverId': receiverId,
      'callType': callType,
      'callStatus': callStatus,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'duration': duration,
      'offer': offer,
      'answer': answer,
      'iceCandidates': iceCandidates,
      'isGroupCall': isGroupCall,
      'participants': participants,
    };
  }

  // Create from Map
  factory CallModel.fromMap(Map<String, dynamic> map) {
    return CallModel(
      id: map['id'] ?? '',
      callerId: map['callerId'] ?? '',
      receiverId: map['receiverId'] ?? '',
      callType: map['callType'] ?? 'voice',
      callStatus: map['callStatus'] ?? 'ringing',
      startTime: DateTime.parse(map['startTime']),
      endTime: map['endTime'] != null ? DateTime.parse(map['endTime']) : null,
      duration: map['duration'],
      offer: map['offer'],
      answer: map['answer'],
      iceCandidates: map['iceCandidates'] != null
          ? List<Map<String, dynamic>>.from(map['iceCandidates'])
          : null,
      isGroupCall: map['isGroupCall'] ?? false,
      participants: map['participants'] != null
          ? List<String>.from(map['participants'])
          : null,
    );
  }

  // Create from Firestore DocumentSnapshot
  factory CallModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return CallModel.fromMap(data);
  }

  // Copy with method
  CallModel copyWith({
    String? id,
    String? callerId,
    String? receiverId,
    String? callType,
    String? callStatus,
    DateTime? startTime,
    DateTime? endTime,
    int? duration,
    Map<String, dynamic>? offer,
    Map<String, dynamic>? answer,
    List<Map<String, dynamic>>? iceCandidates,
    bool? isGroupCall,
    List<String>? participants,
  }) {
    return CallModel(
      id: id ?? this.id,
      callerId: callerId ?? this.callerId,
      receiverId: receiverId ?? this.receiverId,
      callType: callType ?? this.callType,
      callStatus: callStatus ?? this.callStatus,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      duration: duration ?? this.duration,
      offer: offer ?? this.offer,
      answer: answer ?? this.answer,
      iceCandidates: iceCandidates ?? this.iceCandidates,
      isGroupCall: isGroupCall ?? this.isGroupCall,
      participants: participants ?? this.participants,
    );
  }
}
