package com.marcbantu.africa.ui

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.marcbantu.africa.data.Session

// Brand palette (matches frontend/assets/css/main.css)
val GreenDeep = Color(0xFF1A3C2E)
val GreenMid = Color(0xFF2F5D3A)
val GreenSoft = Color(0xFFE8F0E1)
val Gold = Color(0xFFD4A017)
val GoldBright = Color(0xFFE6B422)
val GoldSoft = Color(0xFFF5E7B2)
val OffWhite = Color(0xFFF9FAF7)
val TextDark = Color(0xFF1E2A1E)
val TextMuted = Color(0xFF4A5A4A)
val BorderSoft = Color(0xFFE2E8DD)
val Danger = Color(0xFFC0392B)
val Success = Color(0xFF2E7D32)
val Info = Color(0xFF1565C0)

private val Light = lightColorScheme(
    primary = GreenDeep,
    onPrimary = Color.White,
    primaryContainer = GreenSoft,
    onPrimaryContainer = GreenDeep,
    secondary = Gold,
    onSecondary = GreenDeep,
    secondaryContainer = GoldSoft,
    onSecondaryContainer = Color(0xFF4A3800),
    tertiary = GreenMid,
    background = OffWhite,
    onBackground = TextDark,
    surface = Color.White,
    onSurface = TextDark,
    surfaceVariant = GreenSoft,
    onSurfaceVariant = TextMuted,
    surfaceContainer = Color(0xFFF2F5EF),
    surfaceContainerLow = Color(0xFFF6F8F3),
    surfaceContainerHigh = Color(0xFFEDF1E9),
    outline = Color(0xFFB9C4B5),
    outlineVariant = BorderSoft,
    error = Danger,
)

private val Dark = darkColorScheme(
    primary = Color(0xFF8FD3A6),
    onPrimary = Color(0xFF00391F),
    primaryContainer = GreenMid,
    onPrimaryContainer = Color(0xFFD6F5DF),
    secondary = GoldBright,
    onSecondary = Color(0xFF3A2C00),
    secondaryContainer = Color(0xFF5A4500),
    onSecondaryContainer = GoldSoft,
    tertiary = Color(0xFFA5CFA9),
    background = Color(0xFF0E1A14),
    onBackground = Color(0xFFE2E8E0),
    surface = Color(0xFF13231B),
    onSurface = Color(0xFFE2E8E0),
    surfaceVariant = Color(0xFF223529),
    onSurfaceVariant = Color(0xFFB8C7BA),
    surfaceContainer = Color(0xFF182A20),
    surfaceContainerLow = Color(0xFF152519),
    surfaceContainerHigh = Color(0xFF1E3226),
    outline = Color(0xFF5E7363),
    outlineVariant = Color(0xFF2C4134),
    error = Color(0xFFFF8A80),
)

private val AppTypography = Typography().let { t ->
    t.copy(
        headlineLarge = t.headlineLarge.copy(fontWeight = FontWeight.Bold),
        headlineMedium = t.headlineMedium.copy(fontWeight = FontWeight.Bold),
        headlineSmall = t.headlineSmall.copy(fontWeight = FontWeight.Bold),
        titleLarge = t.titleLarge.copy(fontWeight = FontWeight.SemiBold),
        titleMedium = t.titleMedium.copy(fontWeight = FontWeight.SemiBold),
        labelLarge = TextStyle(fontWeight = FontWeight.SemiBold, fontSize = 14.sp),
    )
}

@Composable
fun isDark(): Boolean = when (Session.themeMode) {
    "dark" -> true
    "light" -> false
    else -> isSystemInDarkTheme()
}

@Composable
fun MarcbantuTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = if (isDark()) Dark else Light,
        typography = AppTypography,
        content = content,
    )
}
