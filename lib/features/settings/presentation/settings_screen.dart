import 'package:flutter/material.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/state/app_state.dart';
import '../../../shared/widgets/section_header.dart';

/// Application Settings Screen: Language, Appearance, Reading Preferences, and App Info.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isTamil = appState.isTamil;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTamil ? 'அமைப்புகள்' : 'Settings'),
        actions: [
          IconButton(
            tooltip: isTamil ? 'புதுப்பி' : 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () async {
              await appState.load();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isTamil
                        ? 'பயன்பாடு புதுப்பிக்கப்பட்டது'
                        : 'App data refreshed',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Language Settings
                  SectionHeader(
                    title: isTamil ? 'மொழி அமைப்புகள்' : 'Language',
                    subtitle: isTamil
                        ? 'பயன்பாட்டு மொழியைத் தேர்ந்தெடுக்கவும்'
                        : 'Select application display language',
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment<bool>(
                              value: false,
                              label: Text('English'),
                            ),
                            ButtonSegment<bool>(
                              value: true,
                              label: Text('தமிழ்'),
                            ),
                          ],
                          selected: {appState.isTamil},
                          onSelectionChanged: (selection) {
                            appState.setLanguage(isTamil: selection.first);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Appearance Settings
                  SectionHeader(
                    title: isTamil ? 'தோற்றம்' : 'Appearance',
                    subtitle: isTamil
                        ? 'கணினி இயல்புநிலை, ஒளி அல்லது இருண்ட பயன்முறையைத் தேர்ந்தெடுக்கவும்'
                        : 'Choose System Default, Light, or Dark theme',
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              icon: const Icon(Icons.brightness_auto_outlined),
                              label: Text(isTamil ? 'கணினி' : 'System'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              icon: const Icon(Icons.light_mode_outlined),
                              label: Text(isTamil ? 'ஒளி' : 'Light'),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              icon: const Icon(Icons.dark_mode_outlined),
                              label: Text(isTamil ? 'இருள்' : 'Dark'),
                            ),
                          ],
                          selected: {appState.themeMode},
                          onSelectionChanged: (selection) {
                            appState.setThemeMode(selection.first);
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reading Preferences
                  SectionHeader(
                    title: isTamil ? 'வாசிப்பு விருப்பங்கள்' : 'Reading Preferences',
                    subtitle: isTamil
                        ? 'எழுத்து அளவை சரிசெய்யவும்'
                        : 'Adjust Scripture reading font size',
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isTamil ? 'எழுத்து அளவு' : 'Font Size',
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                '${appState.fontSize.round()} pt',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          Slider(
                            value: appState.fontSize,
                            min: 14.0,
                            max: 26.0,
                            divisions: 6,
                            label: '${appState.fontSize.round()} pt',
                            onChanged: (value) => appState.setFontSize(value),
                          ),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            isTamil
                                ? 'மாதிரி முன்னோட்டம்: “உம்முடைய வசனம் என் கால்களுக்குத் தீபமும், என் பாதைக்கு வெளிச்சமுமாயிருக்கிறது.” (மாதிரி)'
                                : 'Preview: “[Demo Scripture Placeholder] Sample reading text at your selected font size.”',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontSize: appState.fontSize,
                              height: isTamil ? 1.7 : 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Daily Reminder Notification
                  SectionHeader(
                    title: isTamil ? 'தினசரி நினைவூட்டல்' : 'Daily Reminder',
                    subtitle: isTamil
                        ? 'அமைதி நேரத்திற்கான தினசரி அறிவிப்பு'
                        : 'Schedule a daily Quiet Time notification',
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          title: Text(
                            isTamil
                                ? 'தினசரி நினைவூட்டல்'
                                : 'Enable Daily Reminder',
                          ),
                          subtitle: Text(
                            '${appState.reminderHour.toString().padLeft(2, '0')}:${appState.reminderMinute.toString().padLeft(2, '0')}',
                          ),
                          value: appState.reminderEnabled,
                          onChanged: (enabled) async {
                            await appState.setReminder(enabled: enabled);
                            if (enabled) {
                              await NotificationService.instance
                                  .scheduleDailyReminder(
                                hour: appState.reminderHour,
                                minute: appState.reminderMinute,
                                isTamil: isTamil,
                              );
                            } else {
                              await NotificationService.instance
                                  .cancelReminders();
                            }
                          },
                        ),
                        if (appState.reminderEnabled)
                          ListTile(
                            leading: const Icon(Icons.access_time_rounded),
                            title: Text(
                              isTamil ? 'நேரத்தை மாற்று' : 'Change Reminder Time',
                            ),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(
                                  hour: appState.reminderHour,
                                  minute: appState.reminderMinute,
                                ),
                              );
                              if (picked != null) {
                                await appState.setReminder(
                                  enabled: true,
                                  hour: picked.hour,
                                  minute: picked.minute,
                                );
                                await NotificationService.instance
                                    .scheduleDailyReminder(
                                  hour: picked.hour,
                                  minute: picked.minute,
                                  isTamil: isTamil,
                                );
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // App Information
                  SectionHeader(
                    title: isTamil ? 'பயன்பாட்டுத் தகவல்' : 'App Information',
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'The Word • வார்த்தை',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colorScheme.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Version 1.0.0',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isTamil
                                ? 'தமிழ் மற்றும் ஆங்கில இருமொழி வேதாகமப் பயன்பாடு.'
                                : 'A peaceful bilingual Tamil and English Bible mobile application.',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isTamil
                                ? 'மொழிபெயர்ப்பு & பதிப்புரிமை: அங்கீகரிக்கப்பட்ட வேதாகமத் தரவுத்தொகுப்புகள் அடுத்த கட்டத்தில் இணைக்கப்படும்.'
                                : 'Translation & Copyright: Licensed Tamil and English Bible datasets will be integrated in a future phase. Current Scripture text is demonstration content.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              height: 1.5,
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
        ),
      ),
    );
  }
}
