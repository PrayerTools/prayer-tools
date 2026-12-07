import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../layouts/page_scaffold.dart';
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
