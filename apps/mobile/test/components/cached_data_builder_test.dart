import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/components/misc/cached_data_builder.dart';
import 'package:mobile_prayer_tools/data/memory_cache.dart';

/// A page that always loads again when it opens, as a campaign's details do.
Widget _page(Future<String> Function() load) => MaterialApp(
  home: CachedDataBuilder<String>(
    cacheKey: 'page',
    fetch: ({forceRefresh = false}) =>
        cachedValue('page', load, forceRefresh: true),
    loading: (_) => const Text('loading'),
    error: (_, _) => const Text('error'),
    builder: (_, data) => Text(data),
  ),
);

void main() {
  setUp(() async {
    clearMemoryCache();
    await cachedValue('page', () async => 'old');
  });

  testWidgets('shows the cached value at once, then the fresh one', (
    tester,
  ) async {
    await tester.pumpWidget(_page(() async => 'new'));
    expect(find.text('old'), findsOneWidget);
    await tester.pump();
    expect(find.text('new'), findsOneWidget);
  });

  testWidgets('keeps the cached value when loading again fails', (
    tester,
  ) async {
    await tester.pumpWidget(_page(() async => throw Exception('offline')));
    await tester.pump();
    expect(find.text('old'), findsOneWidget);
  });
}
