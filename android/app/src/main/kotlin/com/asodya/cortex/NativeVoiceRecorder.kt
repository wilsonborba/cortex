package com.asodya.cortex

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.media.MediaRecorder
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.UUID

/** Foreground-only capture. Level events come from MediaRecorder's real peak samples. */
class NativeVoiceRecorder(private val activity: Activity, engine: FlutterEngine) {
    companion object { const val PERMISSION_REQUEST = 49271 }
    private val method = MethodChannel(engine.dartExecutor.binaryMessenger, "com.asodya.cortex/voice")
    private val events = EventChannel(engine.dartExecutor.binaryMessenger, "com.asodya.cortex/voice_levels")
    private val handler = Handler(Looper.getMainLooper())
    private var sink: EventChannel.EventSink? = null
    private var permission: MethodChannel.Result? = null
    private var permissionAnswer: Map<String, Boolean>? = null
    private var recorder: MediaRecorder? = null
    private var file: File? = null
    private var captureId: String? = null
    private var startedAt = 0L
    private var foreground = false
    private var disposed = false

    private val sample = object : Runnable {
        override fun run() {
            val active = recorder ?: return
            val id = captureId ?: return
            try {
                sink?.success(mapOf("type" to "level", "id" to id,
                    "peak" to active.maxAmplitude.coerceIn(0, 32767),
                    "elapsed_ms" to (SystemClock.elapsedRealtime() - startedAt)))
                handler.postDelayed(this, 50)
            } catch (_: Exception) { cancel("capture_failed") }
        }
    }

    init {
        // Only remove this recorder's abandoned app-private temporary files.
        activity.cacheDir.listFiles()?.filter { it.isFile && it.name.startsWith("cortex-voice-") }
            ?.forEach { it.delete() }
        events.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, eventSink: EventChannel.EventSink) { sink = eventSink }
            override fun onCancel(arguments: Any?) { cancel("listener_closed"); sink = null }
        })
        method.setMethodCallHandler { call, result ->
            when (call.method) {
                "permission" -> requestPermission(result)
                "start" -> start(result)
                "stop" -> {
                    if (call.argument<String>("id") != captureId || captureId == null) {
                        result.error("not_recording", "No matching voice capture", null)
                    } else finish(result)
                }
                "cancel" -> {
                    val id = call.argument<String>("id")
                    if (id != null && id == captureId) cancel("cancelled")
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun setForeground(value: Boolean) {
        foreground = value
        if (!value) cancel("background")
        if (value) {
            permissionAnswer?.let { answer ->
                permissionAnswer = null
                permission?.success(answer); permission = null
            }
        }
    }

    private fun requestPermission(result: MethodChannel.Result) {
        if (disposed || permission != null) { result.error("busy", "Permission request unavailable", null); return }
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            result.success(mapOf("granted" to true, "settings_required" to false)); return
        }
        permission = result
        activity.requestPermissions(arrayOf(Manifest.permission.RECORD_AUDIO), PERMISSION_REQUEST)
    }

    fun permissionResult(code: Int, grants: IntArray): Boolean {
        if (code != PERMISSION_REQUEST) return false
        val granted = grants.isNotEmpty() && grants[0] == PackageManager.PERMISSION_GRANTED
        val answer = mapOf("granted" to granted, "settings_required" to
            (!granted && !activity.shouldShowRequestPermissionRationale(Manifest.permission.RECORD_AUDIO)))
        if (granted && !foreground && !disposed) permissionAnswer = answer
        else { permission?.success(answer); permission = null }
        return true
    }

    @Suppress("DEPRECATION")
    private fun start(result: MethodChannel.Result) {
        if (disposed || !foreground || recorder != null || file != null || sink == null) {
            result.error("busy", "Voice capture is unavailable", null); return
        }
        if (activity.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            result.error("permission_denied", "Microphone permission is required", null); return
        }
        try {
            val target = File.createTempFile("cortex-voice-", ".m4a", activity.cacheDir)
            file = target
            val active = if (Build.VERSION.SDK_INT >= 31) MediaRecorder(activity) else MediaRecorder()
            recorder = active
            active.setAudioSource(MediaRecorder.AudioSource.MIC)
            active.setOutputFormat(MediaRecorder.OutputFormat.MPEG_4)
            active.setAudioEncoder(MediaRecorder.AudioEncoder.AAC)
            active.setAudioChannels(1)
            active.setAudioSamplingRate(16000)
            active.setAudioEncodingBitRate(64000)
            active.setMaxDuration(600000)
            active.setMaxFileSize(24L * 1024 * 1024)
            active.setOutputFile(target.absolutePath)
            active.setOnInfoListener { _, what, _ ->
                if (recorder === active && (what == MediaRecorder.MEDIA_RECORDER_INFO_MAX_DURATION_REACHED ||
                    what == MediaRecorder.MEDIA_RECORDER_INFO_MAX_FILESIZE_REACHED)) {
                    handler.removeCallbacks(sample)
                    val id = captureId
                    stopHardware()
                    sink?.success(mapOf("type" to "limit", "id" to id))
                }
            }
            active.setOnErrorListener { _, _, _ -> if (recorder === active) cancel("capture_failed") }
            active.prepare(); active.start()
            captureId = UUID.randomUUID().toString()
            startedAt = SystemClock.elapsedRealtime()
            result.success(mapOf("id" to captureId))
            handler.postDelayed(sample, 50)
        } catch (_: Exception) {
            cancel("capture_failed")
            result.error("capture_failed", "Could not start voice capture", null)
        }
    }

    private fun stopHardware(): Boolean {
        handler.removeCallbacks(sample)
        val active = recorder ?: return true
        recorder = null
        return try { active.stop(); true } catch (_: Exception) { false }
        finally {
            runCatching { active.reset() }
            runCatching { active.release() }
        }
    }

    private fun finish(result: MethodChannel.Result) {
        val duration = SystemClock.elapsedRealtime() - startedAt
        val ok = stopHardware()
        val target = file; file = null; captureId = null
        if (!ok || target == null || target.length() == 0L || target.length() > 24L * 1024 * 1024) {
            target?.delete(); result.error("capture_failed", "No valid audio was captured", null); return
        }
        // Bounded app-private file IO must not block Flutter's platform thread.
        Thread({
            try {
                val bytes = target.readBytes()
                handler.post {
                    if (disposed) {
                        bytes.fill(0)
                        result.error("cancelled", "Voice capture closed", null)
                    } else result.success(mapOf("bytes" to bytes, "name" to "voice-message.m4a",
                        "content_type" to "audio/mp4", "duration_ms" to duration))
                }
            } catch (_: Exception) {
                handler.post { result.error("capture_failed", "Could not read captured audio", null) }
            } finally { target.delete() }
        }, "cortex-voice-read").start()
    }

    private fun cancel(reason: String) {
        val id = captureId
        stopHardware(); file?.delete(); file = null; captureId = null
        if (id != null) sink?.success(mapOf("type" to "cancelled", "id" to id, "reason" to reason))
    }

    fun dispose() {
        if (disposed) return
        cancel("disposed"); disposed = true
        permission?.error("cancelled", "Voice capture closed", null); permission = null
        permissionAnswer = null
        method.setMethodCallHandler(null); events.setStreamHandler(null); sink = null
    }
}
