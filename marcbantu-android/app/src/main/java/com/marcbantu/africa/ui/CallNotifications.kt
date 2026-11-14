package com.marcbantu.africa.ui

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.Ringtone
import android.media.RingtoneManager
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.app.NotificationCompat
import com.marcbantu.africa.R

/**
 * Call notifications, ringing and vibration.
 *
 * Incoming calls are raised as a high-importance notification with a
 * full-screen intent, so the call screen appears even when the app is in the
 * background. A ringtone loops while the call is ringing, because a channel
 * sound cannot repeat itself.
 */
object CallNotifications {

    const val CHANNEL_INCOMING = "marcbantu_calls"
    const val CHANNEL_ONGOING = "marcbantu_call_active"

    private const val ID_INCOMING = 7101
    private const val ID_ONGOING = 7102

    private var ringtone: Ringtone? = null
    private var vibrator: Vibrator? = null

    fun createChannels(ctx: Context) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

        val incoming = NotificationChannel(
            CHANNEL_INCOMING,
            "Incoming calls",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Rings when another farmer calls you"
            setSound(null, null)          // the looping Ringtone handles sound
            enableVibration(true)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        nm.createNotificationChannel(incoming)

        val ongoing = NotificationChannel(
            CHANNEL_ONGOING,
            "Ongoing call",
            NotificationManager.IMPORTANCE_LOW,
        ).apply { description = "Shown while you are in a call" }
        nm.createNotificationChannel(ongoing)
    }

    /** Full-screen intent straight into the call screen. */
    private fun callIntent(ctx: Context, callId: Int, peerId: Int, peerName: String, video: Boolean): Intent =
        Intent(ctx, CallActivity::class.java).apply {
            putExtra(CallActivity.EXTRA_CALL_ID, callId)
            putExtra(CallActivity.EXTRA_PEER_ID, peerId)
            putExtra(CallActivity.EXTRA_PEER_NAME, peerName)
            putExtra(CallActivity.EXTRA_IS_CALLER, false)
            putExtra(CallActivity.EXTRA_VIDEO, video)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        }

    fun showIncoming(ctx: Context, callId: Int, peerId: Int, peerName: String, video: Boolean) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val full = PendingIntent.getActivity(
            ctx, callId, callIntent(ctx, callId, peerId, peerName, video),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val builder = NotificationCompat.Builder(ctx, CHANNEL_INCOMING)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(if (video) "Incoming video call" else "Incoming call")
            .setContentText(peerName)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setOngoing(true)
            .setAutoCancel(false)
            .setFullScreenIntent(full, true)
            .setContentIntent(full)

        nm.notify(ID_INCOMING, builder.build())
        startRinging(ctx)
    }

    fun clearIncoming(ctx: Context) {
        val nm = ctx.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        nm.cancel(ID_INCOMING)
        stopRinging()
    }

    /** Foreground notification for the active call (keeps audio alive). */
    fun ongoing(ctx: Context, peerName: String, video: Boolean): Notification {
        val open = PendingIntent.getActivity(
            ctx, 0, Intent(ctx, CallActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        return NotificationCompat.Builder(ctx, CHANNEL_ONGOING)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(if (video) "Video call in progress" else "Call in progress")
            .setContentText(peerName)
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_CALL)
            .setContentIntent(open)
            .build()
    }

    /** Notification for the listener service so Android keeps it alive. */
    fun listener(ctx: Context): Notification =
        NotificationCompat.Builder(ctx, CHANNEL_ONGOING)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle("Marcbantu")
            .setContentText("Ready for calls and messages")
            .setOngoing(true)
            .setPriority(NotificationCompat.PRIORITY_MIN)
            .build()

    // ------------------------------------------------------------------ sound
    private fun startRinging(ctx: Context) {
        runCatching {
            if (ringtone?.isPlaying == true) return
            val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val r = RingtoneManager.getRingtone(ctx.applicationContext, uri) ?: return
            r.audioAttributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()
            if (android.os.Build.VERSION.SDK_INT >= 28) r.isLooping = true
            r.play()
            ringtone = r
        }
        runCatching {
            val v = if (android.os.Build.VERSION.SDK_INT >= 31) {
                (ctx.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager).defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                ctx.getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            val pattern = longArrayOf(0, 800, 600)
            if (android.os.Build.VERSION.SDK_INT >= 26) {
                v.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                v.vibrate(pattern, 0)
            }
            vibrator = v
        }
    }

    fun stopRinging() {
        runCatching { ringtone?.stop() }
        ringtone = null
        runCatching { vibrator?.cancel() }
        vibrator = null
    }
}
