import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import '../widgets/paw_rescue_logo.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  /// Official group GitHub repository URL.
  static const String githubUrl = 'https://github.com/wanystyles/ICT602-GROUP-PROJECT';

  Future<void> _openGitHubRepository(BuildContext context) async {
    final uri = Uri.parse(githubUrl);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not open the GitHub URL on this device.'),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to launch browser for the GitHub URL.'),
        ),
      );
    }
  }

  Future<void> _copyGitHubUrl(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: githubUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('GitHub URL copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Paw Rescue'),
      ),
      body: ResponsiveBody(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // App Identity Header
              const Center(
                child: PawRescueLogo(size: 82, borderRadius: 20),
              ),
              const SizedBox(height: 14),
              const Text(
                'Paw Rescue',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.darkTeal,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Version 1.0.0  •  ICT602 Mobile Technology',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 20),

              // Application Information Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'About the Application',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Paw Rescue is a crowdsourced stray animal reporting and rescue monitoring mobile application. It enables community members to report injured strays, abandoned pets, trapped animals, lost pets, suspected cruelty, and wildlife in distress so rescuers and shelters can respond quickly.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade800,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Development Team Card
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Development Team',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 8),
                      Divider(height: 1),
                      _DeveloperTile(
                        name: 'MUHAMMAD FARIS AIMAN BIN RAIEE (2024409966)',
                        role: 'Flutter UI, Authentication, Profile & About',
                      ),
                      Divider(height: 1),
                      _DeveloperTile(
                        name: 'NUR SYAZWANI BINTI ZAINOR (2024207102)',
                        role: 'GPS Location, Rescue Map & Case Reporting',
                      ),
                      Divider(height: 1),
                      _DeveloperTile(
                        name: 'NURUL SYAZWANI ROSLI (2024409782)',
                        role: 'Server-Side Web Admin Panel & MySQL Database',
                      ),
                      Divider(height: 1),
                      _DeveloperTile(
                        name: 'ANIS NATASYA BINTI MOHAMAD NASIR (2023466258)',
                        role: 'System Integration, Testing & Documentation',
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Clickable GitHub URL Card
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTeal,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.code,
                          color: AppTheme.primaryTeal,
                        ),
                      ),
                      title: const Text(
                        'Application Website (GitHub)',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          githubUrl,
                          style: TextStyle(
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                            decorationColor: Colors.blue,
                          ),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.open_in_new,
                        color: Colors.blue,
                      ),
                      onTap: () => _openGitHubRepository(context),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _openGitHubRepository(context),
                              icon: const Icon(Icons.public, size: 18),
                              label: const Text('Visit GitHub Page'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          IconButton.outlined(
                            tooltip: 'Copy GitHub URL',
                            onPressed: () => _copyGitHubUrl(context),
                            icon: const Icon(Icons.copy, size: 18),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Copyright Statement
              Card(
                color: AppTheme.surfaceBg,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        'Copyright Notice',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '© 2026–2027 Paw Rescue Development Team. All rights reserved.\nDeveloped for ICT602 Mobile Technology Group Project.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade700,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeveloperTile extends StatelessWidget {
  final String name;
  final String role;

  const _DeveloperTile({
    required this.name,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const CircleAvatar(
        radius: 18,
        backgroundColor: AppTheme.lightTeal,
        child: Icon(Icons.person, size: 18, color: AppTheme.primaryTeal),
      ),
      title: Text(
        name,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(role),
    );
  }
}
