import 'package:mobile_prayer_tools/components/misc/people_details.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/prayer_content.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/app_image.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';

/// Renders the People Group of the Day block of a prayer-content response —
/// shown between the third and fourth parts of the prayer.
class CampaignOfTheDayView extends StatelessWidget {
  const CampaignOfTheDayView({
    super.key,
    required this.name,
    required this.data,
    required this.heading,
  });

  final String name;
  final CampaignBlockData data;

  /// Section title shown above the card. Defaults to the "People Group of the
  /// Day" label; pass a different value to reuse this card for other groups
  /// (e.g. the user's selected group below the Amen button).
  final String heading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.lg,
      children: [
        H2(heading, textAlign: TextAlign.start),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: AppSpacing.xl,
          children: [
            AppImage(url: data.imageUrl, size: 96.0, semanticLabel: name),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  H2(name, textAlign: TextAlign.start),
                  Wrap(
                    spacing: AppSpacing.md,
                    // A fact the API leaves out is left out here too, rather
                    // than shown as "null".
                    children: [
                      for (final (text, icon) in [
                        (data.country, Icons.location_on_outlined),
                        (data.population?.toString(), Icons.people_outline),
                        (data.language, Icons.translate),
                        (data.religion, Icons.church_outlined),
                      ])
                        if (text != null && text.isNotEmpty)
                          PeopleDetailsView(text: text, icon: icon),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        if (data.description.isNotEmpty)
          HyphenatedText(data.description, style: AppTypography.bodyMedium),
      ],
    );
  }
}

class _PictureCreditLine extends StatefulWidget {
  const _PictureCreditLine({required this.parts});

  final List<PictureCredit> parts;

  @override
  State<_PictureCreditLine> createState() => _PictureCreditLineState();
}

class _PictureCreditLineState extends State<_PictureCreditLine> {
  final List<TapGestureRecognizer> _recognizers = [];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spans = <InlineSpan>[];
    for (final part in widget.parts) {
      if (part.link != null && part.link!.isNotEmpty) {
        final recognizer = TapGestureRecognizer()
          ..onTap = () {
            // External link handling is wired up in a future change once a
            // url_launcher dep is added — for now this is a visual cue.
          };
        _recognizers.add(recognizer);
        spans.add(
          TextSpan(
            text: part.text,
            style: TextStyle(
              color: context.palette.secondary,
              decoration: TextDecoration.underline,
              decorationColor: context.palette.secondary,
            ),
            recognizer: recognizer,
          ),
        );
      } else {
        spans.add(TextSpan(text: part.text));
      }
    }
    return Text.rich(
      TextSpan(
        style: AppTypography.caption.copyWith(
          color: context.palette.text.withValues(alpha: 0.6),
        ),
        children: spans,
      ),
      textAlign: TextAlign.center,
    );
  }
}
