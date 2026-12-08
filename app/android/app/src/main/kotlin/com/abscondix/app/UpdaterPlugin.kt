package com.abscondix.app

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * 应用内自更新通道（2026-09-20）：Dart 侧下载 APK 到应用外部专属目录后，
 * 经 FileProvider 授予系统安装器读权限并拉起（ACTION_VIEW）。
 *
 * Android 安全模型：不允许静默自装——最终安装必须用户在系统安装器确认；
 * Android 8+ 还需先授予"允许安装未知应用"（本应用维度，一次性），
 * canInstall() 供 Dart 判断，openInstallSettings() 直达对应设置页。
 */
class UpdaterPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private var context: Context? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "abscondix/updater").also {
            it.setMethodCallHandler(this)
        }
        context = binding.applicationContext
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        context = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val ctx = context ?: run {
            result.error("NO_CONTEXT", "引擎未挂载", null)
            return
        }
        when (call.method) {
            "canInstall" -> {
                val ok = Build.VERSION.SDK_INT < 26 ||
                    ctx.packageManager.canRequestPackageInstalls()
                result.success(ok)
            }
            "openInstallSettings" -> {
                if (Build.VERSION.SDK_INT >= 26) {
                    ctx.startActivity(
                        Intent(
                            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.parse("package:${ctx.packageName}")
                        ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    )
                }
                result.success(true)
            }
            "install" -> {
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("BAD_ARGS", "path 必填", null)
                    return
                }
                try {
                    val file = File(path)
                    if (!file.exists()) {
                        result.error("NO_FILE", "APK 不存在: $path", null)
                        return
                    }
                    val uri = FileProvider.getUriForFile(
                        ctx, "${ctx.packageName}.fileprovider", file
                    )
                    val i = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(uri, "application/vnd.android.package-archive")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    ctx.startActivity(i)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("INSTALL_FAIL", e.message, null)
                }
            }
            else -> result.notImplemented()
        }
    }
}
