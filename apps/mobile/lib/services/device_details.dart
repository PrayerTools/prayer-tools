import 'package:device_info_plus/device_info_plus.dart';

import 'app_log.dart';

/// The phone's make and model and OS version, for feedback triage: such as
/// `{model: iPhone17,1, os: iOS 26.1, physical: true}`. Empty when the
/// platform won't say.
Future<Map<String, Object?>> deviceDetails() async {
  try {
    final plugin = DeviceInfoPlugin();
    final info = await plugin.deviceInfo;
    return switch (info) {
      IosDeviceInfo() => {
        'model': info.utsname.machine,
        'model_name': info.modelName,
        'os': '${info.systemName} ${info.systemVersion}',
        'physical': info.isPhysicalDevice,
      },
      AndroidDeviceInfo() => {
        'model': '${info.manufacturer} ${info.model}',
        'os': 'Android ${info.version.release} (SDK ${info.version.sdkInt})',
        'physical': info.isPhysicalDevice,
      },
      _ => {},
    };
  } catch (e, st) {
    reportError(e, st, reason: 'deviceDetails');
    return {};
  }
}
