package icmr.ai4tb.app

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var recorder: CoughRecorder? = null
    private var fileSaver: FileSaver? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        // No screenshots, screen recording or recent-apps preview: screens show names and phone numbers.
        window.setFlags(WindowManager.LayoutParams.FLAG_SECURE, WindowManager.LayoutParams.FLAG_SECURE)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        recorder = CoughRecorder(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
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
