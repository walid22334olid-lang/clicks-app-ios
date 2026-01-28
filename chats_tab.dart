import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../services/encryption_service.dart';
import '../../models/chat_model.dart';
import '../../config/app_theme.dart';
import 'package:timeago/timeago.dart' as timeago;

class ChatsTab extends StatelessWidget {
  const ChatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final firestoreService = Provider.of<FirestoreService>(context);
    final currentUserId = authService.currentUser?.uid;

    if (currentUserId == null) {
      return const Center(child: Text('Not authenticated'));
    }

    return StreamBuilder<List<ChatModel>>(
      stream: firestoreService.getChatsStream(currentUserId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final chats = snapshot.data ?? [];

        if (chats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 80,
                  color: AppTheme.mediumGray.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No chats yet',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.mediumGray.withOpacity(0.7),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Start a conversation by tapping the + button',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.mediumGray.withOpacity(0.6),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chat = chats[index];
            return ChatListItem(chat: chat, currentUserId: currentUserId);
          },
        );
      },
    );
  }
}

class ChatListItem extends StatelessWidget {
  final ChatModel chat;
  final String currentUserId;

  const ChatListItem({
    super.key,
    required this.chat,
    required this.currentUserId,
  });

  Future<String> _getDecryptedMessage(String encryptedMessage) async {
    try {
      return await EncryptionService.instance.decryptMessage(encryptedMessage);
    } catch (e) {
      return 'New message';
    }
  }

  String _getChatTitle(ChatModel chat) {
    if (chat.chatType == 'group') {
      return chat.groupName ?? 'Group Chat';
    } else if (chat.chatType == 'channel') {
      return chat.channelName ?? 'Channel';
    } else {
      // For one-to-one, get other user's name
      return 'User'; // This should fetch from Firestore
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = chat.unreadCount[currentUserId] ?? 0;

    return Dismissible(
      key: Key(chat.id),
      background: Container(
        color: AppTheme.primaryBlue,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.archive, color: Colors.white),
      ),
      secondaryBackground: Container(
        color: AppTheme.errorRed,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Archive chat
          return true;
        } else {
          // Delete chat - show confirmation
          return await showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Delete Chat'),
              content: const Text('Are you sure you want to delete this chat?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Delete', style: TextStyle(color: AppTheme.errorRed)),
                ),
              ],
            ),
          );
        }
      },
      child: ListTile(
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: AppTheme.primaryBlue,
          child: Text(
            _getChatTitle(chat)[0].toUpperCase(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          _getChatTitle(chat),
          style: TextStyle(
            fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
            fontSize: 16,
          ),
        ),
        subtitle: FutureBuilder<String>(
          future: chat.lastMessage != null
              ? _getDecryptedMessage(chat.lastMessage!)
              : Future.value('No messages yet'),
          builder: (context, snapshot) {
            return Text(
              snapshot.data ?? 'Loading...',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: unreadCount > 0 ? AppTheme.darkNavy : AppTheme.mediumGray,
                fontWeight: unreadCount > 0 ? FontWeight.w600 : FontWeight.normal,
              ),
            );
          },
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (chat.lastMessageTime != null)
              Text(
                timeago.format(chat.lastMessageTime!),
                style: TextStyle(
                  fontSize: 12,
                  color: unreadCount > 0 ? AppTheme.primaryBlue : AppTheme.mediumGray,
                  fontWeight: unreadCount > 0 ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            if (unreadCount > 0) ...[
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  unreadCount > 99 ? '99+' : unreadCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            if (chat.isPinned)
              const Icon(
                Icons.push_pin,
                size: 16,
                color: AppTheme.mediumGray,
              ),
          ],
        ),
        onTap: () {
          // Navigate to chat screen
          // Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(chat: chat)));
        },
      ),
    );
  }
}
