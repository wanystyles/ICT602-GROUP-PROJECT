import 'package:material_ui/material_ui.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/server_settings_dialog.dart';
import 'about_screen.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  final UserModel user;
  final bool isServerConnected;
  final Future<void> Function() onServerConfigChanged;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.isServerConnected,
    required this.onServerConfigChanged,
  });

  Future<void> _confirmAndLogout(BuildContext context) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        title: const Text('Log Out'),
        content: const Text(
          'Are you sure you want to log out of Paw Rescue?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.dangerRed,
            ),
            child: const Text('Log Out'),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    await AuthService.logout();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About Paw Rescue',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
        ],
      ),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Identity Header Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: AppTheme.primaryTeal,
                        child: Text(
                          user.initials,
                          style: const TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user.fullName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '@${user.username}',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTeal,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          user.role,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.darkTeal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Rescue Stats Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: _ProfileStatItem(
                          label: 'Total Reports',
                          value: user.totalReports.toString(),
                        ),
                      ),
                      Container(
                        height: 42,
                        width: 1,
                        color: AppTheme.cardBorder,
                      ),
                      Expanded(
                        child: _ProfileStatItem(
                          label: 'Animals Rescued',
                          value: user.animalsRescued.toString(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // User Account Details Card
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.badge_outlined,
                        color: AppTheme.primaryTeal,
                      ),
                      title: const Text('Full Name'),
                      subtitle: Text(user.fullName),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.alternate_email,
                        color: AppTheme.primaryTeal,
                      ),
                      title: const Text('Username'),
                      subtitle: Text(user.username),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.email_outlined,
                        color: AppTheme.primaryTeal,
                      ),
                      title: const Text('Email Address'),
                      subtitle: Text(
                        user.email.isNotEmpty ? user.email : 'Not provided',
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.calendar_today_outlined,
                        color: AppTheme.primaryTeal,
                      ),
                      title: const Text('Member Since'),
                      subtitle: Text(user.memberSince),
                    ),
                    const Divider(height: 1),
                    const ListTile(
                      leading: Icon(
                        Icons.verified_user_outlined,
                        color: Colors.green,
                      ),
                      title: Text('Session Status'),
                      subtitle: Text('Active (Saved on this device)'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Server Settings & About Card
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(
                        isServerConnected
                            ? Icons.cloud_done_outlined
                            : Icons.dns_outlined,
                        color: isServerConnected
                            ? Colors.green.shade700
                            : AppTheme.primaryTeal,
                      ),
                      title: const Text(
                        'Server Connection (PHP + MySQL)',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        isServerConnected
                            ? 'Connected to remote server'
                            : 'Offline Demo — tap to configure XAMPP / Server URL',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () async {
                        await showServerSettingsDialog(context);
                        await onServerConfigChanged();
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.info_outline,
                        color: AppTheme.primaryTeal,
                      ),
                      title: const Text(
                        'About Paw Rescue',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Developer details, copyright & GitHub repository',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AboutScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Logout Button
              ElevatedButton.icon(
                onPressed: () => _confirmAndLogout(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.dangerRed,
                ),
                icon: const Icon(Icons.logout),
                label: const Text('LOGOUT'),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStatItem extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileStatItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryTeal,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}
