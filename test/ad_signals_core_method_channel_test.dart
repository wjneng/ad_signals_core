import 'package:ad_signals_core/ad_signals_core.dart';
import 'package:ad_signals_core/ad_signals_core_method_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final platform = MethodChannelAdSignalsCore();
  const channel = MethodChannel('ad_signals_core');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          calls.add(methodCall);
          return switch (methodCall.method) {
            'getSignals' => <String, Object?>{
              'androidId': 'android-id',
              'oaid': 'oaid',
              'userAgent': 'ua',
              'packageName': 'com.example.app',
            },
            'getSignalValue' => 'oaid',
            'requestPermission' => true,
            _ => null,
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('getSignals 调用原生 getSignals 方法', () async {
    final signals = await platform.getSignals();

    expect(signals.androidId, 'android-id');
    expect(signals.oaid, 'oaid');
    expect(calls.single.method, 'getSignals');
  });

  test('getSignalValue 向原生侧传递字段名', () async {
    final value = await platform.getSignalValue(AdSignalKey.oaid);

    expect(value, 'oaid');
    expect(calls.single.method, 'getSignalValue');
    expect(calls.single.arguments, <String, Object?>{'key': 'oaid'});
  });

  test('requestPermission 向原生侧传递权限类型', () async {
    final granted = await platform.requestPermission(
      AdSignalPermission.tracking,
    );

    expect(granted, isTrue);
    expect(calls.single.method, 'requestPermission');
    expect(calls.single.arguments, <String, Object?>{'permission': 'tracking'});
  });
}
