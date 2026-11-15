package com.marcbantu.africa.data

import android.content.Context
import android.util.Log
import androidx.compose.runtime.mutableStateListOf
import java.io.File
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * On-device activity log.
 *
 * Every API call, parse failure, network error, crash and sync event is written
 * here. It exists because the app previously swallowed failures silently (a
 * failed chat load rendered as "Start the conversation"), which made bugs
 * impossible to diagnose from a phone.
 *
 * Where it lives:
 *   files/logs/activity.log          (inside the app's private files dir)
 *
 * Reading it without root (debug builds only):
 *   adb shell run-as com.marcbantu.africa.debug cat files/logs/activity.log
 *
 * Or in the app: More -> Settings -> Diagnostics -> Activity log, with a
 * Share button that hands the text to any app (email, WhatsApp, notes).
 */
object ActivityLog {

    private const val LOGCAT_TAG = "Marcbantu"
    private const val MAX_MEMORY_LINES = 800
    private const val MAX_FILE_BYTES = 1_000_000L

    /** When true, successful responses also log their shape (useful while debugging). */
    var verbose: Boolean = true

    /** Lines shown in the Activity log screen; newest last. */
    val entries = mutableStateListOf<String>()

    private var dir: File? = null

    fun init(ctx: Context) {
        val d = File(ctx.applicationContext.filesDir, "logs")
        runCatching { d.mkdirs() }
        dir = d
        // Seed the screen with the tail of the previous run so nothing is lost on restart.
        runCatching {
            val f = logFile() ?: return@runCatching
            if (f.exists()) f.readLines().takeLast(MAX_MEMORY_LINES).forEach { entries.add(it) }
        }
    }

    fun logFile(): File? = dir?.let { File(it, "activity.log") }

    /** Records one line: timestamped, mirrored to logcat, kept in memory and on disk. */
    @Synchronized
    fun d(tag: String, message: String) {
        val line = "${stamp()} [$tag] $message"
        Log.d(LOGCAT_TAG, line)
        entries.add(line)
        while (entries.size > MAX_MEMORY_LINES) entries.removeAt(0)
        append(line)
    }

    /** Records an exception with a trimmed stack trace. */
    fun e(tag: String, message: String, error: Throwable? = null) {
        d(tag, if (error == null) message else "$message | ${error.javaClass.simpleName}: ${error.message}")
        error?.stackTrace?.take(12)?.forEach { d(tag, "   at $it") }
    }

    fun text(): String = entries.joinToString("\n")

    /**
     * A stable copy for the UI.
     *
     * Appends happen on background threads; iterating the live list during
     * composition threw ConcurrentModificationException. Writers and this
     * reader share the same monitor, so the copy is always consistent.
     */
    @Synchronized
    fun snapshot(): List<String> = entries.toList()

    @Synchronized
    fun clear() {
        entries.clear()
        runCatching { logFile()?.delete() }
    }

    /** Captures uncaught exceptions so a crash leaves a readable trail. */
    fun installCrashHandler() {
        val previous = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
            runCatching {
                d("crash", "UNCAUGHT on ${thread.name}: ${throwable.javaClass.name}: ${throwable.message}")
                throwable.stackTrace.take(40).forEach { d("crash", "   at $it") }
                throwable.cause?.let { c ->
                    d("crash", "caused by ${c.javaClass.name}: ${c.message}")
                    c.stackTrace.take(20).forEach { d("crash", "   at $it") }
                }
            }
            previous?.uncaughtException(thread, throwable)
        }
    }

    private fun append(line: String) {
        val f = logFile() ?: return
        runCatching {
            if (f.exists() && f.length() > MAX_FILE_BYTES) {
                val kept = f.readLines().takeLast(MAX_MEMORY_LINES)
                f.writeText(kept.joinToString("\n", postfix = "\n"))
            }
            f.appendText(line + "\n")
        }
    }

    private fun stamp(): String =
        SimpleDateFormat("MM-dd HH:mm:ss.SSS", Locale.US).format(Date())
}
