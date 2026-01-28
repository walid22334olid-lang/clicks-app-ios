import 'package:cloud_firestore/cloud_firestore.dart';

class ChatModel {
  final String id;
  final String chatType; // 'one-to-one', 'group', 'channel'
  final List<String> participants;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final String? lastMessageSenderId;
  final Map<String, int> unreadCount; // userId -> unread count
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? groupName; // For group chats
  final String? groupIcon; // For group chats
  final String? groupDescription; // For group chats
  final List<String>? groupAdmins; // For group chats
  final String? channelName; // For channels
  final String? channelIcon; // For channels
  final String? channelDescription; // For channels
  final String? channelOwnerId; // For channels
  final bool isArchived;
  final bool isMuted;
  final bool isPinned;

  ChatModel({
    required this.id,
    required this.chatType,
    required this.participants,
    this.lastMessage,
    this.lastMessageTime,
    this.lastMessageSenderId,
    required this.unreadCount,
    required this.createdAt,
    required this.updatedAt,
    this.groupName,
    this.groupIcon,
    this.groupDescription,
    this.groupAdmins,
    this.channelName,
    this.channelIcon,
    this.channelDescription,
    this.channelOwnerId,
    this.isArchived = false,
    this.isMuted = false,
    this.isPinned = false,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'chatType': chatType,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.toIso8601String(),
      'lastMessageSenderId': lastMessageSenderId,
      'unreadCount': unreadCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'groupName': groupName,
      'groupIcon': groupIcon,
      'groupDescription': groupDescription,
      'groupAdmins': groupAdmins,
      'channelName': channelName,
      'channelIcon': channelIcon,
      'channelDescription': channelDescription,
      'channelOwnerId': channelOwnerId,
      'isArchived': isArchived,
      'isMuted': isMuted,
      'isPinned': isPinned,
    };
  }

  // Create from Map
  factory ChatModel.fromMap(Map<String, dynamic> map) {
    return ChatModel(
      id: map['id'] ?? '',
      chatType: map['chatType'] ?? 'one-to-one',
      participants: List<String>.from(map['participants'] ?? []),
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null 
          ? DateTime.parse(map['lastMessageTime']) 
          : null,
      lastMessageSenderId: map['lastMessageSenderId'],
      unreadCount: Map<String, int>.from(map['unreadCount'] ?? {}),
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      groupName: map['groupName'],
      groupIcon: map['groupIcon'],
      groupDescription: map['groupDescription'],
      groupAdmins: map['groupAdmins'] != null 
          ? List<String>.from(map['groupAdmins']) 
          : null,
      channelName: map['channelName'],
      channelIcon: map['channelIcon'],
      channelDescription: map['channelDescription'],
      channelOwnerId: map['channelOwnerId'],
      isArchived: map['isArchived'] ?? false,
      isMuted: map['isMuted'] ?? false,
      isPinned: map['isPinned'] ?? false,
    );
  }

  // Create from Firestore DocumentSnapshot
  factory ChatModel.fromSnapshot(DocumentSnapshot snapshot) {
    final data = snapshot.data() as Map<String, dynamic>;
    return ChatModel.fromMap(data);
  }

  // Copy with method
  ChatModel copyWith({
    String? id,
    String? chatType,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    Map<String, int>? unreadCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? groupName,
    String? groupIcon,
    String? groupDescription,
    List<String>? groupAdmins,
    String? channelName,
    String? channelIcon,
    String? channelDescription,
    String? channelOwnerId,
    bool? isArchived,
    bool? isMuted,
    bool? isPinned,
  }) {
    return ChatModel(
      id: id ?? this.id,
      chatType: chatType ?? this.chatType,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      unreadCount: unreadCount ?? this.unreadCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      groupName: groupName ?? this.groupName,
      groupIcon: groupIcon ?? this.groupIcon,
      groupDescription: groupDescription ?? this.groupDescription,
      groupAdmins: groupAdmins ?? this.groupAdmins,
      channelName: channelName ?? this.channelName,
      channelIcon: channelIcon ?? this.channelIcon,
      channelDescription: channelDescription ?? this.channelDescription,
      channelOwnerId: channelOwnerId ?? this.channelOwnerId,
      isArchived: isArchived ?? this.isArchived,
      isMuted: isMuted ?? this.isMuted,
      isPinned: isPinned ?? this.isPinned,
    );
  }
}
