package com.marcbantu.africa.ui

import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * Keeps an active call alive while the screen is off or the app is
 * backgrounded.
 *
 * WebRTC audio lives in the process; without a foreground service Android is
 * free to freeze or kill that process when the Activity stops, which is why
 * calls previously dropped as soon as the phone locked. The service holds a
 * partial wake lock for the duration and shows a low-importance ongoing
 * notification.
 */
class CallService : Service() {

    companion object {
        const val ACTION_START = "com.marcbantu.africa.CALL_START"
        const val ACTION_STOP = "com.marcbantu.africa.CALL_STOP"
        const val EXTRA_PEER = "peer"
        const val EXTRA_VIDEO = "video"
        private const val NOTIFICATION_ID = 7102

        fun start(ctx: Context, peer: String, video: Boolean) {
            val intent = Intent(ctx, CallService::class.java).apply {
                action = ACTION_START
                putExtra(EXTRA_PEER, peer)
                putExtra(EXTRA_VIDEO, video)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) ctx.startForegroundService(intent)
            else ctx.startService(intent)
        }

        fun stop(ctx: Context) {
            runCatching {
                ctx.startService(Intent(ctx, CallService::class.java).setAction(ACTION_STOP))
            }
        }
    }

    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_STOP) {
            shutdown()
            return START_NOT_STICKY
        }

        val peer = intent?.getStringExtra(EXTRA_PEER) ?: "Farmer"
        val video = intent?.getBooleanExtra(EXTRA_VIDEO, false) ?: false

        startForeground(NOTIFICATION_ID, CallNotifications.ongoing(this, peer, video))

        if (wakeLock == null) {
            wakeLock = (getSystemService(Context.POWER_SERVICE) as PowerManager)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "marcbantu:call")
                .apply {
                    setReferenceCounted(false)
                    acquire(60 * 60 * 1000L)   // safety cap: one hour
                }
        }
        return START_STICKY
    }

    private fun shutdown() {
        runCatching { wakeLock?.release() }
        wakeLock = null
        runCatching { stopForeground(true) }
        stopSelf()
    }

    override fun onDestroy() {
        runCatching { wakeLock?.release() }
        wakeLock = null
        super.onDestroy()
    }
}
