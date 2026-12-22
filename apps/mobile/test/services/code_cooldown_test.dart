import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/services/code_cooldown.dart';

void main() {
  late DateTime now;
  late CodeCooldown cooldown;

  setUp(() {
    now = DateTime(2027);
    cooldown = CodeCooldown(now: () => now);
  });

  test('the first resend is free, and each one after it waits', () {
    cooldown.sent('ada@example.com');
    expect(cooldown.left('ada@example.com'), Duration.zero);
    for (var i = 0; i < 2; i++) {
      cooldown.sent('ada@example.com');
      expect(cooldown.left(' Ada@example.com'), CodeCooldown.pause);
      now = now.add(CodeCooldown.pause);
      expect(cooldown.left('ada@example.com'), Duration.zero);
    }
  });

  test('another address starts afresh', () {
    cooldown
      ..sent('ada@exmaple.com')
      ..sent('ada@exmaple.com');
    expect(cooldown.left('ada@example.com'), Duration.zero);
    cooldown.sent('ada@example.com');
    expect(cooldown.left('ada@example.com'), Duration.zero);
  });

  test('a used code ends it', () {
    cooldown
      ..sent('ada@example.com')
      ..sent('ada@example.com')
      ..clear();
    expect(cooldown.left('ada@example.com'), Duration.zero);
  });
}
