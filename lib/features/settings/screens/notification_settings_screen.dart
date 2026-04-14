import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/extensions.dart';
import '../../../data/repositories/settings_repository.dart';
import 'settings_screen.dart';
import '../../notifications/services/notification_service.dart';
import 'package:workmanager/workmanager.dart';

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsWatchProvider);
    final settings = settingsAsync.valueOrNull;
    if (settings == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final totalMin = settings.notificationTimeMinutes;
    final h = totalMin ~/ 60;
    final m = totalMin % 60;
    final tod = TimeOfDay(hour: h, minute: m);
    final repo = ref.read(settingsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notification Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Daily Reminder'),
            subtitle: const Text('Get a verse every day'),
            value: settings.notificationsEnabled,
            onChanged: (v) async {
              if (v) {
                final granted = await ref
                    .read(notificationServiceProvider)
                    .requestPermissions();
                if (!granted) return;
              }

              await repo.updateField((s) => s.notificationsEnabled = v);
              if (v) {
                ref.read(notificationServiceProvider).scheduleDailyVerse(
                      settings.notificationTimeMinutes ~/ 60,
                      settings.notificationTimeMinutes % 60,
                    );
              } else {
                ref.read(notificationServiceProvider).cancelAll();
              }
            },
          ),
          if (settings.notificationsEnabled) ...[
            const Divider(),
            ListTile(
              leading: const Icon(Icons.access_time_rounded),
              title: const Text('Reminder Time'),
              trailing: Text(
                tod.format(context),
                style: TextStyle(
                  color: context.colors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: tod,
                );
                if (picked != null) {
                  final newMin = picked.hour * 60 + picked.minute;
                  await repo.updateField((s) => s.notificationTimeMinutes = newMin);
                  ref.read(notificationServiceProvider).scheduleDailyVerse(
                        picked.hour,
                        picked.minute,
                      );
                }
              },
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Notifications will appear at the selected time each day with a Quranic verse.',
            style: context.text.bodySmall
                ?.copyWith(color: context.colors.onSurfaceVariant),
          ),
          const SizedBox(height: 32),
          const _SectionHeader('Azkar Reminders'),
          const SizedBox(height: 8),
          
          // ── Morning Azkar ───────────────────────────────────────────────
          _AzkarTile(
            title: 'Morning Azkar',
            isEnabled: settings.morningAzkarEnabled,
            timeMinutes: settings.morningAzkarTime,
            onToggle: (v) async {
              if (v) {
                final granted = await ref.read(notificationServiceProvider).requestPermissions();
                if (!granted) return;
              }
              await repo.updateField((s) => s.morningAzkarEnabled = v);
              if (v) {
                ref.read(notificationServiceProvider).scheduleAzkar(
                  id: 'morning',
                  title: 'Morning Azkar',
                  body: 'It’s time for Al-Adhkar as-Sabah.',
                  hour: settings.morningAzkarTime ~/ 60,
                  minute: settings.morningAzkarTime % 60,
                );
              } else {
                Workmanager().cancelByUniqueName('azkar_worker_morning');
              }
            },
            onTimeTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: settings.morningAzkarTime ~/ 60,
                  minute: settings.morningAzkarTime % 60,
                ),
              );
              if (picked != null) {
                final newMin = picked.hour * 60 + picked.minute;
                await repo.updateField((s) => s.morningAzkarTime = newMin);
                if (settings.morningAzkarEnabled) {
                  ref.read(notificationServiceProvider).scheduleAzkar(
                    id: 'morning',
                    title: 'Morning Azkar',
                    body: 'It’s time for Al-Adhkar as-Sabah.',
                    hour: picked.hour,
                    minute: picked.minute,
                  );
                }
              }
            },
          ),

          const Divider(),

          // ── Evening Azkar ───────────────────────────────────────────────
          _AzkarTile(
            title: 'Evening Azkar',
            isEnabled: settings.eveningAzkarEnabled,
            timeMinutes: settings.eveningAzkarTime,
            onToggle: (v) async {
              if (v) {
                final granted = await ref.read(notificationServiceProvider).requestPermissions();
                if (!granted) return;
              }
              await repo.updateField((s) => s.eveningAzkarEnabled = v);
              if (v) {
                ref.read(notificationServiceProvider).scheduleAzkar(
                  id: 'evening',
                  title: 'Evening Azkar',
                  body: 'It’s time for Al-Adhkar al-Masa’.',
                  hour: settings.eveningAzkarTime ~/ 60,
                  minute: settings.eveningAzkarTime % 60,
                );
              } else {
                Workmanager().cancelByUniqueName('azkar_worker_evening');
              }
            },
            onTimeTap: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: settings.eveningAzkarTime ~/ 60,
                  minute: settings.eveningAzkarTime % 60,
                ),
              );
              if (picked != null) {
                final newMin = picked.hour * 60 + picked.minute;
                await repo.updateField((s) => s.eveningAzkarTime = newMin);
                if (settings.eveningAzkarEnabled) {
                  ref.read(notificationServiceProvider).scheduleAzkar(
                    id: 'evening',
                    title: 'Evening Azkar',
                    body: 'It’s time for Al-Adhkar al-Masa’.',
                    hour: picked.hour,
                    minute: picked.minute,
                  );
                }
              }
            },
          ),
          
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _AzkarTile extends StatelessWidget {
  const _AzkarTile({
    required this.title,
    required this.isEnabled,
    required this.timeMinutes,
    required this.onToggle,
    required this.onTimeTap,
  });

  final String title;
  final bool isEnabled;
  final int timeMinutes;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTimeTap;

  @override
  Widget build(BuildContext context) {
    final h = timeMinutes ~/ 60;
    final m = timeMinutes % 60;
    final tod = TimeOfDay(hour: h, minute: m);

    return Column(
      children: [
        SwitchListTile(
          title: Text(title),
          value: isEnabled,
          onChanged: onToggle,
        ),
        if (isEnabled)
          ListTile(
            leading: const Icon(Icons.access_time_rounded, size: 20),
            title: const Text('Reminder Time', style: TextStyle(fontSize: 14)),
            trailing: Text(
              tod.format(context),
              style: TextStyle(
                color: context.colors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: onTimeTap,
          ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: context.text.labelSmall?.copyWith(
        letterSpacing: 1.5,
        fontWeight: FontWeight.w800,
        color: context.colors.primary,
      ),
    );
  }
}
