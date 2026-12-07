import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../layouts/page_scaffold.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../nav/sheet_header.dart';
import '../nav/sheet_page.dart';

/// A campaign's details as one page of cards, stacked top to bottom and
/// scrolled through as a whole. Each card is as tall as its content.
///
/// Shown in a sheet, dragging down from the top of the page pulls the sheet
/// down after it, to dismiss it.
///
/// The loading skeleton is the same page with placeholder cards and
/// [interactive] off, so the details land where their placeholder was.
class DetailsStack extends StatelessWidget {
  const DetailsStack({super.key, required this.cards, this.interactive = true});

  final List<Widget> cards;

  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final sheet = interactive ? SheetScope.maybeOf(context) : null;
    final content = SingleChildScrollView(
      physics: interactive
          ? SheetScrollPhysics(sheet: sheet)
          : const NeverScrollableScrollPhysics(),
      // Clear of the home indicator, where there is one.
      padding: EdgeInsets.only(
        bottom: math.max(
          AppSpacing.xl,
          MediaQuery.viewPaddingOf(context).bottom + AppSpacing.lg,
        ),
      ),
      child: PageContainer(
        bottomPadding: 0,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xl,
          // Each card is drawn once and kept. Without the boundaries, every
          // frame of a scroll redrew every card — shadows, clipped corners,
          // photo and all the text — just to move them up or down; with them a
          // scroll frame only moves pictures already drawn, and the ones off
          // screen aren't drawn at all.
          children: [for (final card in cards) RepaintBoundary(child: card)],
        ),
      ),
    );
    if (sheet == null) return content;
    return NotificationListener<ScrollEndNotification>(
      onNotification: (n) {
        sheet.end(n.dragDetails?.primaryVelocity ?? 0);
        return false;
      },
      child: content,
    );
  }
}

/// One card of the details page: the app's elevated card, as tall as its content.
///
/// Its [header], when given, sits at the top with a rule under it.
class DetailsCard extends StatelessWidget {
  const DetailsCard({
    super.key,
    this.header,
    required this.child,
    this.padding = AppSpacing.xxxl,
    this.color,
    this.ruleColor,
    this.headerSpacing = AppSpacing.lg,
  });

  final Widget? header;
  final Widget child;
  final double padding;
  final Color? color;
  final Color? ruleColor;

  /// The space above and below the rule under the [header].
  final double headerSpacing;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? context.palette.surface,
      elevation: 6,
      shadowColor: context.palette.black.withValues(alpha: 0.4),
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) ...[
              header!,
              SizedBox(height: headerSpacing),
              DetailsHeadingRule(color: ruleColor),
              SizedBox(height: headerSpacing),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// The rule between a card's heading and the rest of it.
class DetailsHeadingRule extends StatelessWidget {
  const DetailsHeadingRule({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: color ?? context.palette.text.withValues(alpha: 0.15),
    );
  }
}
