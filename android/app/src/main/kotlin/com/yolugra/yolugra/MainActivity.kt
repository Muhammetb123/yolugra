package com.yolugra.yolugra

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    // Pushes from the backend name these channels (push.AndroidChannel, push.NewsChannel).
    // Bookings and trips use high importance (heads-up banners); news from the team uses
    // default importance in a channel of its own, so users can mute it in Android settings
    // without muting bookings. Creating a channel again only refreshes its name for the
    // current language; the user's own channel settings are kept.
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        manager.createNotificationChannel(
            NotificationChannel(
                getString(R.string.notification_channel_id),
                getString(R.string.notification_channel_name),
                NotificationManager.IMPORTANCE_HIGH,
            ),
        )
        manager.createNotificationChannel(
            NotificationChannel(
                getString(R.string.news_channel_id),
                getString(R.string.news_channel_name),
                NotificationManager.IMPORTANCE_DEFAULT,
            ),
        )
    }
}
