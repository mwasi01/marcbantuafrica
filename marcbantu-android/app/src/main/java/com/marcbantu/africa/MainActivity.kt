package com.marcbantu.africa

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import com.marcbantu.africa.ui.AppRoot
import com.marcbantu.africa.ui.MarcbantuTheme

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge(statusBarStyle = SystemBarStyle.dark(0xFF1A3C2E.toInt()))
        setContent {
            MarcbantuTheme { AppRoot() }
        }
    }
}
