import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:ad_signals_core/ad_signals_core.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('getSignals 返回信号数据', (WidgetTester tester) async {
    final signals = await AdSignalsCore.getSignals();

    expect(signals.toMap(), isA<Map<String, Object?>>());
  });
}
