import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoService {
  DeviceInfoService();

  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  Future<String> getDeviceSummary() async {
    try {
      if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        return '${info.manufacturer} ${info.model} (Android ${info.version.release})';
      }

      if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        return '${info.modelName} (iOS ${info.systemVersion})';
      }

      return Platform.operatingSystem;
    } catch (_) {
      return Platform.operatingSystem;
    }
  }
}
