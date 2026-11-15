package com.marcbantu.africa

import android.app.Application
import coil.ImageLoader
import coil.ImageLoaderFactory
import coil.disk.DiskCache
import coil.memory.MemoryCache
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.Session

class MarcbantuApp : Application(), ImageLoaderFactory {
    override fun onCreate() {
        super.onCreate()
        ActivityLog.init(this)
        ActivityLog.installCrashHandler()
        // MapLibre requires this before any MapView is constructed, otherwise
        // creating the view throws MapLibreConfigurationException.
        runCatching {
            org.maplibre.android.MapLibre.getInstance(
                this,
                null,
                org.maplibre.android.WellKnownTileServer.MapLibre,
            )
        }
        com.marcbantu.africa.ui.CallNotifications.createChannels(this)
        Session.init(this)
        Api.init(this)
        ActivityLog.d("app", "started ${BuildConfig.VERSION_NAME} (${BuildConfig.APPLICATION_ID}) sdk=${android.os.Build.VERSION.SDK_INT}")
    }

    /** Images: disk-cached for offline use; attaches the auth token for files served by our API. */
    override fun newImageLoader(): ImageLoader {
        val apiHost = android.net.Uri.parse(Api.BASE).host
        val client = Api.client.newBuilder().addInterceptor { chain ->
            val req = chain.request()
            val token = Session.token
            if (token != null && req.url.host == apiHost) chain.proceed(req.newBuilder().header("Authorization", "Bearer $token").build())
            else chain.proceed(req)
        }.build()
        return ImageLoader.Builder(this)
            .okHttpClient(client)
            .memoryCache { MemoryCache.Builder(this).maxSizePercent(0.2).build() }
            .diskCache { DiskCache.Builder().directory(cacheDir.resolve("images")).maxSizeBytes(150L * 1024 * 1024).build() }
            .crossfade(true)
            .build()
    }
}
