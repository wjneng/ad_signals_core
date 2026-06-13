import 'package:ad_signals_core/ad_signals_core.dart';
import 'package:ad_signals_core/ad_signals_core_method_channel.dart';
import 'package:ad_signals_core/ad_signals_core_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockAdSignalsCorePlatform
    with MockPlatformInterfaceMixin
    implements AdSignalsCorePlatform {
  @override
  Future<AdSignals> getSignals() async {
    return const AdSignals(
      idfv: 'ios-idfv',
      idfa: 'ios-idfa',
      androidId: 'android-id',
      oaid: 'oaid',
      userAgent: 'ua',
      packageName: 'com.example.app',
      ipAddress: '192.168.1.8',
    );
  }

  @override
  Future<String?> getSignalValue(AdSignalKey key) async {
    return switch (key) {
      AdSignalKey.androidId => 'android-id',
      AdSignalKey.oaid => 'oaid',
      _ => null,
    };
  }

  @override
  Future<bool> requestPermission(AdSignalPermission permission) async {
    return permission == AdSignalPermission.tracking;
  }
}

void main() {
  final initialPlatform = AdSignalsCorePlatform.instance;

  tearDown(() {
    AdSignalsCorePlatform.instance = initialPlatform;
  });

  test('默认实现是 MethodChannelAdSignalsCore', () {
    expect(initialPlatform, isInstanceOf<MethodChannelAdSignalsCore>());
  });

  test('getSignals 返回原生广告信号', () async {
    AdSignalsCorePlatform.instance = MockAdSignalsCorePlatform();

    final signals = await AdSignalsCore.getSignals();

    expect(signals.idfv, 'ios-idfv');
    expect(signals.idfa, 'ios-idfa');
    expect(signals.androidId, 'android-id');
    expect(signals.oaid, 'oaid');
    expect(signals.userAgent, 'ua');
    expect(signals.packageName, 'com.example.app');
    expect(signals.ipAddress, '192.168.1.8');
  });

  test('getSignalValue 委托平台查询单个标识', () async {
    AdSignalsCorePlatform.instance = MockAdSignalsCorePlatform();

    final androidId = await AdSignalsCore.getSignalValue(AdSignalKey.androidId);

    expect(androidId, 'android-id');
  });

  test('requestPermission 委托平台申请授权', () async {
    AdSignalsCorePlatform.instance = MockAdSignalsCorePlatform();

    final granted = await AdSignalsCore.requestTrackingPermission();

    expect(granted, isTrue);
  });

  test('AdSignals 可以解析嵌套原生 Map', () {
    final signals = AdSignals.fromMap(<String, Object?>{
      'idfv': 'ios-idfv',
      'idfa': 'ios-idfa',
      'androidId': 'android-id',
      'oaid': 'oaid',
      'userAgent': 'ua',
      'packageName': 'com.example.app',
      'ipAddress': '10.0.0.5',
    });

    expect(signals.toMap()['oaid'], 'oaid');
    expect(signals.toMap()['ipAddress'], '10.0.0.5');
  });
}
