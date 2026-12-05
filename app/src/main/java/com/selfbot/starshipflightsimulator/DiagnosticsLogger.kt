package com.selfbot.starshipflightsimulator

import android.content.Context
import android.os.Build
import java.io.File
import java.io.PrintWriter
import java.io.StringWriter
import java.time.Instant
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter
import java.util.UUID

/**
 * Small, stable, AI-readable diagnostics writer.
 *
 * Files are private to the app until the user explicitly exports them:
 * files/diagnostics/session.txt, events.txt and errors.txt.
 * Logging is best-effort and must never prevent the app from starting or running.
 */
object DiagnosticsLogger {
    private const val DIRECTORY = "diagnostics"
    private const val MAX_FILE_BYTES = 256 * 1024
    private const val HANDOFF_INSTRUCTION =
        "Attach session.txt, events.txt and errors.txt to a ChatGPT conversation for diagnosis. " +
        "ChatGPT is the project's primary coding assistant: analyse the evidence, identify likely root cause, " +
        "propose or implement an authorised fix, add a regression test, and verify the Android build. " +
        "Do not claim a fix or device test unless actually completed."

    private val timestamp = DateTimeFormatter.ISO_INSTANT.withZone(ZoneOffset.UTC)
    private lateinit var appContext: Context
    private var logDirectory: File? = null
    private var sessionId = "unavailable"
    @Volatile private var initialised = false
    @Volatile private var loggingAvailable = false
    private var previousHandler: Thread.UncaughtExceptionHandler? = null

    @Synchronized
    fun initialise(context: Context) {
        if (initialised) return
        appContext = context.applicationContext
        sessionId = UUID.randomUUID().toString()

        try {
            val directory = File(appContext.filesDir, DIRECTORY)
            if (!directory.exists() && !directory.mkdirs()) {
                throw IllegalStateException("Could not create diagnostics directory")
            }
            logDirectory = directory
            writeSessionHeader()
            loggingAvailable = true
        } catch (_: Exception) {
            // Diagnostics are best-effort. Storage problems must not block app startup.
            loggingAvailable = false
        }
        initialised = true
        event("APP_START", "process" to android.os.Process.myPid().toString())

        previousHandler = Thread.getDefaultUncaughtExceptionHandler()
        Thread.setDefaultUncaughtExceptionHandler { thread, throwable ->
            try {
                error("UNCAUGHT_EXCEPTION", throwable, "thread" to thread.name)
            } catch (_: Throwable) {
                // Never let diagnostics handling prevent Android's normal crash handling.
            } finally {
                if (previousHandler != null) {
                    previousHandler?.uncaughtException(thread, throwable)
                } else {
                    android.os.Process.killProcess(android.os.Process.myPid())
                    kotlin.system.exitProcess(10)
                }
            }
        }
    }

    @Synchronized
    fun event(name: String, vararg fields: Pair<String, String>) {
        if (!initialised || !loggingAvailable) return
        try {
            append("events.txt", record("EVENT", name, fields.toList()))
        } catch (_: Exception) {
            loggingAvailable = false
        }
    }

    @Synchronized
    fun error(name: String, throwable: Throwable, vararg fields: Pair<String, String>) {
        if (!initialised || !loggingAvailable) return
        try {
            val details = StringWriter().also { writer ->
                throwable.printStackTrace(PrintWriter(writer))
            }.toString()
            val block = buildString {
                append("AI_HANDOFF_REQUIRED=").append(clean(HANDOFF_INSTRUCTION)).append('\n')
                append("PRIMARY_CODING_ASSISTANT=ChatGPT\n")
                append(record("ERROR", name, fields.toList() + ("exception" to throwable.javaClass.name)))
                append("MESSAGE=").append(clean(throwable.message ?: "(no message)")).append('\n')
                append("STACK_TRACE_BEGIN\n")
                append(details.trimEnd()).append('\n')
                append("STACK_TRACE_END\n")
            }
            append("errors.txt", block)
        } catch (_: Exception) {
            loggingAvailable = false
        }
    }

    fun read(name: String): String {
        require(name in LOG_NAMES) { "Unknown diagnostics file: $name" }
        val directory = logDirectory ?: return ""
        val file = File(directory, name)
        return try {
            if (file.isFile) file.readText(Charsets.UTF_8) else ""
        } catch (_: Exception) {
            ""
        }
    }

    fun bundle(): String = buildString {
        append("STARSHIP_FLIGHT_SIMULATOR_DIAGNOSTICS\n")
        append("BUNDLE_FORMAT=1\n")
        append("PRIMARY_CODING_ASSISTANT=ChatGPT\n")
        append("AI_HANDOFF_REQUIRED=").append(HANDOFF_INSTRUCTION).append('\n')
        append("NOTE=Plain-text diagnostics. Timestamps are UTC. Match records by SESSION_ID.\n\n")
        for (name in LOG_NAMES) {
            append("===== ").append(name).append(" =====\n")
            append(read(name).ifBlank { "(empty)\n" })
            append("\n")
        }
    }

    fun logNames(): List<String> = LOG_NAMES

    private fun writeSessionHeader() {
        val versionName = try {
            appContext.packageManager.getPackageInfo(appContext.packageName, 0).versionName ?: "unknown"
        } catch (_: Exception) {
            "unknown"
        }
        val text = buildString {
            append("SESSION_RECORD_BEGIN\n")
            append("FORMAT_VERSION=1\n")
            append("APP_ID=com.selfbot.starshipflightsimulator\n")
            append("APP_VERSION=").append(clean(versionName)).append('\n')
            append("SESSION_ID=").append(sessionId).append('\n')
            append("SESSION_STARTED_UTC=").append(now()).append('\n')
            append("ANDROID_RELEASE=").append(clean(Build.VERSION.RELEASE ?: "unknown")).append('\n')
            append("ANDROID_SDK=").append(Build.VERSION.SDK_INT).append('\n')
            append("DEVICE_MANUFACTURER=").append(clean(Build.MANUFACTURER ?: "unknown")).append('\n')
            append("DEVICE_MODEL=").append(clean(Build.MODEL ?: "unknown")).append('\n')
            append("DEVICE_ABI=").append(clean(Build.SUPPORTED_ABIS.firstOrNull() ?: "unknown")).append('\n')
            append("LOG_FORMAT=key=value; UTF-8; UTC timestamps\n")
            append("PRIMARY_CODING_ASSISTANT=ChatGPT\n")
            append("AI_HANDOFF_REQUIRED=").append(HANDOFF_INSTRUCTION).append('\n')
            append("SESSION_RECORD_END\n\n")
        }
        append("session.txt", text)
    }

    private fun record(type: String, name: String, fields: List<Pair<String, String>>): String =
        buildString {
            append("TIME_UTC=").append(now())
            append(" SESSION_ID=").append(sessionId)
            append(" TYPE=").append(clean(type))
            append(" NAME=").append(clean(name))
            for ((key, value) in fields) {
                append(' ').append(clean(key)).append('=').append(clean(value))
            }
            append('\n')
        }

    private fun now(): String = timestamp.format(Instant.now())

    private fun clean(value: String): String = value
        .replace("\\", "\\\\")
        .replace("\r", "\\r")
        .replace("\n", "\\n")

    private fun append(name: String, text: String) {
        val directory = logDirectory ?: return
        val file = File(directory, name)
        file.appendText(text, Charsets.UTF_8)
        if (file.length() > MAX_FILE_BYTES) {
            val bytes = file.readBytes()
            val targetStart = (bytes.size - MAX_FILE_BYTES / 2).coerceAtLeast(0)
            var start = targetStart
            if (start > 0) {
                while (start < bytes.size && bytes[start - 1] != '\n'.code.toByte()) start++
            }
            val retained = bytes.copyOfRange(start.coerceAtMost(bytes.size), bytes.size)
                .toString(Charsets.UTF_8)
            file.writeText("TRUNCATED=older records removed to cap log size\n$retained", Charsets.UTF_8)
        }
    }

    private fun write(name: String, text: String) {
        val directory = logDirectory ?: return
        File(directory, name).writeText(text, Charsets.UTF_8)
    }

    private val LOG_NAMES = listOf("session.txt", "events.txt", "errors.txt")
}
