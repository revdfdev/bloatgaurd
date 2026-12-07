package io.github.revdfdev.bloatguard

import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Bundle
import io.github.revdfdev.bloatguard.shell.ShizukuAccess
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors
import java.util.concurrent.TimeUnit

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "io.github.revdfdev.bloatguard/shizuku"
        private const val SHELL_TIMEOUT_SECONDS = 30L
        private const val CONNECT_WAIT_MS = 2500L
    }

    private val executor = Executors.newSingleThreadExecutor()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        ShizukuAccess.init(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ShizukuAccess.init(this)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler(::handleMethodCall)
    }

    override fun onDestroy() {
        executor.shutdownNow()
        super.onDestroy()
    }

    private fun handleMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkShizuku" -> {
                executor.execute {
                    if (ShizukuAccess.state() == ShizukuAccess.State.CONNECTING) {
                        ShizukuAccess.awaitConnection(CONNECT_WAIT_MS)
                    }
                    val payload = statePayload()
                    runOnUiThread { result.success(payload) }
                }
            }
            "requestPermission" -> {
                val requested = ShizukuAccess.request()
                if (!requested) {
                    result.error(
                        "SHIZUKU_DENIED_PERMANENTLY",
                        "Open the Shizuku app and allow BloatGuard under Authorized apps.",
                        null
                    )
                    return
                }
                executor.execute {
                    ShizukuAccess.awaitConnection(CONNECT_WAIT_MS)
                    val connected = ShizukuAccess.connected
                    runOnUiThread { result.success(connected) }
                }
            }
            "openShizuku" -> {
                val managerPkg = ShizukuAccess.findManagerPackage()
                val launch = managerPkg?.let { packageManager.getLaunchIntentForPackage(it) }
                if (launch != null) {
                    startActivity(launch)
                } else {
                    startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(ShizukuAccess.DOWNLOAD_PAGE)))
                }
                result.success(true)
            }
            "getAppIcons" -> {
                val packages = call.argument<List<String>>("packages") ?: emptyList()
                fetchAppIcons(packages, result)
            }
            "getAppLabels" -> {
                val packages = call.argument<List<String>>("packages") ?: emptyList()
                fetchAppLabels(packages, result)
            }
            "runShell" -> {
                val command = call.argument<String>("command")
                if (command.isNullOrBlank()) {
                    result.error("INVALID_ARGS", "Shell command must not be empty.", null)
                    return
                }
                executeShell(command, result)
            }
            else -> result.notImplemented()
        }
    }

    private fun fetchAppIcons(packages: List<String>, result: MethodChannel.Result) {
        executor.execute {
            val pm = packageManager
            val icons = HashMap<String, ByteArray>()
            val flags = PackageManager.MATCH_DISABLED_COMPONENTS or
                PackageManager.MATCH_UNINSTALLED_PACKAGES
            for (pkg in packages.take(60)) {
                try {
                    val info = pm.getApplicationInfo(pkg, flags)
                    val drawable = pm.getApplicationIcon(info)
                    icons[pkg] = drawableToPng(drawable)
                } catch (_: Throwable) {
                    // Package not installed or icon unavailable.
                }
            }
            runOnUiThread { result.success(icons) }
        }
    }

    private fun fetchAppLabels(packages: List<String>, result: MethodChannel.Result) {
        executor.execute {
            val pm = packageManager
            val labels = HashMap<String, String>()
            val flags = PackageManager.MATCH_DISABLED_COMPONENTS or
                PackageManager.MATCH_UNINSTALLED_PACKAGES
            for (pkg in packages.take(300)) {
                try {
                    val info = pm.getApplicationInfo(pkg, flags)
                    val label = pm.getApplicationLabel(info).toString().trim()
                    if (label.isNotEmpty()) {
                        labels[pkg] = label
                    }
                } catch (_: Throwable) {
                    // Package label unavailable.
                }
            }
            runOnUiThread { result.success(labels) }
        }
    }

    private fun drawableToPng(drawable: Drawable): ByteArray {
        val size = 72
        val bitmap = if (drawable is BitmapDrawable && drawable.bitmap != null) {
            Bitmap.createScaledBitmap(drawable.bitmap, size, size, true)
        } else {
            val bmp = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
            val canvas = Canvas(bmp)
            drawable.setBounds(0, 0, canvas.width, canvas.height)
            drawable.draw(canvas)
            bmp
        }
        return ByteArrayOutputStream().use { stream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 90, stream)
            stream.toByteArray()
        }
    }

    private fun statePayload(): Map<String, Any?> {
        val state = ShizukuAccess.state()
        return mapOf(
            "state" to state.name,
            "available" to (state == ShizukuAccess.State.CONNECTED || state == ShizukuAccess.State.NOT_ALLOWED || state == ShizukuAccess.State.CONNECTING),
            "granted" to (state == ShizukuAccess.State.CONNECTED),
            "asRoot" to ShizukuAccess.asRoot,
        )
    }

    private fun executeShell(command: String, result: MethodChannel.Result) {
        executor.execute {
            try {
                if (ShizukuAccess.state() == ShizukuAccess.State.CONNECTING) {
                    ShizukuAccess.awaitConnection(CONNECT_WAIT_MS)
                }
                val process = ShizukuAccess.start(listOf("sh", "-c", command))
                val stdout = process.inputStream.bufferedReader().use { it.readText() }
                val stderr = process.errorStream.bufferedReader().use { it.readText() }
                val finished = process.waitFor(SHELL_TIMEOUT_SECONDS, TimeUnit.SECONDS)
                if (!finished) {
                    process.destroy()
                    runOnUiThread {
                        result.error("TIMEOUT", "Shizuku command timed out after ${SHELL_TIMEOUT_SECONDS}s.", null)
                    }
                    return@execute
                }
                val payload = mapOf(
                    "exitCode" to process.exitValue(),
                    "stdout" to stdout,
                    "stderr" to stderr
                )
                runOnUiThread { result.success(payload) }
            } catch (t: Throwable) {
                runOnUiThread {
                    result.error("SHELL_ERROR", t.message ?: "Failed to execute command via Shizuku.", null)
                }
            }
        }
    }
}
