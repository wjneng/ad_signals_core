import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ad_signals_core_example/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('ad_signals_core');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
          return switch (methodCall.method) {
            'getSignals' => <String, Object?>{
              'idfv': null,
              'idfa': null,
              'androidId': 'android-id',
              'packageName': 'com.example.app',
            },
            'getSignalValue' => _mockSignalValue(
              (methodCall.arguments as Map<Object?, Object?>?)?['key'],
            ),
            'requestPermission' => true,
            _ => null,
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  testWidgets('显示刷新按钮', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(find.text('刷新全部'), findsOneWidget);
  });

  testWidgets('启动刷新失败时不会因为提示组件崩溃', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}

String? _mockSignalValue(Object? key) {
  return switch (key) {
    'idfa' => null,
    'idfv' => 'ios-idfv',
    'androidId' => 'android-id',
    'oaid' => 'oaid',
    'userAgent' => 'ua',
    'packageName' => 'com.example.app',
    'ipAddress' => '10.0.2.15',
    _ => null,
  };
}
