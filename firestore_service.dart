import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/message_model.dart';
import '../models/chat_model.dart';
import '../models/user_model.dart';
import '../config/app_constants.dart';
import 'encryption_service.dart';

class FirestoreService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final EncryptionService _encryption = EncryptionService.instance;
  final Uuid _uuid = const Uuid();

  // Create or get one-to-one chat
  Future<ChatModel?> createOrGetChat(String currentUserId, String otherUserId) async {
    try {
      // Check if chat already exists
      final existingChat = await _firestore
          .collection(AppConstants.chatsCollection)
          .where('chatType', isEqualTo: 'one-to-one')
          .where('participants', arrayContains: currentUserId)
          .get();

      for (var doc in existingChat.docs) {
        final chat = ChatModel.fromSnapshot(doc);
        if (chat.participants.contains(otherUserId)) {
          return chat;
        }
      }

      // Create new chat if doesn't exist
      final chatId = _uuid.v4();
      final now = DateTime.now();
      
      final newChat = ChatModel(
        id: chatId,
        chatType: 'one-to-one',
        participants: [currentUserId, otherUserId],
        unreadCount: {currentUserId: 0, otherUserId: 0},
        createdAt: now,
        updatedAt: now,
      );

      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .set(newChat.toMap());

      return newChat;
    } catch (e) {
      debugPrint('Error creating/getting chat: $e');
      return null;
    }
  }

  // Create group chat
  Future<ChatModel?> createGroupChat({
    required String creatorId,
    required List<String> memberIds,
    required String groupName,
    String? groupIcon,
    String? groupDescription,
  }) async {
    try {
      final chatId = _uuid.v4();
      final now = DateTime.now();
      
      final participants = [creatorId, ...memberIds];
      final unreadCount = {for (var id in participants) id: 0};

      final newGroup = ChatModel(
        id: chatId,
        chatType: 'group',
        participants: participants,
        unreadCount: unreadCount,
        createdAt: now,
        updatedAt: now,
        groupName: groupName,
        groupIcon: groupIcon,
        groupDescription: groupDescription,
        groupAdmins: [creatorId],
      );

      await _firestore
          .collection(AppConstants.groupsCollection)
          .doc(chatId)
          .set(newGroup.toMap());

      return newGroup;
    } catch (e) {
      debugPrint('Error creating group: $e');
      return null;
    }
  }

  // Create channel
  Future<ChatModel?> createChannel({
    required String ownerId,
    required String channelName,
    String? channelIcon,
    String? channelDescription,
  }) async {
    try {
      final chatId = _uuid.v4();
      final now = DateTime.now();

      final newChannel = ChatModel(
        id: chatId,
        chatType: 'channel',
        participants: [ownerId],
        unreadCount: {ownerId: 0},
        createdAt: now,
        updatedAt: now,
        channelName: channelName,
        channelIcon: channelIcon,
        channelDescription: channelDescription,
        channelOwnerId: ownerId,
      );

      await _firestore
          .collection(AppConstants.channelsCollection)
          .doc(chatId)
          .set(newChannel.toMap());

      return newChannel;
    } catch (e) {
      debugPrint('Error creating channel: $e');
      return null;
    }
  }

  // Send message
  Future<bool> sendMessage({
    required String chatId,
    required String senderId,
    String? receiverId,
    required String content,
    required String messageType,
    String? mediaUrl,
    String? thumbnailUrl,
    Map<String, dynamic>? metadata,
    String? replyToMessageId,
    int? selfDestructTimer,
  }) async {
    try {
      // Encrypt message content
      final encryptedContent = await _encryption.encryptMessage(content);

      final messageId = _uuid.v4();
      final now = DateTime.now();

      DateTime? selfDestructAt;
      if (selfDestructTimer != null) {
        selfDestructAt = now.add(Duration(seconds: selfDestructTimer));
      }

      final message = MessageModel(
        id: messageId,
        chatId: chatId,
        senderId: senderId,
        receiverId: receiverId,
        encryptedContent: encryptedContent,
        messageType: messageType,
        timestamp: now,
        mediaUrl: mediaUrl,
        thumbnailUrl: thumbnailUrl,
        metadata: metadata,
        replyToMessageId: replyToMessageId,
        selfDestructTimer: selfDestructTimer,
        selfDestructAt: selfDestructAt,
      );

      // Save message to Firestore
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .set(message.toMap());

      // Update chat's last message
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({
        'lastMessage': encryptedContent,
        'lastMessageTime': now.toIso8601String(),
        'lastMessageSenderId': senderId,
        'updatedAt': now.toIso8601String(),
      });

      // Increment unread count for other participants
      final chatDoc = await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .get();
      
      if (chatDoc.exists) {
        final chat = ChatModel.fromSnapshot(chatDoc);
        final updatedUnreadCount = Map<String, int>.from(chat.unreadCount);
        
        for (var participantId in chat.participants) {
          if (participantId != senderId) {
            updatedUnreadCount[participantId] = (updatedUnreadCount[participantId] ?? 0) + 1;
          }
        }

        await _firestore
            .collection(AppConstants.chatsCollection)
            .doc(chatId)
            .update({'unreadCount': updatedUnreadCount});
      }

      return true;
    } catch (e) {
      debugPrint('Error sending message: $e');
      return false;
    }
  }

  // Get messages stream
  Stream<List<MessageModel>> getMessagesStream(String chatId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .doc(chatId)
        .collection(AppConstants.messagesCollection)
        .orderBy('timestamp', descending: true)
        .limit(AppConstants.messagesPerPage)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromSnapshot(doc))
            .toList());
  }

  // Get chats stream
  Stream<List<ChatModel>> getChatsStream(String userId) {
    return _firestore
        .collection(AppConstants.chatsCollection)
        .where('participants', arrayContains: userId)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ChatModel.fromSnapshot(doc))
            .toList());
  }

  // Mark message as read
  Future<void> markMessageAsRead(String chatId, String messageId, String userId) async {
    try {
      final now = DateTime.now();
      
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .update({
        'isRead': true,
        'readAt': now.toIso8601String(),
      });

      // Reset unread count for this user
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({
        'unreadCount.$userId': 0,
      });
    } catch (e) {
      debugPrint('Error marking message as read: $e');
    }
  }

  // Mark message as delivered
  Future<void> markMessageAsDelivered(String chatId, String messageId) async {
    try {
      final now = DateTime.now();
      
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .update({
        'isDelivered': true,
        'deliveredAt': now.toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error marking message as delivered: $e');
    }
  }

  // Delete message
  Future<bool> deleteMessage(String chatId, String messageId) async {
    try {
      final now = DateTime.now();
      
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .update({
        'isDeleted': true,
        'deletedAt': now.toIso8601String(),
        'encryptedContent': await _encryption.encryptMessage('This message was deleted'),
      });

      return true;
    } catch (e) {
      debugPrint('Error deleting message: $e');
      return false;
    }
  }

  // Add reaction to message
  Future<void> addReaction(String chatId, String messageId, String reaction) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .update({
        'reactions': FieldValue.arrayUnion([reaction]),
      });
    } catch (e) {
      debugPrint('Error adding reaction: $e');
    }
  }

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (doc.exists) {
        return UserModel.fromSnapshot(doc);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting user: $e');
      return null;
    }
  }

  // Search users by phone number
  Future<List<UserModel>> searchUsersByPhone(String phoneNumber) async {
    try {
      final snapshot = await _firestore
          .collection(AppConstants.usersCollection)
          .where('phoneNumber', isEqualTo: phoneNumber)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromSnapshot(doc))
          .toList();
    } catch (e) {
      debugPrint('Error searching users: $e');
      return [];
    }
  }

  // Update typing status
  Future<void> updateTypingStatus(String chatId, String userId, bool isTyping) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({
        'typingUsers.$userId': isTyping,
      });
    } catch (e) {
      debugPrint('Error updating typing status: $e');
    }
  }

  // Archive chat
  Future<void> archiveChat(String chatId, bool archive) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({'isArchived': archive});
    } catch (e) {
      debugPrint('Error archiving chat: $e');
    }
  }

  // Mute chat
  Future<void> muteChat(String chatId, bool mute) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({'isMuted': mute});
    } catch (e) {
      debugPrint('Error muting chat: $e');
    }
  }

  // Pin chat
  Future<void> pinChat(String chatId, bool pin) async {
    try {
      await _firestore
          .collection(AppConstants.chatsCollection)
          .doc(chatId)
          .update({'isPinned': pin});
    } catch (e) {
      debugPrint('Error pinning chat: $e');
    }
  }
}
