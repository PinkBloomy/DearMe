package com.example.dear_me

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Broadcast receiver to handle alarm events and register the app
 * as an alarm scheduler in Android 12+ Alarms & reminders settings.
 */
class NotificationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        Log.d("NotificationReceiver", "Received broadcast: ${intent?.action}")
        
        when (intent?.action) {
            Intent.ACTION_BOOT_COMPLETED -> {
                Log.d("NotificationReceiver", "Boot completed - reminders will be rescheduled by the app")
            }
            "android.intent.action.SCHEDULE_EXACT_ALARM" -> {
                Log.d("NotificationReceiver", "Exact alarm event received")
            }
            "com.example.dear_me.ALARM_NOTIFICATION" -> {
                Log.d("NotificationReceiver", "DearMe custom alarm notification received")
            }
        }
    }
}
