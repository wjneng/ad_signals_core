import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'ad_signals_core_platform_interface.dart';
import 'src/ad_signals.dart';

/// 基于 MethodChannel 的平台实现。
class MethodChannelAdSignalsCore extends AdSignalsCorePlatform {
  /// 与原生平台通信的 MethodChannel。
  @visibleForTesting
  final methodChannel = const MethodChannel('ad_signals_core');

  @override
  Future<AdSignals> getSignals() async {
    final result = await methodChannel.invokeMethod<Object?>('getSignals');
    if (result is! Map) {
      throw FormatException('原生返回值应为信号 Map，实际为 ${result.runtimeType}');
    }
    return AdSignals.fromMap(result.cast<String, Object?>());
  }

  @override
  Future<String?> getSignalValue(AdSignalKey key) {
    return methodChannel.invokeMethod<String>(
      'getSignalValue',
      <String, Object?>{'key': key.nativeName},
    );
  }

  @override
  Future<bool> requestPermission(AdSignalPermission permission) async {
    final granted = await methodChannel.invokeMethod<bool>(
      'requestPermission',
      <String, Object?>{'permission': permission.nativeName},
    );
    return granted ?? false;
  }
}
