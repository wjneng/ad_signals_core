package com.ad.signals.ad_signals_core

import android.annotation.SuppressLint
import android.app.Application
import android.content.Context
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.webkit.WebSettings
import com.github.gzuliyujiang.oaid.DeviceIdentifier
import com.github.gzuliyujiang.oaid.IRegisterCallback
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.net.Inet4Address
import java.net.NetworkInterface
import java.util.concurrent.Executors

/** 广告信号采集插件 Android 实现。 */
class AdSignalsCorePlugin :
    FlutterPlugin,
    MethodChannel.MethodCallHandler {
    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val worker = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    @Volatile private var cachedOaid: String? = null
    @Volatile private var oaidRegisterStarted = false

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "ad_signals_core")
        channel.setMethodCallHandler(this)
        registerOaid()
    }

    override fun onMethodCall(
        call: MethodCall,
        result: MethodChannel.Result
    ) {
        when (call.method) {
            "getSignals" -> runOnWorker(result) { collectSignals() }
            "getSignalValue" -> runOnWorker(result) {
                getSignalValue(call.argument<String>("key"))
            }
            "requestPermission" -> result.success(false)
            else -> result.notImplemented()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }

    private fun runOnWorker(
        result: MethodChannel.Result,
        action: () -> Any?
    ) {
        worker.execute {
            try {
                val value = action()
                mainHandler.post { result.success(value) }
            } catch (error: Throwable) {
                mainHandler.post {
                    result.error(
                        "collect_failed",
                        error.message ?: "采集信号失败。",
                        null,
                    )
                }
            }
        }
    }

    private fun collectSignals(): Map<String, Any?> {
        return mapOf(
            "idfv" to null,
            "idfa" to null,
            "androidId" to readAndroidId(),
            "oaid" to readOaid(),
            "userAgent" to readUserAgent(),
            "packageName" to context.packageName,
            "ipAddress" to readIpAddress(),
        )
    }

    private fun getSignalValue(key: String?): String? {
        return when (key) {
            "androidId" -> readAndroidId()
            "oaid" -> readOaid()
            "userAgent" -> readUserAgent()
            "packageName" -> context.packageName
            "ipAddress" -> readIpAddress()
            else -> null
        }
    }

    @SuppressLint("HardwareIds")
    private fun readAndroidId(): String? {
        return clean(
            Settings.Secure.getString(
                context.contentResolver,
                Settings.Secure.ANDROID_ID,
            ),
        )
    }

    private fun readOaid(): String? {
        clean(cachedOaid)?.let { return it }
        registerOaid()
        clean(DeviceIdentifier.getOAID(context))?.let {
            cachedOaid = it
            return it
        }
        return clean(cachedOaid) ?: clean(DeviceIdentifier.getOAID(context))
    }

    private fun registerOaid() {
        if (oaidRegisterStarted) {
            return
        }
        oaidRegisterStarted = true
        try {
            val application = context.applicationContext as? Application ?: return
            DeviceIdentifier.register(application, true, object : IRegisterCallback {
                override fun onComplete() {
                    cachedOaid = clean(DeviceIdentifier.getOAID(context))
                }

                override fun onComplete(clientId: String?, error: Exception?) {
                    cachedOaid = clean(DeviceIdentifier.getOAID(context))
                        ?: clean(clientId)?.takeUnless { it.contains("|") }
                }
            })
        } catch (_: Throwable) {
        }
    }

    private fun readUserAgent(): String? {
        return try {
            clean(WebSettings.getDefaultUserAgent(context))
        } catch (_: Throwable) {
            null
        }
    }

    private fun readIpAddress(): String? {
        return try {
            NetworkInterface.getNetworkInterfaces()
                .toList()
                .flatMap { networkInterface -> networkInterface.inetAddresses.toList() }
                .firstOrNull { address ->
                    !address.isLoopbackAddress && address is Inet4Address
                }
                ?.hostAddress
        } catch (_: Throwable) {
            null
        }
    }

    private fun clean(value: String?): String? {
        val text = value?.trim()
        return text?.takeUnless { it.isEmpty() || it.equals("unknown", true) }
    }
}
