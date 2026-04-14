import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/reciter_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/extensions.dart';
import '../../../data/models/settings_model.dart';
import '../../../data/repositories/settings_repository.dart';

// ── Provider ──────────────────────────────────────────────────────────────────
final settingsWatchProvider = StreamProvider<SettingsModel>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsWatchProvider);
    final settings = settingsAsync.valueOrNull;
    if (settings == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final repo = ref.read(settingsRepositoryProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const SliverAppBar.medium(title: Text('Settings')),
          SliverList(
            delegate: SliverChildListDelegate([
              // ── Section: Playback ──────────────────────────────────────
              const _SectionHeader('Playback'),
              _ReciterTile(settings: settings, repo: repo),
              const Divider(height: 0, indent: 16, endIndent: 16),

              // ── Section: Display ───────────────────────────────────────
              const _SectionHeader('Display'),
              _FontTile(settings: settings, repo: repo),
              const Divider(height: 0, indent: 16, endIndent: 16),
              _ThemeTile(settings: settings, repo: repo),
              const Divider(height: 0, indent: 16, endIndent: 16),
              SwitchListTile(
                title: const Text('Show Translation'),
                subtitle: const Text('English below each ayah'),
                value: settings.showTranslation,
                onChanged: (v) => repo.updateField((s) => s.showTranslation = v),
              ),

              // ── Section: Notifications ─────────────────────────────────
              const _SectionHeader('Notifications'),
              SwitchListTile(
                title: const Text('Daily Reminder'),
                subtitle: const Text('Receive a daily Quran verse'),
                value: settings.notificationsEnabled,
                onChanged: (v) =>
                    repo.updateField((s) => s.notificationsEnabled = v),
              ),
              if (settings.notificationsEnabled)
                ListTile(
                  title: const Text('Reminder Time'),
                  trailing: Text(
                    _minutesToTime(settings.notificationTimeMinutes),
                    style: TextStyle(color: context.colors.primary, fontWeight: FontWeight.w600),
                  ),
                  onTap: () =>
                      context.push(AppRoutes.notificationSettings),
                ),

              // ── Section: Downloads ─────────────────────────────────────
              const _SectionHeader('Downloads'),
              ListTile(
                leading: const Icon(Icons.download_rounded),
                title: const Text('Download Manager'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(AppRoutes.downloads),
              ),
              SwitchListTile(
                title: const Text('Cellular Download'),
                subtitle: const Text('Allow downloads on mobile data'),
                value: settings.allowCellularDownload,
                onChanged: (v) =>
                    repo.updateField((s) => s.allowCellularDownload = v),
              ),

              // ── Section: About ─────────────────────────────────────────
              const _SectionHeader('About'),
              const ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('Version'),
                trailing: Text('1.0.0'),
              ),
              const SizedBox(height: 100),
            ]),
          ),
        ],
      ),
    );
  }

  String _minutesToTime(int totalMinutes) {
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    final hour = h % 12 == 0 ? 12 : h % 12;
    final suffix = h < 12 ? 'AM' : 'PM';
    return '$hour:${m.toString().padLeft(2, '0')} $suffix';
  }
}

// ── Section header ────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
      child: Text(
        label.toUpperCase(),
        style: context.text.labelSmall?.copyWith(
          color: context.colors.primary,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

// ── Reciter tile ──────────────────────────────────────────────────────────────
class _ReciterTile extends StatelessWidget {
  const _ReciterTile({required this.settings, required this.repo});
  final SettingsModel settings;
  final SettingsRepository repo;

  @override
  Widget build(BuildContext context) {
    final current = ReciterData.findById(settings.reciterId) ??
        ReciterData.defaultReciter;
    return ListTile(
      leading: const Icon(Icons.record_voice_over_outlined),
      title: const Text('Reciter'),
      subtitle: Text(current.nameEn),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (_) => _ReciterPicker(
            current: settings.reciterId,
            onSelected: (id) => repo.updateField((s) => s.reciterId = id),
          ),
        );
      },
    );
  }
}

class _ReciterPicker extends StatelessWidget {
  const _ReciterPicker({required this.current, required this.onSelected});
  final String current;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        Text('Choose Reciter',
            style: context.text.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        ...ReciterData.all.map(
          (r) => ListTile(
            leading: r.id == current
                ? Icon(Icons.radio_button_checked_rounded,
                    color: colors.primary)
                : const Icon(Icons.radio_button_unchecked_rounded),
            title: Text(r.nameEn),
            subtitle: Text('${r.style} • ${r.nameAr}'),
            onTap: () {
              onSelected(r.id);
              Navigator.pop(context);
            },
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ── Font tile ─────────────────────────────────────────────────────────────────
class _FontTile extends StatelessWidget {
  const _FontTile({required this.settings, required this.repo});
  final SettingsModel settings;
  final SettingsRepository repo;

  static const _fonts = ['ScheherazadeNew', 'Amiri', 'Lateef'];

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.font_download_outlined),
      title: const Text('Arabic Font'),
      subtitle: Text(settings.arabicFont),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (ctx) {
            final colors = Theme.of(ctx).colorScheme;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                ..._fonts.map(
                  (f) => ListTile(
                    leading: f == settings.arabicFont
                        ? Icon(Icons.radio_button_checked_rounded,
                            color: colors.primary)
                        : const Icon(Icons.radio_button_unchecked_rounded),
                    title: Text(f),
                    subtitle: Text(
                      'بِسْمِ ٱللَّهِ ٱلرَّحْمَـٰنِ ٱلرَّحِيمِ',
                      style: TextStyle(fontFamily: f, fontSize: 18),
                      textDirection: TextDirection.rtl,
                    ),
                    onTap: () {
                      repo.updateField((s) => s.arabicFont = f);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      },
    );
  }
}

// ── Theme tile ────────────────────────────────────────────────────────────────
class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.settings, required this.repo});
  final SettingsModel settings;
  final SettingsRepository repo;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.dark_mode_outlined),
      title: const Text('Theme'),
      subtitle: Text(settings.themeMode.capitalised),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        showModalBottomSheet(
          context: context,
          builder: (ctx) {
            final colors = Theme.of(ctx).colorScheme;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                ...['system', 'light', 'dark'].map(
                  (t) => ListTile(
                    leading: t == settings.themeMode
                        ? Icon(Icons.radio_button_checked_rounded,
                            color: colors.primary)
                        : const Icon(Icons.radio_button_unchecked_rounded),
                    title: Text(t.capitalised),
                    onTap: () {
                      repo.updateField((s) => s.themeMode = t);
                      Navigator.pop(ctx);
                    },
                  ),
                ),
                const SizedBox(height: 16),
              ],
            );
          },
        );
      },
    );
  }
}
