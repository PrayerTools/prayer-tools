import 'package:material_ui/material_ui.dart';

import '../../theme/app_spacing.dart';
import '../misc/titles.dart';
import 'elevated_card.dart';

/// A card of the details page: a [heading] above its [children].
///
/// The loading skeleton uses the same frame with a placeholder heading, so
/// the details land exactly where their placeholder was.
class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.heading, required this.children});

  /// A card headed by [title].
  SectionCard.titled({super.key, required String title, required this.children})
    : heading = H2(title, textAlign: TextAlign.center);

  final Widget heading;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ElevatedAppCard(
      padding: AppSpacing.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [heading, ...children],
      ),
    );
  }
}
