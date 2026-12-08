package com.mediaconvert.app

import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationManagerCompat
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat

/**
 * Keeps the process alive while downloads/conversions run (the work itself
 * happens in Dart). Declared with the `dataSync` and `mediaProcessing`
 * foreground service types required since Android 14 / 15.
 */
class ForegroundWorkService : Service() {

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val title = intent?.getStringExtra(EXTRA_TITLE) ?: "MediaConvert"
        val text = intent?.getStringExtra(EXTRA_TEXT) ?: ""
        val progress = intent?.takeIf { it.hasExtra(EXTRA_PROGRESS) }?.getIntExtra(EXTRA_PROGRESS, 0)
        when (intent?.action) {
            ACTION_STOP -> {
                ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
                stopSelf()
                return START_NOT_STICKY
            }
            ACTION_UPDATE -> {
                if (NotificationHelper.canPost(this)) {
                    try {
                        NotificationManagerCompat.from(this)
                            .notify(NOTIFICATION_ID, NotificationHelper.progress(this, title, text, progress))
                    } catch (_: SecurityException) {
                    }
                }
            }
            else -> {
                NotificationHelper.createChannels(this)
                val type = when {
                    Build.VERSION.SDK_INT >= 35 ->
                        ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC or ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROCESSING
                    Build.VERSION.SDK_INT >= 29 -> ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC
                    else -> 0
                }
                try {
                    ServiceCompat.startForeground(
                        this, NOTIFICATION_ID, NotificationHelper.progress(this, title, text, progress), type,
                    )
                } catch (e: Exception) {
                    // e.g. ForegroundServiceStartNotAllowedException when started from background.
                    stopSelf()
                }
            }
        }
        return START_NOT_STICKY
    }

    /** Android 15+: time limit for dataSync/mediaProcessing reached. */
    override fun onTimeout(startId: Int, fgsType: Int) {
        ServiceCompat.stopForeground(this, ServiceCompat.STOP_FOREGROUND_REMOVE)
        stopSelf()
    }

    companion object {
        const val NOTIFICATION_ID = 4201
        const val ACTION_START = "com.mediaconvert.app.START"
        const val ACTION_UPDATE = "com.mediaconvert.app.UPDATE"
        const val ACTION_STOP = "com.mediaconvert.app.STOP"
        const val EXTRA_TITLE = "title"
        const val EXTRA_TEXT = "text"
        const val EXTRA_PROGRESS = "progress"

        private fun intent(context: Context, action: String, title: String?, text: String?, progress: Int?) =
            Intent(context, ForegroundWorkService::class.java).apply {
                this.action = action
                putExtra(EXTRA_TITLE, title)
                putExtra(EXTRA_TEXT, text)
                if (progress != null) putExtra(EXTRA_PROGRESS, progress)
            }

        fun start(context: Context, title: String?, text: String?, progress: Int?) {
            try {
                ContextCompat.startForegroundService(context, intent(context, ACTION_START, title, text, progress))
            } catch (_: Exception) {
                // App not allowed to start FGS right now – work continues while visible.
            }
        }

        fun update(context: Context, title: String?, text: String?, progress: Int?) {
            try {
                context.startService(intent(context, ACTION_UPDATE, title, text, progress))
            } catch (_: Exception) {
            }
        }

        fun stop(context: Context) {
            try {
                context.startService(Intent(context, ForegroundWorkService::class.java).apply { action = ACTION_STOP })
            } catch (_: Exception) {
            }
        }
    }
}
