import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/app_theme.dart';
import '../../config/app_constants.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // Support functions
  Future<void> _launchEmail() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: AppConstants.supportEmail,
      query: 'subject=${AppConstants.supportSubject}',
    );
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    }
  }

  Future<void> _launchFacebook() async {
    final String fbUrl = 'https://www.facebook.com/${AppConstants.facebookSupport}';
    final Uri url = Uri.parse(fbUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('المساعدة والدعم'),
        content: const Text('كيف يمكننا مساعدتك اليوم؟ اختر وسيلة التواصل المفضلة لديك:'),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _launchEmail();
            },
            icon: const Icon(Icons.email),
            label: const Text('البريد الإلكتروني'),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _launchFacebook();
            },
            icon: const Icon(Icons.facebook),
            label: const Text('فيسبوك'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // User Profile Header
          _buildProfileHeader(),
          const Divider(),

          // 1. Account
          _buildSettingsTile(
            icon: Icons.person_outline,
            title: 'الحساب',
            onTap: () {},
          ),

          // 2. Linked Devices
          _buildSettingsTile(
            icon: Icons.devices,
            title: 'الأجهزة المرتبطة',
            onTap: () {},
          ),

          const Divider(),

          // 3. Appearance (Theme)
          _buildSettingsTile(
            icon: Icons.palette_outlined,
            title: 'المظهر',
            subtitle: 'فاتح / داكن',
            onTap: () {},
          ),

          // 4. Chats
          _buildSettingsTile(
            icon: Icons.chat_outlined,
            title: 'الدردشات',
            subtitle: 'الخلفيات، سجل الدردشات',
            onTap: () {},
          ),

          // 5. Stories
          _buildSettingsTile(
            icon: Icons.circle_outlined,
            title: 'القصص',
            onTap: () {},
          ),

          const Divider(),

          // 6. Notifications
          _buildSettingsTile(
            icon: Icons.notifications_none,
            title: 'الإشعارات',
            onTap: () {},
          ),

          // 7. Privacy
          _buildSettingsTile(
            icon: Icons.lock_outline,
            title: 'الخصوصية والأمان',
            onTap: () {},
          ),

          // 8. Backups
          _buildSettingsTile(
            icon: Icons.backup_outlined,
            title: 'النسخ الاحتياطي',
            subtitle: 'آخر نسخة: اليوم 10:00 ص',
            onTap: () {},
          ),

          const Divider(),

          // 9. Data Usage
          _buildSettingsTile(
            icon: Icons.data_usage,
            title: 'استخدام البيانات والتخزين',
            onTap: () {},
          ),

          // 10. Payments
          _buildSettingsTile(
            icon: Icons.payment,
            title: 'المدفوعات',
            onTap: () {},
          ),

          const Divider(),

          // 11. Help & Support (Your Info)
          _buildSettingsTile(
            icon: Icons.help_outline,
            title: 'المساعدة',
            subtitle: 'تواصل مع المطور، الأسئلة الشائعة',
            onTap: () => _showSupportDialog(context),
          ),

          // 12. Invite Friends
          _buildSettingsTile(
            icon: Icons.person_add_alt,
            title: 'ادعُ أصدقاءك',
            onTap: () {},
          ),

          const SizedBox(height: 20),
          
          // App Version Info
          Center(
            child: Text(
              'CLICKS for iPhone\nVersion ${AppConstants.appVersion}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 35,
            backgroundColor: AppTheme.primaryBlue,
            child: Icon(Icons.person, size: 40, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'اسم المستخدم',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  'متوفر',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.qr_code, color: AppTheme.primaryBlue),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.darkNavy),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
