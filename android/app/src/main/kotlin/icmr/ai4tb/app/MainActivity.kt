package icmr.ai4tb.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var recorder: CoughRecorder? = null
    private var fileSaver: FileSaver? = null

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
