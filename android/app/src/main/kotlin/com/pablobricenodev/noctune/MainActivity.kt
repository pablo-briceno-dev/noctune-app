package com.pablobricenodev.noctune

import android.content.Intent
import android.os.Bundle
import android.media.audiofx.Visualizer
import android.os.Handler
import android.util.Log
import android.os.Looper
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : AudioServiceActivity() {
    private var visualizer: Visualizer? = null
    private var sink: EventChannel.EventSink? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "dev.pablobriceno.noctune/visualizer")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> result.success(startVisualizer(call.argument<Int>("sessionId") ?: 0))
                    "stop" -> { stopVisualizer(); result.success(null) }
                    else -> result.notImplemented()
                }
            }

        EventChannel(messenger, "dev.pablobriceno.noctune/visualizer_levels")
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { sink = events }
                override fun onCancel(arguments: Any?) { sink = null }
            })
    }

    private fun startVisualizer(sessionId: Int): Boolean {
        stopVisualizer()
        if (sessionId == 0) return false
        return try {
            val v = Visualizer(sessionId)
            val sizes = Visualizer.getCaptureSizeRange()
            v.setCaptureSize(1024.coerceIn(sizes[0], sizes[1]))
            val status = v.setDataCaptureListener(object : Visualizer.OnDataCaptureListener {
                override fun onWaveFormDataCapture(vis: Visualizer?, waveform: ByteArray?, rate: Int) {}
                override fun onFftDataCapture(vis: Visualizer?, fft: ByteArray?, rate: Int) {
                    if (fft == null) return
                    val bands = computeBands(fft, rate)
                    mainHandler.post { sink?.success(bands) }
                }
            }, Visualizer.getMaxCaptureRate(), false, true)
            val enabled = v.setEnabled(true)
            Log.d("Noctune", "Visualizer listo: session=$sessionId listener=$status enabled=$enabled")
            visualizer = v
            status == Visualizer.SUCCESS && enabled == Visualizer.SUCCESS
        } catch (e: Exception) {
            Log.w("Noctune", "Visualizer no pudo iniciar (session=$sessionId)", e)
            false
        }
    }

    private fun stopVisualizer() {
        try {
            visualizer?.setEnabled(false)
            visualizer?.release()
        } catch (e: Exception) {}
        visualizer = null
    }

    // 32 bandas logarítmicas entre 40 Hz y 12 kHz, normalizadas a 0..1.
    private fun computeBands(fft: ByteArray, samplingRateMilliHz: Int): DoubleArray {
        val bands = 32
        val out = DoubleArray(bands)
        val n = fft.size
        val binHz = (samplingRateMilliHz / 1000.0) / n
        val maxBin = n / 2 - 1
        for (b in 0 until bands) {
            val lo = 40.0 * Math.pow(300.0, b.toDouble() / bands)
            val hi = 40.0 * Math.pow(300.0, (b + 1).toDouble() / bands)
            val k0 = Math.min(maxBin, Math.max(1, Math.floor(lo / binHz).toInt()))
            val k1 = Math.min(maxBin, Math.max(k0, Math.ceil(hi / binHz).toInt()))
            var peak = 0.0
            for (k in k0..k1) {
                val re = fft[2 * k].toDouble()
                val im = fft[2 * k + 1].toDouble()
                peak = Math.max(peak, Math.hypot(re, im))
            }
            out[b] = Math.log1p(peak) / Math.log1p(181.0)
        }
        return out
    }

    override fun onDestroy() {
        stopVisualizer()
        super.onDestroy()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        startService(Intent(this, TaskRemovedService::class.java))
    }
}
