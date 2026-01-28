import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:uuid/uuid.dart';
import '../config/app_constants.dart';

class StorageService extends ChangeNotifier {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  double _uploadProgress = 0.0;
  bool _isUploading = false;

  double get uploadProgress => _uploadProgress;
  bool get isUploading => _isUploading;

  // Upload profile picture
  Future<String?> uploadProfilePicture(File file, String userId) async {
    try {
      _setUploading(true);
      
      final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child(AppConstants.profilePicturesPath)
          .child(fileName);

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      _setUploading(false);
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading profile picture: $e');
      _setUploading(false);
      return null;
    }
  }

  // Upload chat media (image, video, file)
  Future<String?> uploadChatMedia(File file, String chatId, String mediaType) async {
    try {
      _setUploading(true);
      
      final fileExtension = file.path.split('.').last;
      final fileName = '${_uuid.v4()}.$fileExtension';
      final ref = _storage
          .ref()
          .child(AppConstants.chatMediaPath)
          .child(chatId)
          .child(fileName);

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      _setUploading(false);
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading chat media: $e');
      _setUploading(false);
      return null;
    }
  }

  // Upload voice message
  Future<String?> uploadVoiceMessage(File file, String chatId) async {
    try {
      _setUploading(true);
      
      final fileName = '${_uuid.v4()}.m4a';
      final ref = _storage
          .ref()
          .child(AppConstants.voiceMessagesPath)
          .child(chatId)
          .child(fileName);

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      _setUploading(false);
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading voice message: $e');
      _setUploading(false);
      return null;
    }
  }

  // Upload story/status
  Future<String?> uploadStory(File file, String userId, String mediaType) async {
    try {
      _setUploading(true);
      
      final fileExtension = file.path.split('.').last;
      final fileName = '${_uuid.v4()}.$fileExtension';
      final ref = _storage
          .ref()
          .child(AppConstants.storiesPath)
          .child(userId)
          .child(fileName);

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      _setUploading(false);
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading story: $e');
      _setUploading(false);
      return null;
    }
  }

  // Upload group icon
  Future<String?> uploadGroupIcon(File file, String groupId) async {
    try {
      _setUploading(true);
      
      final fileName = '${groupId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child(AppConstants.groupIconsPath)
          .child(fileName);

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      _setUploading(false);
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading group icon: $e');
      _setUploading(false);
      return null;
    }
  }

  // Upload channel icon
  Future<String?> uploadChannelIcon(File file, String channelId) async {
    try {
      _setUploading(true);
      
      final fileName = '${channelId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = _storage
          .ref()
          .child(AppConstants.channelIconsPath)
          .child(fileName);

      final uploadTask = ref.putFile(file);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      _setUploading(false);
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading channel icon: $e');
      _setUploading(false);
      return null;
    }
  }

  // Upload from bytes (for web or processed images)
  Future<String?> uploadFromBytes(
    Uint8List bytes,
    String path,
    String fileName,
  ) async {
    try {
      _setUploading(true);
      
      final ref = _storage.ref().child(path).child(fileName);
      final uploadTask = ref.putData(bytes);

      uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
        _uploadProgress = snapshot.bytesTransferred / snapshot.totalBytes;
        notifyListeners();
      });

      await uploadTask;
      final downloadUrl = await ref.getDownloadURL();

      _setUploading(false);
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading from bytes: $e');
      _setUploading(false);
      return null;
    }
  }

  // Delete file from storage
  Future<bool> deleteFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      await ref.delete();
      return true;
    } catch (e) {
      debugPrint('Error deleting file: $e');
      return false;
    }
  }

  // Get file metadata
  Future<FullMetadata?> getFileMetadata(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      return await ref.getMetadata();
    } catch (e) {
      debugPrint('Error getting file metadata: $e');
      return null;
    }
  }

  // Download file
  Future<Uint8List?> downloadFile(String fileUrl) async {
    try {
      final ref = _storage.refFromURL(fileUrl);
      return await ref.getData();
    } catch (e) {
      debugPrint('Error downloading file: $e');
      return null;
    }
  }

  // Set uploading state
  void _setUploading(bool value) {
    _isUploading = value;
    if (!value) {
      _uploadProgress = 0.0;
    }
    notifyListeners();
  }

  // Reset progress
  void resetProgress() {
    _uploadProgress = 0.0;
    _isUploading = false;
    notifyListeners();
  }
}
