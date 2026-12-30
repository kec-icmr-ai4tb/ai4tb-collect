package icmr.ai4tb.app

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.media.AudioDeviceInfo
import android.media.AudioFormat
import android.media.AudioManager
import android.media.AudioRecord
import android.media.MediaRecorder
import android.media.audiofx.AcousticEchoCanceler
import android.media.audiofx.AudioEffect
import android.media.audiofx.AutomaticGainControl
import android.media.audiofx.NoiseSuppressor
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.Process
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.RandomAccessFile
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.abs
import kotlin.math.max
import kotlin.math.min

/**
 * Records raw microphone audio with AudioRecord and writes it as PCM WAV.
 * The WAV header is filled from what AudioRecord reports it is actually
 * delivering, so reading the header back later is a genuine check.
 */
class CoughRecorder(
    private val context: Context,
    messenger: BinaryMessenger,
    private val keepScreenOn: (Boolean) -> Unit,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    private companion object {
        const val SAMPLE_RATE = 44100
        const val CHUNK_FRAMES = SAMPLE_RATE / 50
        const val LEVEL_INTERVAL_FRAMES = SAMPLE_RATE / 20
        const val WAV_HEADER_BYTES = 44
        const val BUFFER_SECONDS = 2
        const val EXTERNAL_MIC = "external_mic"

        /** Microphones that are not the phone's own (AudioDeviceInfo types). */
        val EXTERNAL_MICS = setOf(
            AudioDeviceInfo.TYPE_WIRED_HEADSET,
            AudioDeviceInfo.TYPE_LINE_ANALOG,
            AudioDeviceInfo.TYPE_LINE_DIGITAL,
            AudioDeviceInfo.TYPE_BLUETOOTH_SCO,
            AudioDeviceInfo.TYPE_USB_DEVICE,
            AudioDeviceInfo.TYPE_USB_ACCESSORY,
            22, // TYPE_USB_HEADSET (Android 8)
            26, // TYPE_BLE_HEADSET (Android 12)
        )
    }

    private val methodChannel = MethodChannel(messenger, "ai4tb/recorder")
    private val eventChannel = EventChannel(messenger, "ai4tb/recorder/events")
    private val mainHandler = Handler(Looper.getMainLooper())
    private var events: EventChannel.EventSink? = null

    @Volatile private var stopRequested = false
    @Volatile private var recording = false

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    fun dispose() {
        stopRequested = true
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
    }

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) {
        events = sink
    }

    override fun onCancel(arguments: Any?) {
        events = null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "capabilities" -> result.success(capabilities())
            "start" -> start(call, result)
            "stop" -> {
                stopRequested = true
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun unprocessedSupported(): Boolean {
        val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        return audioManager.getProperty(AudioManager.PROPERTY_SUPPORT_AUDIO_SOURCE_UNPROCESSED) == "true"
    }

    private fun capabilities(): Map<String, Any> = mapOf(
        "unprocessedSupported" to unprocessedSupported(),
        "manufacturer" to Build.MANUFACTURER,
        "model" to Build.MODEL,
        "androidVersion" to Build.VERSION.RELEASE,
        "sdkInt" to Build.VERSION.SDK_INT,
    )

    private fun start(call: MethodCall, result: MethodChannel.Result) {
        if (recording) {
            result.error("busy", "A recording is already running", null)
            return
        }
        if (context.checkSelfPermission(Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) {
            result.error("no_permission", "Microphone permission not granted", null)
            return
        }
        val path = call.argument<String>("path")
        val maxSeconds = call.argument<Double>("maxSeconds")
        if (path == null || maxSeconds == null || maxSeconds <= 0) {
            result.error("bad_args", "path and maxSeconds are required", null)
            return
        }
        val file = File(path)
        if (file.exists()) {
            result.error("file_exists", "Refusing to overwrite $path", null)
            return
        }

        val minBuffer = AudioRecord.getMinBufferSize(
            SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT,
        )
        if (minBuffer <= 0) {
            result.error("unsupported_format", "Phone cannot record 44100 Hz 16-bit mono", null)
            return
        }
        val bufferBytes = max(minBuffer * 4, SAMPLE_RATE * 2 * BUFFER_SECONDS)

        val supported = unprocessedSupported()
        var source = "VOICE_RECOGNITION"
        val record = (if (supported) createRecord(MediaRecorder.AudioSource.UNPROCESSED, bufferBytes) else null)
            ?.also { source = "UNPROCESSED" }
            ?: createRecord(MediaRecorder.AudioSource.VOICE_RECOGNITION, bufferBytes)
        if (record == null) {
            result.error("mic_unavailable", "Could not open the microphone", null)
            return
        }

        val heldEffects = mutableListOf<AudioEffect>()
        val effects = mapOf(
            "autoGain" to disableEffect(AutomaticGainControl.isAvailable(), heldEffects) {
                AutomaticGainControl.create(record.audioSessionId)
            },
            "noiseSuppressor" to disableEffect(NoiseSuppressor.isAvailable(), heldEffects) {
                NoiseSuppressor.create(record.audioSessionId)
            },
            "echoCanceler" to disableEffect(AcousticEchoCanceler.isAvailable(), heldEffects) {
                AcousticEchoCanceler.create(record.audioSessionId)
            },
        )

        try {
            record.startRecording()
        } catch (e: IllegalStateException) {
            release(record, heldEffects)
            result.error("mic_busy", "Microphone could not start: ${e.message}", null)
            return
        }
        if (record.recordingState != AudioRecord.RECORDSTATE_RECORDING) {
            release(record, heldEffects)
            result.error("mic_busy", "Microphone is in use by another app", null)
            return
        }
        if (usesExternalMic(record)) {
            release(record, heldEffects)
            result.error(EXTERNAL_MIC, "A headset or other external microphone is connected", null)
            return
        }
        file.parentFile?.mkdirs()
        if (!file.createNewFile()) {
            release(record, heldEffects)
            result.error("file_exists", "Refusing to overwrite $path", null)
            return
        }

        val maxFrames = (maxSeconds * record.sampleRate).toLong()
        stopRequested = false
        recording = true
        keepScreenOn(true)
        Thread({ captureLoop(record, heldEffects, file, maxFrames) }, "CoughRecorder").start()

        result.success(
            mapOf(
                "audioSource" to source,
                "unprocessedSupported" to supported,
                "effects" to effects,
                "reportedSampleRate" to record.sampleRate,
                "reportedChannels" to record.channelCount,
                "reportedBits" to bitsFor(record.audioFormat),
            ),
        )
    }

    @SuppressLint("MissingPermission")
    private fun createRecord(audioSource: Int, bufferBytes: Int): AudioRecord? = try {
        val record = AudioRecord(
            audioSource, SAMPLE_RATE, AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT, bufferBytes,
        )
        if (record.state == AudioRecord.STATE_INITIALIZED) {
            record
        } else {
            record.release()
            null
        }
    } catch (e: Exception) {
        null
    }

    /** Known only once recording runs; null (not known yet) counts as the phone's own. */
    private fun usesExternalMic(record: AudioRecord): Boolean = record.routedDevice?.type in EXTERNAL_MICS

    private fun disableEffect(
        available: Boolean,
        held: MutableList<AudioEffect>,
        create: () -> AudioEffect?,
    ): String {
        if (!available) return "not_present"
        val effect = try {
            create()
        } catch (e: Exception) {
            null
        } ?: return "not_present"
        held.add(effect)
        return try {
            effect.enabled = false
            if (effect.enabled) "still_on" else "off"
        } catch (e: Exception) {
            "unknown"
        }
    }

    private fun captureLoop(
        record: AudioRecord,
        heldEffects: List<AudioEffect>,
        file: File,
        maxFrames: Long,
    ) {
        Process.setThreadPriority(Process.THREAD_PRIORITY_URGENT_AUDIO)
        val sampleRate = record.sampleRate
        val channels = record.channelCount
        val bits = bitsFor(record.audioFormat)
        val formatCode = if (record.audioFormat == AudioFormat.ENCODING_PCM_FLOAT) 3 else 1
        val samples = ShortArray(CHUNK_FRAMES * channels)
        val bytes = ByteBuffer.allocate(samples.size * 2).order(ByteOrder.LITTLE_ENDIAN)

        var frames = 0L
        var levelFrames = 0
        var levelPeak = 0
        var reason = "max_duration"
        var error: String? = null

        try {
            val stream = FileOutputStream(file)
            BufferedOutputStream(stream).use { out ->
                out.write(wavHeader(sampleRate, channels, bits, formatCode, 0))
                while (frames < maxFrames) {
                    if (stopRequested) {
                        reason = "stopped"
                        break
                    }
                    val wanted = min(CHUNK_FRAMES.toLong(), maxFrames - frames).toInt() * channels
                    val read = record.read(samples, 0, wanted)
                    if (read < 0) {
                        reason = "error"
                        error = "AudioRecord.read returned $read"
                        break
                    }
                    if (read == 0) continue
                    bytes.clear()
                    for (i in 0 until read) {
                        val s = samples[i].toInt()
                        bytes.putShort(s.toShort())
                        val a = abs(s)
                        if (a > levelPeak) levelPeak = a
                    }
                    out.write(bytes.array(), 0, read * 2)
                    frames += read / channels
                    levelFrames += read / channels
                    if (levelFrames >= LEVEL_INTERVAL_FRAMES) {
                        if (usesExternalMic(record)) {
                            reason = "error"
                            error = EXTERNAL_MIC
                            break
                        }
                        val peak = min(levelPeak, 32767) / 32767.0
                        val elapsed = frames.toDouble() / sampleRate
                        send(mapOf("type" to "level", "peak" to peak, "seconds" to elapsed))
                        levelFrames = 0
                        levelPeak = 0
                    }
                }
                out.flush()
                stream.fd.sync()
            }
            patchSizes(file, frames * channels * (bits / 8))
        } catch (e: Exception) {
            reason = "error"
            error = e.toString()
        } finally {
            release(record, heldEffects)
            recording = false
            mainHandler.post { if (!recording) keepScreenOn(false) }
        }

        send(
            mapOf(
                "type" to "finished",
                "path" to file.absolutePath,
                "frames" to frames,
                "reason" to reason,
                "error" to error,
            ),
        )
    }

    private fun release(record: AudioRecord, heldEffects: List<AudioEffect>) {
        try {
            if (record.recordingState == AudioRecord.RECORDSTATE_RECORDING) record.stop()
        } catch (_: Exception) {
        }
        record.release()
        heldEffects.forEach { it.release() }
    }

    private fun send(event: Map<String, Any?>) {
        mainHandler.post { events?.success(event) }
    }

    private fun bitsFor(encoding: Int): Int = when (encoding) {
        AudioFormat.ENCODING_PCM_8BIT -> 8
        AudioFormat.ENCODING_PCM_16BIT -> 16
        AudioFormat.ENCODING_PCM_FLOAT -> 32
        else -> 0
    }

    private fun wavHeader(sampleRate: Int, channels: Int, bits: Int, formatCode: Int, dataBytes: Long): ByteArray {
        val blockAlign = channels * bits / 8
        return ByteBuffer.allocate(WAV_HEADER_BYTES).order(ByteOrder.LITTLE_ENDIAN).apply {
            put("RIFF".toByteArray(Charsets.US_ASCII))
            putInt((36 + dataBytes).toInt())
            put("WAVE".toByteArray(Charsets.US_ASCII))
            put("fmt ".toByteArray(Charsets.US_ASCII))
            putInt(16)
            putShort(formatCode.toShort())
            putShort(channels.toShort())
            putInt(sampleRate)
            putInt(sampleRate * blockAlign)
            putShort(blockAlign.toShort())
            putShort(bits.toShort())
            put("data".toByteArray(Charsets.US_ASCII))
            putInt(dataBytes.toInt())
        }.array()
    }

    private fun patchSizes(file: File, dataBytes: Long) {
        RandomAccessFile(file, "rw").use { raf ->
            val buf = ByteBuffer.allocate(4).order(ByteOrder.LITTLE_ENDIAN)
            raf.seek(4)
            raf.write(buf.putInt(0, (36 + dataBytes).toInt()).array())
            raf.seek(40)
            raf.write(buf.putInt(0, dataBytes.toInt()).array())
            raf.fd.sync()
        }
    }
}
