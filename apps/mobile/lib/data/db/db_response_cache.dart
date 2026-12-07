import '../api/api_client.dart';
import 'app_database.dart';

/// [ResponseCache] in the app's database.
class DbResponseCache implements ResponseCache {
  DbResponseCache(this._db, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  @override
  Future<String?> read(Uri uri) async {
    final row = await (_db.select(
      _db.cachedResponses,
    )..where((r) => r.url.equals('$uri'))).getSingleOrNull();
    return row?.body;
  }

  @override
  Future<void> write(Uri uri, String body) => _db
      .into(_db.cachedResponses)
      .insertOnConflictUpdate(
        CachedResponsesCompanion.insert(
          url: '$uri',
          body: body,
          fetchedAt: _clock(),
        ),
      );
}
