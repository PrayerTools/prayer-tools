import 'package:flutter_timezone/flutter_timezone.dart';

/// The device's IANA time zone (`Europe/Paris`), or `UTC` when the platform
/// can't say. Prayer times are saved in it.
Future<String> deviceTimezone() async {
  try {
    return (await FlutterTimezone.getLocalTimezone()).identifier;
  } catch (_) {
    return 'UTC';
  }
}
