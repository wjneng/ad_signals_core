## 0.0.1

* 初始版本。
* 新增 `AdSignalsCore.getSignals()`，用于读取当前平台可用的广告、应用和网络基础信号快照。
* 新增 `AdSignalsCore.getIdfa()`、`getIdfv()`、`getAndroidId()`、`getOaid()`、`getUserAgent()`、`getPackageName()`、`getIpAddress()`，用于逐项异步读取。
* 新增 `AdSignalsCore.requestTrackingPermission()`，iOS 可手动触发 ATT 授权后刷新 IDFA。
* Android 支持读取 Android ID、OAID、UA、包名和本机 IP 地址。
* iOS 支持读取 IDFV、IDFA、UA、Bundle ID 和本机 IP 地址。
