import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/nav/root_pop_scope.dart';
import 'package:mobile_prayer_tools/components/nav/sheet_page.dart';

GoRouter _router(String initial) => GoRouter(
  initialLocation: initial,
  routes: [
    GoRoute(
      path: '/home',
      builder: (context, _) => Scaffold(
        body: TextButton(
          onPressed: () => pushOrSwapSheet<void>(context, '/sheet/a'),
          child: const Text('open a'),
        ),
      ),
    ),
    GoRoute(
      path: '/sheet/:id',
      pageBuilder: (_, state) => SheetPage<void>(
        key: state.pageKey,
        child: RootPopScope(
          child: Builder(
            builder: (context) => Column(
              children: [
                Text('sheet ${state.pathParameters['id']}'),
                TextButton(
                  onPressed: () => pushOrSwapSheet<void>(context, '/sheet/b'),
                  child: const Text('open b'),
                ),
                TextButton(
                  onPressed: () => safeBack(context),
                  child: const Text('close'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  ],
);

void main() {
  testWidgets('a link inside a sheet swaps it for the new one', (tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: _router('/home')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open a'));
    await tester.pumpAndSettle();
    expect(find.text('sheet a'), findsOneWidget);

    // Tapped twice, it still opens once.
    await tester.tap(find.text('open b'));
    await tester.tap(find.text('open b'));
    await tester.pumpAndSettle();
    expect(find.text('sheet b'), findsOneWidget);
    expect(find.text('sheet a'), findsNothing);

    // One close goes back to the page under both, and sheets open again.
    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(find.text('sheet b'), findsNothing);
    expect(isSheetOpen, isFalse);
    await tester.tap(find.text('open a'));
    await tester.pumpAndSettle();
    expect(find.text('sheet a'), findsOneWidget);
  });

  testWidgets('a sheet opened cold by a link can be swapped too', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp.router(routerConfig: _router('/sheet/a')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('open b'));
    await tester.pumpAndSettle();
    expect(find.text('sheet b'), findsOneWidget);
    expect(find.text('sheet a'), findsNothing);

    await tester.tap(find.text('close'));
    await tester.pumpAndSettle();
    expect(find.text('open a'), findsOneWidget);
    expect(isSheetOpen, isFalse);
  });
}
