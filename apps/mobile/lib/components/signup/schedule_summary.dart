import 'package:material_ui/material_ui.dart';

import '../../models/prayer_time.dart';
import '../../services/reminders_format.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../inputs/timezone_field.dart';
import '../misc/hyphenated_text.dart';

/// "Your prayer schedule": the [times] just chosen, to check before signing
/// up. As on the website, a long list of dates scrolls inside the panel, so
/// the rest of the form stays in reach.
class ScheduleSummary extends StatefulWidget {
  const ScheduleSummary({super.key, required this.times});

  final List<PrayerTime> times;

  @override
  State<ScheduleSummary> createState() => _ScheduleSummaryState();
}

class _ScheduleSummaryState extends State<ScheduleSummary> {
  static const double _maxListHeight = 160;

  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final times = widget.times;
    if (times.isEmpty) return const SizedBox.shrink();
    final l = AppStrings.of(context);
    final p = context.palette;
    final lines = [for (final t in times) ...formatSchedule(context, t)];
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        border: Border.all(color: p.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          HyphenatedText(l.prayerSchedule, style: AppTypography.titleMedium),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: _maxListHeight),
            child: Scrollbar(
              controller: _scroll,
              child: SingleChildScrollView(
                controller: _scroll,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.xs,
                  children: [
                    for (final line in lines)
                      Text(line, style: AppTypography.bodySmall),
                  ],
                ),
              ),
            ),
          ),
          HyphenatedText(
            l.timesShownIn(timezoneLabel(times.first.timezone)),
            style: AppTypography.caption.copyWith(color: p.textMuted),
          ),
        ],
      ),
    );
  }
}
