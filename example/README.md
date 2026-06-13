# ad_signals_core 示例

这个示例用于演示如何调用 `ad_signals_core`。

运行示例后，页面会展示 IDFA、IDFV、Android ID、OAID、UA、Package/Bundle ID 和本机 IP 地址。

iOS 调用 `AdSignalsCore.getIdfa()` 时会在需要时自动触发 ATT 授权弹窗。
