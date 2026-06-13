import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'ad_signals_core_method_channel.dart';
import 'src/ad_signals.dart';

abstract class AdSignalsCorePlatform extends PlatformInterface {
  /// 创建平台接口。
  AdSignalsCorePlatform() : super(token: _token);

  static final Object _token = Object();

  static AdSignalsCorePlatform _instance = MethodChannelAdSignalsCore();

  /// 默认平台实现。
  static AdSignalsCorePlatform get instance => _instance;

  /// 平台侧实现注册时需要替换为自己的实现类。
  static set instance(AdSignalsCorePlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<AdSignals> getSignals() {
    throw UnimplementedError('尚未实现 getSignals()。');
  }

  Future<String?> getSignalValue(AdSignalKey key) {
    throw UnimplementedError('尚未实现 getSignalValue()。');
  }

  Future<bool> requestPermission(AdSignalPermission permission) {
    throw UnimplementedError('尚未实现 requestPermission()。');
  }
}
