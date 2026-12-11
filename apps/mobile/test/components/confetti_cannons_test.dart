import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/misc/confetti_cannons.dart';

Widget _host({required bool reduceMotion, VoidCallback? onTap}) => MediaQuery(
  data: MediaQueryData(
    size: const Size(400, 800),
    disableAnimations: reduceMotion,
  ),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: onTap,
            child: const ColoredBox(color: Color(0xFF000000)),
          ),
        ),
        const Positioned.fill(
          child: ConfettiCannons(colors: [Color(0xFFFF0000)], seed: 1),
        ),
      ],
    ),
  ),
);

Finder get _confetti => find.descendant(
  of: find.byType(ConfettiCannons),
  matching: find.byType(CustomPaint),
);

void main() {
  testWidgets('fires once, then clears itself away', (tester) async {
    await tester.pumpWidget(_host(reduceMotion: false));
    await tester.pump(const Duration(milliseconds: 500));
    expect(_confetti, findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    expect(_confetti, findsNothing);
  });

  testWidgets('lets taps through to what is beneath', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_host(reduceMotion: false, onTap: () => taps++));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tapAt(const Offset(200, 400));
    expect(taps, 1);
    await tester.pump(const Duration(seconds: 8));
  });

  testWidgets('waits for the sheet it opens on to finish sliding up', (
    tester,
  ) async {
    late BuildContext home;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            home = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    Navigator.of(home).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (_) => const ConfettiCannons(colors: [Color(0xFFFF0000)]),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    expect(_confetti, findsNothing);
    // The sheet is open after this; the confetti starts as it lands.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_confetti, findsOneWidget);
    await tester.pump(const Duration(seconds: 8));
    expect(_confetti, findsNothing);
  });

  testWidgets('shows nothing when the platform reduces motion', (tester) async {
    await tester.pumpWidget(_host(reduceMotion: true));
    await tester.pump(const Duration(milliseconds: 500));
    expect(_confetti, findsNothing);
  });
}
