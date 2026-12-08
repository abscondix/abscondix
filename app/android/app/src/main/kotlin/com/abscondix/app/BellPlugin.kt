package com.abscondix.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * 提醒铃声通道（2026-09-10 MIUI 渠道声劫持治本）：
 * 自有 alarmClock 闹钟到点 → BellReceiver → BellService 前台服务用
 * USAGE_ALARM 直接播放 res/raw/abscondix_bell.wav（走闹钟流，绕开 MIUI 对第三方
 * app NotificationChannel sound 的路由/静默——全方案渠道声实锚不响）。
 *
 * 与 flutter_local_notifications 平行挂同 id 同时刻：通知（视觉+振动）归插件，
 * 铃声归本通道；Dart 层 NotifyService 透明同步，开关自管（meta bell_enabled）。
 */
class BellPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "abscondix/bell").also {
            it.setMethodCallHandler(this)
        }
        context = binding.applicationContext
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    companion object {
        private const val PREFS = "abscondix_bell"
        private const val KEY_IDS = "scheduled_ids"
        var context: Context? = null

        fun pendingIntent(ctx: Context, id: Int): PendingIntent {
            val intent = Intent(ctx, BellReceiver::class.java)
                .putExtra("id", id)
                .setAction("com.abscondix.app.BELL.$id")
            return PendingIntent.getBroadcast(
                ctx, id, intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        fun alarmManager(ctx: Context): AlarmManager =
            ctx.getSystemService(Context.ALARM_SERVICE) as AlarmManager

        /** 挂一个铃声闹钟（setAlarmClock：系统闹钟级精确，免 exact 权限不受 Doze 压制）。
         * 持久化 `id:atEpochMillis`（B7-015：重启后 BellBootReceiver 据此重挂）。 */
        fun schedule(ctx: Context, id: Int, atEpochMillis: Long) {
            setAlarm(ctx, id, atEpochMillis)
            val next = entries(ctx).toMutableMap()
            next[id] = atEpochMillis
            writeEntries(ctx, next)
        }

        /** 仅设系统闹钟（不写持久化——reschedule 重建路径用） */
        private fun setAlarm(ctx: Context, id: Int, atEpochMillis: Long) {
            val am = alarmManager(ctx)
            val show = PendingIntent.getActivity(
                ctx, id,
                Intent(ctx, MainActivity::class.java),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            am.setAlarmClock(
                AlarmManager.AlarmClockInfo(atEpochMillis, show),
                pendingIntent(ctx, id)
            )
        }

        fun cancel(ctx: Context, id: Int) {
            alarmManager(ctx).cancel(pendingIntent(ctx, id))
            val next = entries(ctx).toMutableMap()
            next.remove(id)
            writeEntries(ctx, next)
        }

        fun cancelAll(ctx: Context) {
            val ids = ids(ctx)
            for (s in ids) s.split(":").firstOrNull()?.toIntOrNull()?.let { cancel(ctx, it) }
        }

        fun ids(ctx: Context): MutableSet<String> =
            ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getStringSet(KEY_IDS, mutableSetOf())?.toMutableSet() ?: mutableSetOf()

        /** 排期表 id→atEpochMillis（B7-015；旧格式纯 id 条目无法重挂，解析即淘汰） */
        fun entries(ctx: Context): Map<Int, Long> {
            val out = mutableMapOf<Int, Long>()
            for (s in ids(ctx)) {
                val parts = s.split(":")
                val id = parts.getOrNull(0)?.toIntOrNull() ?: continue
                val at = parts.getOrNull(1)?.toLongOrNull() ?: continue
                out[id] = at
            }
            return out
        }

        private fun writeEntries(ctx: Context, map: Map<Int, Long>) {
            ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .edit()
                .putStringSet(KEY_IDS, map.map { "${it.key}:${it.value}" }.toSet())
                .apply()
        }

        /** 重启/更新后重挂未来排期（B7-015）：已过期条目丢弃（错过不补响）——
         * 与 flutter_local_notifications 的 boot receiver 重挂通知平行。 */
        fun rescheduleFromBoot(ctx: Context) {
            val now = System.currentTimeMillis()
            val keep = mutableMapOf<Int, Long>()
            for ((id, at) in entries(ctx)) {
                if (at > now) {
                    setAlarm(ctx, id, at)
                    keep[id] = at
                }
            }
            writeEntries(ctx, keep)
        }
    }

    private var previewPlayer: MediaPlayer? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val ctx = context
        if (ctx == null) {
            result.error("no_context", "bell context not ready", null)
            return
        }
        try {
            when (call.method) {
                "schedule" -> {
                    val id = call.argument<Int>("id")!!
                    val at = (call.argument<Any>("at") as Number).toLong()
                    schedule(ctx, id, at)
                    result.success(true)
                }
                "cancel" -> {
                    cancel(ctx, call.argument<Int>("id")!!)
                    result.success(true)
                }
                "cancelAll" -> {
                    cancelAll(ctx)
                    result.success(true)
                }
                "stop" -> {
                    ctx.stopService(Intent(ctx, BellService::class.java))
                    result.success(true)
                }
                // 音色选择（2026-09-11）：写原生 prefs（触发时 Flutter 可不在场，
                // 真源在原生侧；Dart meta 为 UI 展示镜像）
                "setStyle" -> {
                    val name = call.argument<String>("name")!!
                    ctx.getSharedPreferences(BellService.PREFS, Context.MODE_PRIVATE)
                        .edit().putString(BellService.KEY_STYLE, name).apply()
                    result.success(true)
                }
                // 试听：前台播 2.5s 自动停（不走 FGS——调用时 app 在前台）
                "preview" -> {
                    val name = call.argument<String>("name")!!
                    previewPlayer?.run { runCatching { stop(); release() } }
                    val resId = ctx.resources.getIdentifier(name, "raw", ctx.packageName)
                    if (resId == 0) {
                        result.error("bad_style", "unknown raw resource: $name", null)
                        return
                    }
                    val afd = ctx.resources.openRawResourceFd(resId)
                    previewPlayer = MediaPlayer().apply {
                        setAudioAttributes(
                            AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_ALARM)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build()
                        )
                        setDataSource(afd.fileDescriptor, afd.startOffset, afd.declaredLength)
                        afd.close()
                        setOnErrorListener { _, _, _ -> true }
                        prepare()
                        start()
                    }
                    android.os.Handler(android.os.Looper.getMainLooper())
                        .postDelayed({
                            previewPlayer?.run { runCatching { stop(); release() } }
                            previewPlayer = null
                        }, 2_500)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("bell_error", e.message, null)
        }
    }
}

/** 铃声闹钟到点：转起前台服务播放（BroadcastReceiver 10s 限制内不能播 60s）。
 * setAlarmClock 触发链在 FGS 后台启动豁免清单内。 */
class BellReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra("id", 0)
        context.startForegroundService(
            Intent(context, BellService::class.java).putExtra("id", id)
        )
    }
}

/** 重启/应用更新后重挂铃声闹钟（审查 CR-B7-015）：插件 boot receiver 只重挂
 * 通知——本通道平行重挂铃声（排期持久化见 BellPlugin.schedule）。 */
class BellBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON" ->
                BellPlugin.rescheduleFromBoot(context.applicationContext)
        }
    }
}
