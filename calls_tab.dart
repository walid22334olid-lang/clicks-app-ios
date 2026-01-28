import 'package:flutter/material.dart';
import '../../config/app_theme.dart';

class CallsTab extends StatelessWidget {
  const CallsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.call_outlined,
            size: 80,
            color: AppTheme.mediumGray.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No calls yet',
            style: TextStyle(
              fontSize: 18,
              color: AppTheme.mediumGray.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Make your first call by tapping on a contact',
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
}
