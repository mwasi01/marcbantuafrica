package com.marcbantu.africa.ui.screens

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Email
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Phone
import androidx.compose.material.icons.filled.Place
import androidx.compose.material.icons.filled.Visibility
import androidx.compose.material.icons.filled.VisibilityOff
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.R
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.Session
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.ui.Field
import com.marcbantu.africa.ui.Gold
import com.marcbantu.africa.ui.GreenDeep
import com.marcbantu.africa.ui.GreenMid
import com.marcbantu.africa.ui.PrimaryButton
import com.marcbantu.africa.ui.toast
import kotlinx.coroutines.launch

private enum class AuthMode { Login, Register, Forgot, Reset }

@Composable
fun AuthScreen(onAuthed: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var mode by remember { mutableStateOf(AuthMode.Login) }
    var phone by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var name by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var county by remember { mutableStateOf("") }
    var otp by remember { mutableStateOf("") }
    var showPw by remember { mutableStateOf(false) }
    var busy by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf<String?>(null) }

    fun submit() {
        error = null
        if (phone.isBlank()) { error = "Enter your phone number"; return }
        scope.launch {
            busy = true
            when (mode) {
                AuthMode.Login, AuthMode.Register -> {
                    if (password.length < 6) { error = "Password must be at least 6 characters"; busy = false; return@launch }
                    if (mode == AuthMode.Register && name.trim().length < 2) { error = "Enter your full name"; busy = false; return@launch }
                    val r = if (mode == AuthMode.Login) Api.post("/api/auth/login", jsonOf("phone" to phone.trim(), "password" to password))
                    else Api.post("/api/auth/register", jsonOf("phone" to phone.trim(), "password" to password,
                        "full_name" to name.trim(), "email" to email.trim(), "county" to county.trim(), "language" to "en"))
                    val token = r.obj?.optString("token").orEmpty()
                    if (r.ok && token.isNotBlank()) {
                        Session.signIn(token, r.obj?.optJSONObject("farmer"))
                        Api.clearCache()
                        onAuthed()
                    } else error = r.error ?: "Could not sign in"
                }
                AuthMode.Forgot -> {
                    val r = Api.post("/api/auth/forgot-password", jsonOf("phone" to phone.trim()))
                    if (r.ok) { toast(ctx, r.message ?: "Code sent by SMS"); mode = AuthMode.Reset } else error = r.error
                }
                AuthMode.Reset -> {
                    val r = Api.post("/api/auth/reset-password", jsonOf("phone" to phone.trim(), "otp" to otp.trim(), "new_password" to password))
                    if (r.ok) { toast(ctx, "Password reset. Please log in."); mode = AuthMode.Login; password = "" } else error = r.error
                }
            }
            busy = false
        }
    }

    Box(
        Modifier.fillMaxSize().background(Brush.verticalGradient(listOf(GreenDeep, GreenMid, GreenDeep)))
    ) {
        Column(
            Modifier.fillMaxSize().statusBarsPadding().imePadding().verticalScroll(rememberScrollState()).padding(24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Spacer(Modifier.height(32.dp))
            Image(painterResource(R.drawable.brand_logo), null, Modifier.size(92.dp).clip(RoundedCornerShape(24.dp)))
            Spacer(Modifier.height(16.dp))
            Text("Marcbantu Africa", style = MaterialTheme.typography.headlineMedium, color = Color.White)
            Text("Smart farming. Better harvests. Stronger incomes.", color = Gold, textAlign = TextAlign.Center,
                style = MaterialTheme.typography.bodyMedium)
            Spacer(Modifier.height(28.dp))

            Surface(shape = RoundedCornerShape(24.dp), color = MaterialTheme.colorScheme.surface, tonalElevation = 2.dp) {
                Column(Modifier.fillMaxWidth().padding(22.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Text(
                        when (mode) {
                            AuthMode.Login -> "Welcome back"
                            AuthMode.Register -> "Create your account"
                            AuthMode.Forgot -> "Reset password"
                            AuthMode.Reset -> "Enter the SMS code"
                        },
                        style = MaterialTheme.typography.titleLarge,
                    )
                    if (mode == AuthMode.Register) Field(name, { name = it }, "Full name", leading = Icons.Default.Person)
                    Field(phone, { phone = it }, "Phone number", keyboard = KeyboardType.Phone, leading = Icons.Default.Phone,
                        placeholder = "0712 345 678")
                    if (mode == AuthMode.Reset) Field(otp, { otp = it }, "SMS code", keyboard = KeyboardType.Number)
                    if (mode != AuthMode.Forgot) Field(
                        password, { password = it }, if (mode == AuthMode.Reset) "New password" else "Password",
                        keyboard = KeyboardType.Password, leading = Icons.Default.Lock,
                        visualTransformation = if (showPw) VisualTransformation.None else PasswordVisualTransformation(),
                        trailing = {
                            IconButton(onClick = { showPw = !showPw }) {
                                Icon(if (showPw) Icons.Default.VisibilityOff else Icons.Default.Visibility, "Toggle password")
                            }
                        },
                    )
                    if (mode == AuthMode.Register) {
                        Field(email, { email = it }, "Email (optional)", keyboard = KeyboardType.Email, leading = Icons.Default.Email)
                        Field(county, { county = it }, "County (optional)", leading = Icons.Default.Place)
                    }
                    error?.let { Text(it, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall) }
                    PrimaryButton(
                        when (mode) {
                            AuthMode.Login -> "Log in"
                            AuthMode.Register -> "Create account"
                            AuthMode.Forgot -> "Send code"
                            AuthMode.Reset -> "Reset password"
                        }, loading = busy, onClick = ::submit,
                    )
                    if (mode == AuthMode.Login) TextButton(onClick = { mode = AuthMode.Forgot; error = null }, Modifier.align(Alignment.End)) {
                        Text("Forgot password?")
                    }
                }
            }
            Spacer(Modifier.height(16.dp))
            TextButton(onClick = {
                error = null
                mode = if (mode == AuthMode.Login) AuthMode.Register else AuthMode.Login
            }) {
                Text(
                    if (mode == AuthMode.Login) "New to Marcbantu? Create an account" else "Already have an account? Log in",
                    color = Color.White,
                )
            }
        }
    }
}
