package com.pablobricenodev.noctune

import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.IBinder
import android.os.Process

/**
 * Android avisa a este servicio cuando el usuario desliza la app fuera de
 * "apps recientes". Si "Seguir sonando al cerrar la app" está apagado (valor
 * por defecto), se detiene el servicio de audio, se quita la notificación y se
 * termina el proceso, de modo que Noctune deja de aparecer en "Apps activas".
 */
class TaskRemovedService : Service() {
    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int =
        START_NOT_STICKY

    override fun onTaskRemoved(rootIntent: Intent?) {
        // shared_preferences de Flutter guarda en este archivo, con el prefijo "flutter."
        val prefs = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        val keepPlaying = prefs.getBoolean("flutter.keep_playing_on_close", false)
        if (!keepPlaying) {
            stopService(Intent(this, com.ryanheise.audioservice.AudioService::class.java))
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancelAll()
            stopSelf()
            Process.killProcess(Process.myPid())
        }
        super.onTaskRemoved(rootIntent)
    }
}
