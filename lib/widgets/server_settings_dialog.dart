import 'package:material_ui/material_ui.dart';

import '../config/api_config.dart';
import '../theme/app_theme.dart';

/// Lets the user configure and test the PHP + MySQL API endpoint URL at runtime.
Future<void> showServerSettingsDialog(BuildContext context) async {
  final currentUrl = await ApiConfig.getBaseUrl();
  if (!context.mounted) return;

  final controller = TextEditingController(text: currentUrl);

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      bool testing = false;
      bool? isConnected;
      String? statusMessage;

      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Row(
              children: [
                Icon(Icons.dns_outlined, color: AppTheme.primaryTeal),
                SizedBox(width: 10),
                Expanded(child: Text('Server Connection')),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enter your PHP + MySQL API base URL (from XAMPP or web host).',
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'API Base URL',
                      hintText: 'http://127.0.0.1/paw_rescue/api',
                      prefixIcon: Icon(Icons.link),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Examples:\n'
                    '• Web / Windows: http://127.0.0.1/paw_rescue/api\n'
                    '• Android Emulator: http://10.0.2.2/paw_rescue/api\n'
                    '• Real Phone (Wi-Fi): http://<PC-IP>/paw_rescue/api',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                  if (statusMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isConnected == true
                            ? Colors.green.shade50
                            : Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isConnected == true
                              ? Colors.green.shade300
                              : Colors.orange.shade300,
                        ),
                      ),
                      child: Text(
                        statusMessage!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: isConnected == true
                              ? Colors.green.shade900
                              : Colors.orange.shade900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: testing
                    ? null
                    : () async {
                        setDialogState(() {
                          testing = true;
                          statusMessage = null;
                        });
                        final res = await ApiConfig.testConnection(
                          customBaseUrl: controller.text,
                        );
                        setDialogState(() {
                          testing = false;
                          isConnected = res.connected;
                          statusMessage = res.message;
                        });
                      },
                child: testing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Test'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () async {
                  await ApiConfig.setBaseUrl(controller.text);
                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );

  controller.dispose();
}
