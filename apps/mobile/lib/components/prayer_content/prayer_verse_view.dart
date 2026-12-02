import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';

/// A styled bible-verse block: a left accent bar, the verse text (with
/// superscript verse numbers preserved by the caller), and a small
/// reference + translation line below.
class PrayerVerseView extends StatelessWidget {
  const PrayerVerseView({
    super.key,
    required this.reference,
    required this.translation,
    required this.paragraphs,
  });

  final String reference;
  final String translation;
  final List<List<InlineSpan>> paragraphs;

  /// The style the verse paragraphs are rendered in.
  ///
  /// Exposed because the caller builds the [InlineSpan]s, and superscript
  /// verse numbers have to be sized and coloured against the run they sit in.
  static TextStyle textStyleOf(BuildContext context) => AppTypography.bodyMedium
      .copyWith(color: context.palette.onPrimary, fontStyle: FontStyle.italic);

  @override
  Widget build(BuildContext context) {
    final citation = [
      reference,
      if (translation.isNotEmpty) translation,
    ].where((s) => s.isNotEmpty).join(' · ');

    return Container(
      decoration: BoxDecoration(
        color: context.palette.primary,
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xxl,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          for (final spans in paragraphs)
            Text.rich(
              textAlign: TextAlign.center,
              TextSpan(style: textStyleOf(context), children: spans),
            ),
          if (citation.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Flexible + right-aligned text so a long reference wraps onto
                // another line (staying right-aligned) instead of overflowing
                // at large font scales.
                Flexible(
                  child: HyphenatedText(
                    citation,
                    textAlign: TextAlign.end,
                    style: AppTypography.caption.copyWith(
                      color: context.palette.onPrimary.withValues(alpha: 0.75),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
