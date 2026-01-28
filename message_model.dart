import 'package:cloud_firestore/cloud_firestore.dart';

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String? receiverId; // For one-to-one chats
  final String encryptedContent; // Encrypted message content
  final String messageType; // text, image, video, audio, voice, file, location, sticker
  final DateTime timestamp;
  final bool isRead;
  final DateTime? readAt;
  final bool isDelivered;
  final DateTime? deliveredAt;
  final String? mediaUrl; // For media messages
  final String? thumbnailUrl; // For video/image thumbnails
  final Map<String, dynamic>? metadata; // Additional data (file size, duration, etc.)
  final String? replyToMessageId; // For reply functionality
  final bool isDeleted;
  final DateTime? deletedAt;
  final int? selfDestructTimer; // In seconds, null means no self-destruct
  final DateTime? selfDestructAt; // When message should be deleted
  final List<String>? reactions; // Emoji reactions
  final bool isEdited;
  final DateTime? editedAt;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.receiverId,
    required this.encryptedContent,
    required this.messageType,
    required this.timestamp,
    this.isRead = false,
    this.readAt,
    this.isDelivered = false,
    this.deliveredAt,
    this.mediaUrl,
    this.thumbnailUrl,
    this.metadata,
    this.replyToMessageId,
    this.isDeleted = false,
    this.deletedAt,
    this.selfDestructTimer,
    this.selfDestructAt,
    this.reactions,
    this.isEdited = false,
    this.editedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'encryptedContent': encryptedContent,
      'messageType': messageType,
      'timestamp': timestamp.toIso8601String(),
      'isRead': isRead,
      'readAt': readAt?.toIso8601String(),
      'isDelivered': isDelivered,
      'deliveredAt': deliveredAt?.toIso8601String(),
      'mediaUrl': mediaUrl,
      'thumbnailUrl': thumbnailUrl,
      'metadata': metadata,
      'replyToMessageId': replyToMessageId,
      'isDeleted': isDeleted,
      'deletedAt': deletedAt?.toIso8601String(),
      'selfDestructTimer': selfDestructTimer,
      'selfDestructAt': selfDestructAt?.toIso8601String(),
      'reactions': reactions,
      'isEdited': isEdited,
      'editedAt': editedAt?.toIso8601String(),
    };
  }

  // Create from Map
  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] ?? '',
      chatId: map['chatId'] ?? '',
      senderId: map['senderId'] ?? '',
      receiverId: map['receiverId'],
      encryptedContent: map['encryptedContent'] ?? '',
      messageType: map['messageType'] ?? 'text',
      timestamp: DateTime.parse(map['timestamp']),
      isRead: map['isRead'] ?? false,
      readAt: map['readAt'] != null ? DateTime.parse(map['readAt']) : null,
      isDelivered: map['isDelivered'] ?? false,
      deliveredAt: map['deliveredAt'] != null ? DateTime.parse(map['deliveredAt']) : null,
      mediaUrl: map['mediaUrl'],
      thumbnailUrl: map['thumbnailUrl'],
      metadata: map['metadata'],
      replyToMessageId: map['replyToMessageId'],
      isDeleted: map['isDeleted'] ?? false,
      deletedAt: map['deletedAt'] != null ? DateTime.parse(map['deletedAt']) : null,
      selfDestructTimer: map['selfDestructTimer'],
      selfDestructAt: map['selfDestructAt'] != null ? DateTime.parse(map['selfDestructAt']) : null,
      reactions: map['reactions'] != null ? List<String>.from(map['reactions']) : null,
      isEdited: map['isEdited'] ?? false,
      editedAt: map['editedAt'] != null ? DateTime.parse(map['editedAt']) : null,
    );
  }

  // Create from Firestore DocumentSnapshot
  factory MessageModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return MessageModel.fromMap(data);
  }

  // Copy with method
  MessageModel copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? receiverId,
    String? encryptedContent,
    String? messageType,
    DateTime? timestamp,
    bool? isRead,
    DateTime? readAt,
    bool? isDelivered,
    DateTime? deliveredAt,
    String? mediaUrl,
    String? thumbnailUrl,
    Map<String, dynamic>? metadata,
    String? replyToMessageId,
    bool? isDeleted,
    DateTime? deletedAt,
    int? selfDestructTimer,
    DateTime? selfDestructAt,
    List<String>? reactions,
    bool? isEdited,
    DateTime? editedAt,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      receiverId: receiverId ?? this.receiverId,
      encryptedContent: encryptedContent ?? this.encryptedContent,
      messageType: messageType ?? this.messageType,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      readAt: readAt ?? this.readAt,
      isDelivered: isDelivered ?? this.isDelivered,
      deliveredAt: deliveredAt ?? this.deliveredAt,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      metadata: metadata ?? this.metadata,
      replyToMessageId: replyToMessageId ?? this.replyToMessageId,
      isDeleted: isDeleted ?? this.isDeleted,
      deletedAt: deletedAt ?? this.deletedAt,
      selfDestructTimer: selfDestructTimer ?? this.selfDestructTimer,
      selfDestructAt: selfDestructAt ?? this.selfDestructAt,
      reactions: reactions ?? this.reactions,
      isEdited: isEdited ?? this.isEdited,
      editedAt: editedAt ?? this.editedAt,
    );
  }
}
