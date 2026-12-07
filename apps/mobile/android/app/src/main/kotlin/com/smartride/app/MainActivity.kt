package com.smartride.app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // High-importance channel for SmartRide pushes (Task-3.8, FR14-02): ride notices and safety alerts pop up
        // on screen. The server sends every push on this channel ("smartride_alerts").
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                "smartride_alerts", "Rides and safety", NotificationManager.IMPORTANCE_HIGH
            ).apply { description = "Tonight's ride, your assignment and safety alerts" }
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }
}
