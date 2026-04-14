import 'package:flutter/material.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';

import '../../../core/utils/extensions.dart';

class IslamicCalendarCard extends StatelessWidget {
  const IslamicCalendarCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final now = DateTime.now();
    final hijri = HijriCalendar.now();
    
    final gregDay = DateFormat('EEEE').format(now);
    final gregDate = DateFormat('MMMM d, yyyy').format(now);
    
    final hijriMonth = _hijriMonthName(hijri.hMonth);
    final hijriDate = '${hijri.hDay} $hijriMonth ${hijri.hYear} AH';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colors.primary.withValues(alpha: 0.1)),
        image: DecorationImage(
          image: const AssetImage('assets/images/pattern_overlay.png'),
          opacity: 0.05,
          colorFilter: ColorFilter.mode(colors.primary, BlendMode.srcIn),
          fit: BoxFit.cover,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gregDay,
                    style: context.text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                      fontSize: 22,
                    ),
                  ),
                  Text(
                    gregDate,
                    style: context.text.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.calendar_today_rounded, color: colors.onPrimary),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Divider(height: 1),
          const SizedBox(height: 24),
          Text(
            'Hijri Date',
            style: context.text.labelSmall?.copyWith(
              color: colors.onSurfaceVariant,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hijriDate,
            style: context.text.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
              fontFamily: 'Outfit',
            ),
          ),
          const SizedBox(height: 12),
          _EventIndicator(hijri: hijri),
        ],
      ),
    );
  }

  String _hijriMonthName(int month) {
    const months = [
      '', 'Muharram', 'Safar', 'Rabi\' al-Awwal', 'Rabi\' ath-Thani',
      'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', 'Sha\'ban',
      'Ramadan', 'Shawwal', 'Dhu al-Qi\'dah', 'Dhu al-Hijjah'
    ];
    return months[month];
  }
}

class _EventIndicator extends StatelessWidget {
  const _EventIndicator({required this.hijri});
  final HijriCalendar hijri;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final event = _getEvent();
    if (event == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.stars_rounded, size: 16, color: colors.onSecondaryContainer),
          const SizedBox(width: 8),
          Text(
            event,
            style: context.text.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSecondaryContainer,
            ),
          ),
        ],
      ),
    );
  }

  String? _getEvent() {
    final m = hijri.hMonth;
    final d = hijri.hDay;
    if (m == 1 && d == 1) return 'Islamic New Year';
    if (m == 1 && d == 10) return 'Day of Ashura';
    if (m == 3 && d == 12) return 'Mawlid al-Nabi';
    if (m == 7 && d == 27) return 'Isra\' and Mi\'raj';
    if (m == 9) return 'Month of Ramadan';
    if (m == 10 && d == 1) return 'Eid al-Fitr';
    if (m == 12 && d == 9) return 'Day of Arafah';
    if (m == 12 && d == 10) return 'Eid al-Adha';
    return null;
  }
}
