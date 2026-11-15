package com.marcbantu.africa.ui.screens

import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.content.Intent
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.text.selection.SelectionContainer
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ContentCopy
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Share
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.ui.AppScaffold
import com.marcbantu.africa.ui.toast

/** Diagnostic viewer for [ActivityLog] — every API call, parse failure and crash. */
@Composable
fun ActivityLogScreen() {
    val ctx = LocalContext.current

    AppScaffold(
        "Activity log",
        subtitle = "${ActivityLog.entries.size} lines · ${ActivityLog.logFile()?.let { "${it.length() / 1024} KB" } ?: "memory only"}",
        actions = {
            IconButton(onClick = { copyLog(ctx) }) { Icon(Icons.Default.ContentCopy, "Copy") }
            IconButton(onClick = { shareLog(ctx) }) { Icon(Icons.Default.Share, "Share") }
            IconButton(onClick = { ActivityLog.clear(); toast(ctx, "Activity log cleared") }) {
                Icon(Icons.Default.Delete, "Clear")
            }
        },
    ) { pad ->
        Column(Modifier.padding(pad).fillMaxSize()) {
            Text(
                "Path: ${ActivityLog.logFile()?.absolutePath ?: "not initialised"}",
                style = MaterialTheme.typography.labelSmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 6.dp),
                maxLines = 2,
                overflow = TextOverflow.Ellipsis,
            )
            Row(
                Modifier.fillMaxWidth().padding(horizontal = 16.dp, vertical = 4.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
            ) {
                OutlinedButton(onClick = { shareLog(ctx) }) { Text("Share log") }
                OutlinedButton(onClick = { copyLog(ctx); toast(ctx, "Copied") }) { Text("Copy all") }
            }
            HorizontalDivider(Modifier.padding(top = 8.dp))
            if (ActivityLog.entries.isEmpty()) {
                Text(
                    "Nothing logged yet.",
                    Modifier.padding(16.dp),
                    style = MaterialTheme.typography.bodyMedium,
                )
            } else {
                SelectionContainer {
                    LazyColumn(
                        Modifier.fillMaxSize().background(MaterialTheme.colorScheme.surface),
                    ) {
                        items(ActivityLog.snapshot().asReversed()) { line ->
                            Text(
                                line,
                                Modifier.fillMaxWidth().padding(horizontal = 12.dp, vertical = 2.dp),
                                style = MaterialTheme.typography.labelSmall,
                                fontFamily = FontFamily.Monospace,
                            )
                        }
                    }
                }
            }
        }
    }
}

private fun copyLog(ctx: Context) {
    val cm = ctx.getSystemService(Context.CLIPBOARD_SERVICE) as ClipboardManager
    cm.setPrimaryClip(ClipData.newPlainText("Marcbantu activity log", ActivityLog.text().takeLast(200_000)))
}

private fun shareLog(ctx: Context) {
    val body = ActivityLog.text().takeLast(200_000).ifBlank { "(activity log is empty)" }
    val intent = Intent(Intent.ACTION_SEND).apply {
        type = "text/plain"
        putExtra(Intent.EXTRA_SUBJECT, "Marcbantu activity log")
        putExtra(Intent.EXTRA_TEXT, body)
    }
    ctx.startActivity(Intent.createChooser(intent, "Share activity log"))
}
