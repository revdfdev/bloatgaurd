package io.github.revdfdev.bloatguard.shell

import android.content.ComponentName
import android.content.Context
import android.content.ServiceConnection
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.os.IBinder
import android.os.ParcelFileDescriptor
import android.os.RemoteException
import rikka.shizuku.Shizuku
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.util.concurrent.CopyOnWriteArraySet

/**
 * Manages Shizuku binder lifecycle, permission, and bound user service.
 */
object ShizukuAccess {
    const val DOWNLOAD_PAGE = "https://shizuku.rikka.app/download/"
    private const val DEFAULT_MANAGER = "moe.shizuku.privileged.api"
    private const val MANAGER_PROVIDER = "moe.shizuku.manager.ShizukuManagerProvider"
    private const val REQUEST_CODE = 1001

    enum class State {
        NOT_INSTALLED,
        NOT_RUNNING,
        TOO_OLD,
        NOT_ALLOWED,
        CONNECTING,
        CONNECTED,
    }

    @Volatile
    private var service: IShellService? = null

    @Volatile
    private var uid = -1

    private lateinit var app: Context
    private val listeners = CopyOnWriteArraySet<() -> Unit>()
    private var initialized = false

    val connected: Boolean get() = service != null
    val asRoot: Boolean get() = connected && uid == 0

    @Synchronized
    fun init(context: Context) {
        if (initialized) return
        initialized = true
        app = context.applicationContext
        Shizuku.addBinderReceivedListenerSticky {
            connectIfAllowed()
            changed()
        }
        Shizuku.addBinderDeadListener { drop() }
        Shizuku.addRequestPermissionResultListener { _, _ ->
            connectIfAllowed()
            changed()
        }
    }

    fun addListener(listener: () -> Unit) = listeners.add(listener)

    fun removeListener(listener: () -> Unit) = listeners.remove(listener)

    private fun changed() = listeners.forEach { it() }

    fun state(): State = when {
        connected -> State.CONNECTED
        !Shizuku.pingBinder() -> if (installed()) State.NOT_RUNNING else State.NOT_INSTALLED
        Shizuku.isPreV11() -> State.TOO_OLD
        !allowed() -> State.NOT_ALLOWED
        else -> State.CONNECTING
    }

    fun awaitConnection(millis: Long) {
        val end = System.currentTimeMillis() + millis
        while (System.currentTimeMillis() < end) {
            val now = state()
            if (now != State.CONNECTING) return
            Thread.sleep(100)
        }
    }

    /**
     * Finds the installed Shizuku manager package, supporting custom/repackaged
     * builds (e.g. different package names exposing ShizukuManagerProvider).
     */
    fun findManagerPackage(): String? {
        try {
            app.packageManager.getPackageInfo(DEFAULT_MANAGER, 0)
            return DEFAULT_MANAGER
        } catch (_: PackageManager.NameNotFoundException) {
            // Fall through to dynamic provider lookup.
        }
        val providers = try {
            @Suppress("DEPRECATION")
            app.packageManager.queryContentProviders(null, 0, 0)
        } catch (_: Throwable) {
            emptyList()
        }
        for (info in providers) {
            if (info.name == MANAGER_PROVIDER ||
                info.authority?.endsWith(".shizuku") == true &&
                info.name.contains("ShizukuManagerProvider", ignoreCase = true)
            ) {
                return info.packageName
            }
        }
        return null
    }

    private fun installed(): Boolean = findManagerPackage() != null

    private fun allowed(): Boolean =
        Shizuku.pingBinder() &&
            !Shizuku.isPreV11() &&
            Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED

    /**
     * Requests Shizuku permission or triggers service binding if already granted.
     * Returns false when the user chose "don't ask again" and must allow in the Shizuku app.
     */
    fun request(): Boolean {
        if (!Shizuku.pingBinder() || Shizuku.isPreV11()) return true
        if (allowed()) {
            connectIfAllowed()
        } else if (Shizuku.shouldShowRequestPermissionRationale()) {
            return false
        } else {
            Shizuku.requestPermission(REQUEST_CODE)
        }
        return true
    }

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, binder: IBinder?) {
            if (binder == null || !binder.pingBinder()) return
            uid = Shizuku.getUid()
            service = IShellService.Stub.asInterface(binder)
            changed()
        }

        override fun onServiceDisconnected(name: ComponentName) = drop()
    }

    private fun connectIfAllowed() {
        if (connected || !allowed()) return
        val version = app.packageManager.getPackageInfo(app.packageName, 0)
        @Suppress("DEPRECATION")
        val args = Shizuku.UserServiceArgs(
            ComponentName(app.packageName, ShellService::class.java.name)
        )
            .daemon(false)
            .processNameSuffix("shell")
            .debuggable(app.applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE != 0)
            .version((version.lastUpdateTime / 1000).toInt())
        Shizuku.bindUserService(args, connection)
    }

    private fun drop() {
        service = null
        uid = -1
        changed()
    }

    @Throws(IOException::class)
    fun start(command: List<String>): Process {
        val shell = service ?: throw IOException("Shizuku is not connected")
        return try {
            RemoteProcess(shell.start(command.toTypedArray()))
        } catch (e: RemoteException) {
            throw IOException("Shizuku stopped responding", e)
        }
    }

    private class RemoteProcess(private val remote: IRemoteProcess) : Process() {
        private val stdin: OutputStream = ParcelFileDescriptor.AutoCloseOutputStream(remote.input)
        private val stdout: InputStream = ParcelFileDescriptor.AutoCloseInputStream(remote.output)
        private val stderr: InputStream = ParcelFileDescriptor.AutoCloseInputStream(remote.error)

        override fun getOutputStream(): OutputStream = stdin
        override fun getInputStream(): InputStream = stdout
        override fun getErrorStream(): InputStream = stderr
        override fun waitFor(): Int = remote.waitFor()
        override fun exitValue(): Int = remote.exitValue()
        override fun destroy() = remote.destroy()
        override fun isAlive(): Boolean = remote.isAlive
    }
}
