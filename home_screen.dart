import 'package:flutter/material.dart';
import '../../config/app_theme.dart';
import 'chats_tab.dart';
import 'status_tab.dart';
import 'calls_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _tabs = [
    const ChatsTab(),
    const StatusTab(),
    const CallsTab(),
  ];

  final List<String> _titles = [
    'Chats',
    'Status',
    'Calls',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Navigate to search screen
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'new_group':
                  // Navigate to create group
                  break;
                case 'new_channel':
                  // Navigate to create channel
                  break;
                case 'settings':
                  // Navigate to settings
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'new_group',
                child: Row(
                  children: [
                    Icon(Icons.group_add, color: AppTheme.mediumGray),
                    SizedBox(width: 12),
                    Text('New Group'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'new_channel',
                child: Row(
                  children: [
                    Icon(Icons.campaign, color: AppTheme.mediumGray),
                    SizedBox(width: 12),
                    Text('New Channel'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    Icon(Icons.settings, color: AppTheme.mediumGray),
                    SizedBox(width: 12),
                    Text('Settings'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.circle_outlined),
            activeIcon: Icon(Icons.circle),
            label: 'Status',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.call_outlined),
            activeIcon: Icon(Icons.call),
            label: 'Calls',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              onPressed: () {
                // Navigate to new chat/contact selection
              },
              backgroundColor: AppTheme.primaryBlue,
              child: const Icon(Icons.chat, color: Colors.white),
            )
          : _currentIndex == 1
              ? FloatingActionButton(
                  onPressed: () {
                    // Navigate to create status
                  },
                  backgroundColor: AppTheme.primaryBlue,
                  child: const Icon(Icons.camera_alt, color: Colors.white),
                )
              : null,
    );
  }
}
