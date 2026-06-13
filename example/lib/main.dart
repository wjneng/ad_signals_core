import 'package:ad_signals_core/ad_signals_core.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String? idfa;
  String? idfv;
  String? androidId;
  String? oaid;
  String? userAgent;
  String? packageName;
  String? ipAddress;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future<void> refresh() async {
    setState(() => loading = true);
    idfa = await AdSignalsCore.getIdfa();
    idfv = await AdSignalsCore.getIdfv();
    androidId = await AdSignalsCore.getAndroidId();
    oaid = await AdSignalsCore.getOaid();
    userAgent = await AdSignalsCore.getUserAgent();
    packageName = await AdSignalsCore.getPackageName();
    ipAddress = await AdSignalsCore.getIpAddress();
    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> refreshOaid() async {
    oaid = await AdSignalsCore.getOaid();
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Ad Signals Core')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            Wrap(
              spacing: 8,
              children: <Widget>[
                FilledButton(
                  onPressed: loading ? null : refresh,
                  child: Text(loading ? '读取中...' : '刷新全部'),
                ),
                OutlinedButton(
                  onPressed: refreshOaid,
                  child: const Text('刷新 OAID'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _row('IDFA', idfa),
            _row('IDFV', idfv),
            _row('Android ID', androidId),
            _row('OAID', oaid),
            _row('UA', userAgent),
            _row('Package / Bundle ID', packageName),
            _row('IP 地址', ipAddress),
          ],
        ),
      ),
    );
  }

  Widget _row(String title, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          SelectableText(value ?? 'null'),
        ],
      ),
    );
  }
}
