package fr.jmezes.kastideo

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat

/// Lecture en arrière-plan : tant qu'une chaîne ou un film joue, ce service au premier plan garde Kastideo en vie
/// quand l'écran s'éteint ou qu'on change d'application, et affiche une notification (pause / arrêt).
class PlaybackService : Service() {
    companion object {
        private const val CHANNEL = "kastideo-playback"
        private const val NOTIFICATION_ID = 4242
        private const val ACTION_TOGGLE = "fr.jmezes.kastideo.TOGGLE"
        private const val ACTION_STOP = "fr.jmezes.kastideo.STOP"
        private var instance: PlaybackService? = null
        private var title = ""
        private var playing = true

        fun start(context: Context, newTitle: String, isPlaying: Boolean) {
            title = newTitle
            playing = isPlaying
            val running = instance
            if (running != null) {
                running.refresh()
                return
            }
            val intent = Intent(context, PlaybackService::class.java)
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) context.startForegroundService(intent) else context.startService(intent)
            } catch (_: Exception) {
                // Android refuse de démarrer un service au premier plan depuis l'arrière-plan : la lecture continue sans notification.
            }
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, PlaybackService::class.java))
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_TOGGLE -> MainActivity.deliver("toggle")
            ACTION_STOP -> MainActivity.deliver("stop")
            else -> {
                val notification = build()
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK)
                } else {
                    startForeground(NOTIFICATION_ID, notification)
                }
            }
        }
        return START_NOT_STICKY
    }

    fun refresh() {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(NOTIFICATION_ID, build())
    }

    private fun action(name: String, label: String, icon: Int, code: Int): NotificationCompat.Action {
        val intent = Intent(this, PlaybackService::class.java).setAction(name)
        val pending = PendingIntent.getService(this, code, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        return NotificationCompat.Action.Builder(icon, label, pending).build()
    }

    private fun build(): Notification {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(NotificationChannel(CHANNEL, "Lecture", NotificationManager.IMPORTANCE_LOW))
        }
        val toggleLabel = if (playing) "Pause" else "Lecture"
        val toggleIcon = if (playing) android.R.drawable.ic_media_pause else android.R.drawable.ic_media_play
        return NotificationCompat.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_stat)
            .setContentTitle(title.ifEmpty { "Kastideo" })
            .setContentText(if (playing) "Lecture en cours" else "En pause")
            .setContentIntent(PendingIntentHelper.open(this))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .addAction(action(ACTION_TOGGLE, toggleLabel, toggleIcon, 1))
            .addAction(action(ACTION_STOP, "Arrêter", android.R.drawable.ic_menu_close_clear_cancel, 2))
            .build()
    }

    override fun onDestroy() {
        instance = null
        super.onDestroy()
    }
}
