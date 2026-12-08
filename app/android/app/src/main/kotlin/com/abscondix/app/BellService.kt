package com.abscondix.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper

/**
 * 铃声前台服务：USAGE_ALARM 流循环播放，点前台通知/主通知或打开应用停止，
 * 最长 60s 自停（config 语义见 Dart 侧 bell 相关取参——原生侧常量：60_000ms）。
 */
class BellService : Service() {
    private var player: MediaPlayer? = null
    private val handler = Handler(Looper.getMainLooper())
    private val timeout = Runnable { stopSelf() }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            stopSelf()
            return START_NOT_STICKY
        }
        startForeground(NOTIF_ID, buildNotification())
        play()
        handler.removeCallbacks(timeout)
        handler.postDelayed(timeout, AUTO_STOP_MS) // 60s 自停
        return START_NOT_STICKY
    }

    private fun play() {
        if (player != null) return
        try {
            // 音色可换（2026-09-11）：prefs bell_style 存资源名（原生自持——
            // 触发时 Flutter 可能不在场）；解析失败回退默认。
            // openRawResourceFd 走文件描述符直载（MIUI 媒体栈不认数字 id URI 实锚）
            // 2026-10-14 版权批：abscondix_bell（来源未记录）已删——末级回退
            // 改自制合成音 bell_marimba（38f5458 零版权自制族）
            val style = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
                .getString(KEY_STYLE, DEFAULT_STYLE) ?: DEFAULT_STYLE
            var resId = resources.getIdentifier(style, "raw", packageName)
            if (resId == 0) resId = resources.getIdentifier(DEFAULT_STYLE, "raw", packageName)
            if (resId == 0) resId = R.raw.bell_marimba
            val afd = resources.openRawResourceFd(resId)
            player = MediaPlayer().apply {
                setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM) // 闹钟流——绕开 MIUI 渠道声劫持的核心
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build()
                )
                setDataSource(afd.fileDescriptor, afd.startOffset, afd.declaredLength)
                afd.close()
                isLooping = true
                setOnErrorListener { _, _, _ -> true } // 播放失败静默（通知视觉/振动仍有效）
                prepare()
                start()
            }
        } catch (e: Exception) {
            // 铃声是增强：任何失败静默降级（通知视觉/振动不受影响），
            // 绝不抛——实锚：prepare 异常曾致服务崩溃进程被杀
            player?.run { runCatching { release() } }
            player = null
            stopSelf()
        }
    }

    private fun buildNotification(): Notification {
        val nm = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    getString(R.string.bell_channel_name),
                    NotificationManager.IMPORTANCE_LOW // 前台保活通知本身不响不振动
                ).apply { setSound(null, null); enableVibration(false) }
            )
        }
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val stop = PendingIntent.getService(
            this, 1,
            Intent(this, BellService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val builder =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
                Notification.Builder(this, CHANNEL_ID)
            else Notification.Builder(this)
        return builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(getString(R.string.bell_service_title))
            .setContentText(getString(R.string.bell_service_text))
            .setContentIntent(open)
            .addAction(0, getString(R.string.bell_service_stop), stop)
            .setOngoing(true)
            .build()
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        player?.run { if (isPlaying) stop(); release() }
        player = null
        super.onDestroy()
    }

    companion object {
        const val CHANNEL_ID = "abscondix_bell_service"
        const val NOTIF_ID = 9_100_000 // 与业务通知 id 空间（hash）无冲突
        const val ACTION_STOP = "com.abscondix.app.BELL_STOP"
        const val AUTO_STOP_MS = 60_000L
        const val PREFS = "abscondix_bell"
        const val KEY_STYLE = "bell_style"
        const val DEFAULT_STYLE = "bell_marimba"
    }
}
