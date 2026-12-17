import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/services/review_prompt.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dev.britannio.in_app_review');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late int asked;

  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    asked = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'isAvailable') return true;
      if (call.method == 'requestReview') asked++;
      return null;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('the 3rd Amen asks, once, until it is cleared', () async {
    expect(await maybeAskForReview(amens: 2), isFalse);
    expect(await maybeAskForReview(amens: 3), isTrue);
    expect(await maybeAskForReview(amens: 4), isFalse);
    expect(await maybeAskForReview(campaignEnded: true), isFalse);
    expect(asked, 1);
    await clearReviewAsked();
    expect(await maybeAskForReview(amens: 4), isTrue);
    expect(asked, 2);
  });

  test('a campaign that ends asks before the 3rd Amen', () async {
    expect(await maybeAskForReview(campaignEnded: true), isTrue);
  });

  test('asking that fails is tried again next time', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw PlatformException(code: 'error'),
    );
    expect(await maybeAskForReview(amens: 3), isFalse);
    expect(await reviewAsked(), isFalse);
  });
}
