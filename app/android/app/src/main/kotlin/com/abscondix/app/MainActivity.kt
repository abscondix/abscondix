package com.abscondix.app

import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // 2026-10-25 截图链修复：integration_test 属 dev_dependencies，新版
        // flutter drive 不再注入注册（GeneratedPluginRegistrant 只认
        // regular deps）→ convertFlutterSurfaceToImage MissingPluginException
        // （Android 段截图链全断实锚）。仅 debug 注册（FLAG_DEBUGGABLE 运行
        // 时判定）；**反射加载**——dev 依赖的 android 模块只在 debug variant
        // classpath（直接类引用 release 编译 Unresolved 实锚）。
        val isDebugBuild = (applicationInfo.flags and
                android.content.pm.ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (isDebugBuild) {
            try {
                val plugin = Class.forName(
                    "dev.flutter.plugins.integration_test.IntegrationTestPlugin")
                    .getDeclaredConstructor().newInstance()
                flutterEngine.plugins.add(
                    plugin as io.flutter.embedding.engine.plugins.FlutterPlugin)
            } catch (_: Exception) {
                // 类缺失=非 drive 环境（普通 debug 运行），无碍
            }
        }
        flutterEngine.plugins.add(BellPlugin()) // 提醒铃声通道（2026-09-10）
        flutterEngine.plugins.add(UpdaterPlugin()) // 应用内自更新通道（2026-09-20）
        flutterEngine.plugins.add(OcrPlugin()) // 端上 OCR 通道（2026-10-19 A 方案：去 Flutter 插件）
        // 防截屏/录屏通道（审查 CR-B5-010）：保险库明文可见期间挂 FLAG_SECURE
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "abscondix/secure")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecure" -> {
                        val on = call.arguments as? Boolean ?: false
                        if (on) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
