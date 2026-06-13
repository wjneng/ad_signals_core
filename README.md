# ad_signals_core

`ad_signals_core` 是一个 Flutter 插件，用于在 Android 和 iOS 上读取广告标识、应用标识、User-Agent 和本机 IP 地址。

最低支持版本：

* Android 7.0 / API 24+
* iOS 13.0+

## 支持字段

当前只保留以下字段：

| 字段 | Android | iOS | 说明 |
| --- | --- | --- | --- |
| `idfa` | null | 支持 | iOS 广告标识，需要 ATT 授权。 |
| `idfv` | null | 支持 | iOS 供应商标识。 |
| `androidId` | 支持 | null | `Settings.Secure.ANDROID_ID`。 |
| `oaid` | 支持 | null | Android OAID，依赖 Android_CN_OAID。 |
| `userAgent` | 支持 | 支持 | Android WebSettings / iOS WKWebView。 |
| `packageName` | 支持 | 支持 | Android 包名 / iOS Bundle ID。 |
| `ipAddress` | 支持 | 支持 | 本机局域网或蜂窝网络 IP，不是公网 IP。 |

已移除 IMEI、MEID、IMSI、ICCID、MAC 地址、GPS、基站、Wi-Fi 信息等高限制字段。

## 安装

```yaml
dependencies:
  ad_signals_core: ^0.0.1
```

## 使用

```dart
import 'package:ad_signals_core/ad_signals_core.dart';

final idfa = await AdSignalsCore.getIdfa();
final idfv = await AdSignalsCore.getIdfv();
final androidId = await AdSignalsCore.getAndroidId();
final oaid = await AdSignalsCore.getOaid();
final userAgent = await AdSignalsCore.getUserAgent();
final packageName = await AdSignalsCore.getPackageName();
final ipAddress = await AdSignalsCore.getIpAddress();

// 也可以一次性读取当前快照。
final signals = await AdSignalsCore.getSignals();
print(signals.idfa);
```

iOS 读取 IDFA 时，`AdSignalsCore.getIdfa()` 会在需要时自动触发 ATT 授权。用户拒绝、系统限制、未配置 `NSUserTrackingUsageDescription` 或系统返回全 0 时，结果为 `null`。

如果业务想提前控制授权时机，也可以自行调用：

```dart
final granted = await AdSignalsCore.requestTrackingPermission();
```

Android 调用 `requestTrackingPermission()` 会返回 `false`，因为 Android 没有 ATT 授权流程。

## Android 配置

插件 Manifest 只声明网络状态权限：

```xml
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

读取当前保留字段不需要 Android 运行时危险权限。

Android `minSdk` 需要不低于 24：

```kotlin
android {
    defaultConfig {
        minSdk = 24
    }
}
```

### OAID 仓库

插件集成 Android_CN_OAID `4.2.17`。如果宿主工程无法解析依赖，请在 Android 根工程或 `settings.gradle` 的仓库配置中加入：

```kotlin
repositories {
    google()
    mavenCentral()
    maven { url = uri("https://jitpack.io") }
    maven { url = uri("https://developer.huawei.com/repo") }
    maven { url = uri("https://developer.hihonor.com/repo") }
}
```

Gradle Groovy 写法：

```groovy
repositories {
    google()
    mavenCentral()
    maven { url "https://jitpack.io" }
    maven { url "https://developer.huawei.com/repo" }
    maven { url "https://developer.hihonor.com/repo" }
}
```

请只在隐私协议允许采集广告标识之后调用 OAID 相关 API。

OAID 初始化由厂商服务或 MSA 服务异步完成，应用首次启动后立即读取时可能返回 `null`。插件会在 Android 侧启动异步注册，后续再次调用 `AdSignalsCore.getOaid()` 或 `AdSignalsCore.getSignals()` 时可读取已缓存的 OAID。

## iOS 配置

iOS deployment target 需要设置为 13.0 或更高：

```ruby
platform :ios, '13.0'
```

如需读取 IDFA，在 `ios/Runner/Info.plist` 中加入 ATT 权限说明：

```xml
<key>NSUserTrackingUsageDescription</key>
<string>用于在用户授权后读取 IDFA。</string>
```

iOS IDFA 只有在用户完成 App Tracking Transparency 授权后才会返回。`AdSignalsCore.getIdfa()` 会自动处理 ATT 授权流程；如需提前控制弹窗时机，可先调用 `AdSignalsCore.requestTrackingPermission()`。模拟器或系统限制场景下，即使 ATT 已授权，系统也可能返回全 0 IDFA；插件会把全 0 识别为无效值并让 `idfa` 返回 `null`。

平台参考文档：

* Apple App Tracking Transparency：<https://developer.apple.com/documentation/apptrackingtransparency>
* Apple IDFV：<https://developer.apple.com/documentation/uikit/uidevice/identifierforvendor>
* Android 标识符最佳实践：<https://developer.android.com/training/articles/user-data-ids>

## 发布前检查

发布到 pub.dev 前建议执行：

```bash
dart format .
flutter test
flutter analyze
dart pub publish --dry-run
```
