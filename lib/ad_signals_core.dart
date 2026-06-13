import 'ad_signals_core_platform_interface.dart';
import 'src/ad_signals.dart';

export 'src/ad_signals.dart';

class AdSignalsCore {
  AdSignalsCore._();

  static Future<AdSignals> getSignals() {
    return AdSignalsCorePlatform.instance.getSignals();
  }

  static Future<String?> getIdfa() {
    return getSignalValue(AdSignalKey.idfa);
  }

  static Future<String?> getIdfv() {
    return getSignalValue(AdSignalKey.idfv);
  }

  static Future<String?> getAndroidId() {
    return getSignalValue(AdSignalKey.androidId);
  }

  static Future<String?> getOaid() {
    return getSignalValue(AdSignalKey.oaid);
  }

  static Future<String?> getUserAgent() {
    return getSignalValue(AdSignalKey.userAgent);
  }

  static Future<String?> getPackageName() {
    return getSignalValue(AdSignalKey.packageName);
  }

  static Future<String?> getIpAddress() {
    return getSignalValue(AdSignalKey.ipAddress);
  }

  static Future<bool> requestTrackingPermission() {
    return AdSignalsCorePlatform.instance.requestPermission(
      AdSignalPermission.tracking,
    );
  }

  static Future<String?> getSignalValue(AdSignalKey key) {
    return AdSignalsCorePlatform.instance.getSignalValue(key);
  }
}
