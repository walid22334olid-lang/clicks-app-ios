import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class StatusTab extends StatelessWidget {
  const StatusTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        // My Status
        ListTile(
          leading: Stack(
            children: [
              const CircleAvatar(
                radius: 28,
                backgroundColor: AppTheme.lightGray,
                child: Icon(Icons.person, color: AppTheme.mediumGray),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: AppTheme.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.add,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          title: const Text(
            'My Status',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: const Text('Tap to add status update'),
          onTap: () {
            // Navigate to create status
          },
        ),
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text(
            'Recent updates',
            style: TextStyle(
              color: AppTheme.mediumGray,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        // Status list would go here
        Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              children: [
                Icon(
                  Icons.circle_outlined,
                  size: 80,
                  color: AppTheme.mediumGray.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'No recent updates',
                  style: TextStyle(
                    fontSize: 18,
                    color: AppTheme.mediumGray.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
