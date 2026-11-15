package com.marcbantu.africa.ui

import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.Session
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

/**
 * Watches for incoming calls while the app is not in the foreground.
 *
 * The backend already exposes `GET /api/calls/incoming`; this service polls it
 * on a foreground service and raises a full-screen notification with a looping
 * ringtone. That is what makes a call ring with the app closed, without
 * Firebase Cloud Messaging.
 *
 * Trade-off: a persistent low-importance notification while it runs. It stops
 * itself when the user signs out.
 */
class CallListenerService : Service() {

    companion object {
        private const val NOTIFICATION_ID = 7103
        private const val POLL_MS = 12_000L

        @Volatile
        var running: Boolean = false
            private set

        fun start(ctx: Context) {
            val intent = Intent(ctx, CallListenerService::class.java)
            runCatching {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) ctx.startForegroundService(intent)
                else ctx.startService(intent)
            }
        }

        fun stop(ctx: Context) {
            runCatching { ctx.stopService(Intent(ctx, CallListenerService::class.java)) }
        }
    }

    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private var ringingCallId = -1

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        running = true
        startForeground(NOTIFICATION_ID, CallNotifications.listener(this))
        ActivityLog.d("call", "listener service started")
        scope.launch { pollLoop() }
    }

    private suspend fun pollLoop() {
        while (scope.isActive) {
            if (!Session.isLoggedIn) {
                ActivityLog.d("call", "listener stopping: signed out")
                stopSelf()
                return
            }
            val res = Api.get("/api/calls/incoming", cache = false)
            val call = res.obj?.obj("call")
            if (call != null && call.s("status") == "ringing" && call.i("id") > 0) {
                val id = call.i("id")
                if (id != ringingCallId && !CallActivity.active) {
                    ringingCallId = id
                    val name = call.s("caller_name", default = "Farmer")
                    ActivityLog.d("call", "incoming $id from $name")
                    CallNotifications.showIncoming(
                        this,
                        id,
                        call.i("caller_id"),
                        name,
                        call.s("call_type") == "video",
                    )
                }
            } else if (ringingCallId != -1) {
                ringingCallId = -1
                CallNotifications.clearIncoming(this)
            }
            delay(POLL_MS)
        }
    }

    override fun onDestroy() {
        running = false
        CallNotifications.clearIncoming(this)
        scope.cancel()
        ActivityLog.d("call", "listener service stopped")
        super.onDestroy()
    }
}
