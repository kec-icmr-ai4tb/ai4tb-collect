package icmr.ai4tb.app

import android.content.pm.ApplicationInfo
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var recorder: CoughRecorder? = null
    private var fileSaver: FileSaver? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // Release builds: no screenshots, screen recording or recent-apps preview, as screens show hospital IDs.
        // Test builds (debug and profile) allow them.
        val debuggable = applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0
        if (!debuggable) {
            window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
        }
        super.onCreate(savedInstanceState)
        useFastestRefreshRate()
    }

    /** Some phones keep apps at 60 frames a second unless they ask for more. */
    private fun useFastestRefreshRate() {
        @Suppress("DEPRECATION")
        val screen = windowManager.defaultDisplay
        val current = screen.mode
        val fastest = screen.supportedModes
            .filter { it.physicalWidth == current.physicalWidth && it.physicalHeight == current.physicalHeight }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes = window.attributes.apply { preferredDisplayModeId = fastest.modeId }
    }

    /** The screen must not turn off by itself during a recording: Android would then silence the microphone. */
    private fun keepScreenOn(on: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (on) window.addFlags(flag) else window.clearFlags(flag)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        recorder = CoughRecorder(applicationContext, flutterEngine.dartExecutor.binaryMessenger, ::keepScreenOn)
        fileSaver = FileSaver(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        recorder?.dispose()
        recorder = null
        fileSaver?.dispose()
        fileSaver = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
