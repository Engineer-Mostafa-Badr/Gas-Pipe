import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final bool isDarkMode;
  final Function(bool) onThemeToggle;

  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
    required void Function(String langCode) onLanguageChange,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Toggle for Dark Mode
            SwitchListTile(
              title: const Text('الوضع الداكن'),
              value: isDarkMode,
              onChanged: (bool value) {
                onThemeToggle(value);
              },
            ),
          ],
        ),
      ),
    );
  }
}
