import 'package:material_ui/material_ui.dart';

import '../../models/prayer_content.dart';
import '../../services/campaign_names.dart';
import '../../services/prayer_content_service.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../misc/cached_data_builder.dart';
import '../misc/hyphenated_text.dart';

/// What campaign [slug]'s prayer for now is about, in a line under its name
/// on Home: the day's headline, after "Day 3 of 40" on a personal-start
/// campaign. Read from the prayers stored on the device (decision D8), so
/// it shows offline; nothing while it loads or when there is no prayer.
class TodaysEntry extends StatelessWidget {
  const TodaysEntry({
    super.key,
    required this.slug,
    this.maxLines = 2,
    this.textAlign = TextAlign.center,
  });

  final String slug;
  final int maxLines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final day = app.content.currentDay(slug);
    if (day == null) return const SizedBox.shrink();
    return CachedDataBuilder<PrayerContentResponse>(
      cacheKey: prayerContentCacheKey(slug: slug, day: day),
      fetch: ({forceRefresh = false}) =>
          fetchPrayerContent(slug: slug, day: day, forceRefresh: forceRefresh),
      loading: (_) => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      builder: (context, data) {
        final l = AppStrings.of(context);
        final entries = knownCampaign(slug)?.entries;
        final dayLabel = app.content.isPersonal(slug) && entries != null
            ? l.dayOfTotal(day, entries)
            : null;
        final text = [?dayLabel, ?data.headline].join(' · ');
        if (text.isEmpty) return const SizedBox.shrink();
        return HyphenatedText(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: AppTypography.bodySmall.copyWith(
            color: context.palette.textMuted,
          ),
        );
      },
    );
  }
}
