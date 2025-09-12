import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:convert';
import 'dart:io';
import '../providers/goal_provider.dart';
import '../providers/timer_provider.dart';
import '../providers/user_provider.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSection(
                  'Appearance',
                  [
                    _buildSwitchTile(
                      'Dark Mode',
                      'Use dark theme throughout the app',
                      settingsProvider.darkMode,
                      (value) => settingsProvider.setDarkMode(value),
                      Icons.dark_mode,
                    ),
                    _buildTile(
                      'Accent Color',
                      'Choose your preferred color theme',
                      Icons.palette,
                      () => _showColorPicker(context, settingsProvider),
                      trailing: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: settingsProvider.accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSection(
                  'Notifications',
                  [
                    _buildSwitchTile(
                      'Enable Notifications',
                      'Receive reminders and updates',
                      settingsProvider.notificationsEnabled,
                      (value) => settingsProvider.setNotificationsEnabled(value),
                      Icons.notifications,
                    ),
                    _buildSwitchTile(
                      'Sound',
                      'Play notification sounds',
                      settingsProvider.soundEnabled,
                      settingsProvider.notificationsEnabled ? (value) => settingsProvider.setSoundEnabled(value) : null,
                      Icons.volume_up,
                    ),
                    _buildSwitchTile(
                      'Vibration',
                      'Vibrate for notifications',
                      settingsProvider.vibrationEnabled,
                      settingsProvider.notificationsEnabled ? (value) => settingsProvider.setVibrationEnabled(value) : null,
                      Icons.vibration,
                    ),
                    _buildTile(
                      'Quiet Hours',
                      'Set times when notifications are muted',
                      Icons.bedtime,
                      () => _showQuietHoursDialog(context, settingsProvider),
                      trailing: Text(
                        '${settingsProvider.quietHoursStart.format(context)} - ${settingsProvider.quietHoursEnd.format(context)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSection(
                  'Timer & Pomodoro',
                  [
                    _buildTile(
                      'Work Duration',
                      'Length of focus sessions',
                      Icons.work,
                      () => _showDurationDialog(context, settingsProvider, 'Work Duration', settingsProvider.workDuration, settingsProvider.setWorkDuration),
                      trailing: Text('${settingsProvider.workDuration} min'),
                    ),
                    _buildTile(
                      'Short Break',
                      'Length of short breaks',
                      Icons.coffee,
                      () => _showDurationDialog(context, settingsProvider, 'Short Break', settingsProvider.shortBreakDuration, settingsProvider.setShortBreakDuration),
                      trailing: Text('${settingsProvider.shortBreakDuration} min'),
                    ),
                    _buildTile(
                      'Long Break',
                      'Length of long breaks',
                      Icons.weekend,
                      () => _showDurationDialog(context, settingsProvider, 'Long Break', settingsProvider.longBreakDuration, settingsProvider.setLongBreakDuration),
                      trailing: Text('${settingsProvider.longBreakDuration} min'),
                    ),
                    _buildSwitchTile(
                      'Auto-start Breaks',
                      'Automatically start break timers',
                      settingsProvider.autoStartBreaks,
                      (value) => settingsProvider.setAutoStartBreaks(value),
                      Icons.play_arrow,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSection(
                  'Data & Privacy',
                  [
                    _buildSwitchTile(
                      'Analytics',
                      'Help improve the app with usage data',
                      settingsProvider.analyticsEnabled,
                      (value) => settingsProvider.setAnalyticsEnabled(value),
                      Icons.analytics,
                    ),
                    _buildTile(
                      'Export Data',
                      'Save your data to a file',
                      Icons.download,
                      _exportData,
                    ),
                    _buildTile(
                      'Import Data',
                      'Restore data from a file',
                      Icons.upload,
                      _importData,
                    ),
                    _buildTile(
                      'Clear All Data',
                      'Reset the app to default state',
                      Icons.delete_forever,
                      _showClearDataDialog,
                      textColor: Colors.red,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildSection(
                  'About',
                  [
                    _buildTile(
                      'App Version',
                      'Productivity Tracker v1.0.0',
                      Icons.info,
                      null,
                    ),
                    _buildTile(
                      'Help & Support',
                      'Get help using the app',
                      Icons.help,
                      () => _showHelpDialog(context),
                    ),
                    _buildTile(
                      'Privacy Policy',
                      'View our privacy policy',
                      Icons.privacy_tip,
                      () => _showPrivacyDialog(context),
                    ),
                    _buildTile(
                      'Terms of Service',
                      'View terms and conditions',
                      Icons.description,
                      () => _showTermsDialog(context),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    Function(bool)? onChanged,
    IconData icon,
  ) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback? onTap, {
    Widget? trailing,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title, style: TextStyle(color: textColor)),
      subtitle: Text(subtitle),
      trailing: trailing,
      onTap: onTap,
    );
  }

  void _showColorPicker(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Accent Color'),
        content: Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            Colors.blue,
            Colors.green,
            Colors.purple,
            Colors.orange,
            Colors.red,
            Colors.teal,
            Colors.indigo,
            Colors.pink,
          ].map((color) => GestureDetector(
            onTap: () {
              Navigator.pop(context);
              settingsProvider.setAccentColor(color);
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
          )).toList(),
        ),
      ),
    );
  }

  void _showQuietHoursDialog(BuildContext context, SettingsProvider settingsProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quiet Hours'),
        content: const Text('Set the hours when you don\'t want to receive notifications.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final quietStart = await showTimePicker(
                context: context,
                initialTime: settingsProvider.quietHoursStart,
              );
              final quietEnd = await showTimePicker(
                context: context,
                initialTime: settingsProvider.quietHoursEnd,
              );
              if (quietStart != null && quietEnd != null) {
                settingsProvider.setQuietHours(quietStart, quietEnd);
              }
              Navigator.pop(context);
            },
            child: const Text('Set Hours'),
          ),
        ],
      ),
    );
  }

  void _showDurationDialog(
    BuildContext context,
    SettingsProvider settingsProvider,
    String title,
    int currentValue,
    Function(int) onChanged,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        int selectedValue = currentValue;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(title),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Duration: $selectedValue minutes'),
                Slider(
                  value: selectedValue.toDouble(),
                  min: 5,
                  max: 60,
                  divisions: 11,
                  onChanged: (value) {
                    setState(() {
                      selectedValue = value.round();
                    });
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  onChanged(selectedValue);
                  Navigator.pop(context);
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _exportData() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/data.json');
    final data = {
      'goals': context.read<GoalProvider>().exportGoals(),
      'stats': context.read<TimerProvider>().exportStats(),
    };
    await file.writeAsString(jsonEncode(data));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Data exported successfully!')),
    );
  }

  void _importData() async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/data.json');
    if (await file.exists()) {
      final data = jsonDecode(await file.readAsString());
      context.read<GoalProvider>().setGoals(data['goals']);
      context.read<TimerProvider>().setStats(data['stats']);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data imported successfully!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data found to import!')),
      );
    }
  }

  void _showClearDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text('This will permanently delete all your goals, achievements, statistics, and user data. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              context.read<GoalProvider>().clearAllGoals();
              context.read<TimerProvider>().clearSessionHistory();
              context.read<UserProvider>().clearAllData();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All data has been cleared'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help & Support'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Need help? Here are some resources:'),
              const SizedBox(height: 16),
              _buildHelpItem(
                icon: Icons.help_outline,
                title: 'FAQs',
                onTap: () {
                  // Navigate to FAQ screen
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('FAQs coming soon!')),
                  );
                },
              ),
              _buildHelpItem(
                icon: Icons.email,
                title: 'Contact Support',
                onTap: () {
                  // Open email client
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Contact support at support@productivityapp.com')),
                  );
                },
              ),
              _buildHelpItem(
                icon: Icons.bug_report,
                title: 'Report a Bug',
                onTap: () {
                  // Open bug report form
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bug report feature coming soon!')),
                  );
                },
              ),
              const SizedBox(height: 16),
              const Text('App Version: 1.0.0'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      minLeadingWidth: 24,
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showLicensePage(
      context: context,
      applicationName: 'Productivity Tracker',
      applicationVersion: '1.0.0',
      applicationLegalese: ' 2023 Productivity Tracker',
    );
  }

  void _showTermsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terms of Service'),
        content: SingleChildScrollView(
          child: Text(
            'By using this app, you agree to the following terms and conditions:\n\n'
                '1. You will use this app for personal, non-commercial purposes only.\n'
                '2. The app is provided "as is" without any warranties.\n'
                '3. We are not responsible for any data loss or damages.\n'
                '4. We may collect anonymous usage data to improve the app.\n\n'
                'Last updated: ${DateTime.now().toString().split(' ')[0]}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
