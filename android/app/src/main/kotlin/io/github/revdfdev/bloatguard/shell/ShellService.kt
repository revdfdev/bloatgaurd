package io.github.revdfdev.bloatguard.shell

import android.content.Context
import android.os.ParcelFileDescriptor
import androidx.annotation.Keep
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import kotlin.system.exitProcess

/**
 * Runs in its own process, started by Shizuku with shell (uid 2000) or root (uid 0) identity.
 */
class ShellService() : IShellService.Stub() {
    @Keep
    @Suppress("UNUSED_PARAMETER")
    constructor(context: Context) : this()

    override fun destroy() {
        exitProcess(0)
    }

    override fun start(command: Array<String>): IRemoteProcess =
        Running(ProcessBuilder(*command).start())

    private class Running(private val process: Process) : IRemoteProcess.Stub() {
        private val stdin = ParcelFileDescriptor.createPipe()
        private val stdout = ParcelFileDescriptor.createPipe()
        private val stderr = ParcelFileDescriptor.createPipe()

        init {
            copy(ParcelFileDescriptor.AutoCloseInputStream(stdin[0]), process.outputStream)
            copy(process.inputStream, ParcelFileDescriptor.AutoCloseOutputStream(stdout[1]))
            copy(process.errorStream, ParcelFileDescriptor.AutoCloseOutputStream(stderr[1]))
        }

        private fun copy(from: InputStream, to: OutputStream) {
            Thread {
                try {
                    from.use { input ->
                        to.use { output ->
                            val buffer = ByteArray(64 * 1024)
                            while (true) {
                                val count = input.read(buffer)
                                if (count < 0) break
                                output.write(buffer, 0, count)
                                output.flush()
                            }
                        }
                    }
                } catch (_: IOException) {
                    // Pipe closed when process finishes.
                }
            }.apply { isDaemon = true }.start()
        }

        override fun getInput(): ParcelFileDescriptor = stdin[1]
        override fun getOutput(): ParcelFileDescriptor = stdout[0]
        override fun getError(): ParcelFileDescriptor = stderr[0]
        override fun waitFor(): Int = process.waitFor()
        override fun isAlive(): Boolean = process.isAlive
        override fun exitValue(): Int = process.exitValue()
        override fun destroy() {
            process.destroy()
        }
    }
}
