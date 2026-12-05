package com.selfbot.starshipflightsimulator

import android.content.Context
import android.os.Build
import java.io.PrintWriter
import java.io.StringWriter
import java.time.Instant
import java.time.ZoneOffset
import java.time.format.DateTimeFormatter

/**
 * Small, stable, AI-readable diagnostics writer.
 *
 * Files are private to the app until the user explicitly exports them:
 * diagnostics/session.txt, diagnostics/events.txt, diagnostics/errors.txt.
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
    @Volatile private var initialised = false
    private var previousHandler: Thread.UncaughtExceptionHandler? = null

    @Synchronized
    fun initialise(context: Context) {
        if (initialised) return
        appContext = context.applicationContext
        val dir = appContext.getDir(DIRECTORY, Context.MODE_PRIVATE)
        if (!dir.exists()) dir.mkdirs()

        writeSessionHeader()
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
        if (!initialised) return
        append("events.txt", record("EVENT", name, fields.toList()))
    }

    @Synchronized
    fun error(name: String, throwable: Throwable, vararg fields: Pair<String, String>) {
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
    }

    fun read(name: String): String {
        require(name in LOG_NAMES) { "Unknown diagnostics file: $name" }
        if (!::appContext.isInitialized) return ""
        val file = java.io.File(appContext.getDir(DIRECTORY, Context.MODE_PRIVATE), name)
        return if (file.exists()) file.readText(Charsets.UTF_8) else ""
    }

    fun bundle(): String = buildString {
        append("STARSHIP_FLIGHT_SIMULATOR_DIAGNOSTICS\n")
        append("BUNDLE_FORMAT=1\n")
        append("PRIMARY_CODING_ASSISTANT=ChatGPT\n")
        append("AI_HANDOFF_REQUIRED=").append(HANDOFF_INSTRUCTION).append('\n')
        append("NOTE=Plain-text diagnostics. Timestamps are UTC.\n\n")
        for (name in LOG_NAMES) {
            append("===== ").append(name).append(" =====\n")
            append(read(name).ifBlank { "(empty)\n" })
            append("\n")
        }
    }

    fun logNames(): List<String> = LOG_NAMES

    private fun writeSessionHeader() {
        val text = buildString {
            append("FORMAT_VERSION=1\n")
            append("APP_ID=com.selfbot.starshipflightsimulator\n")
            append("APP_VERSION=").append(appContext.packageManager.getPackageInfo(appContext.packageName, 0).versionName ?: "unknown").append('\n')
            append("SESSION_STARTED_UTC=").append(now()).append('\n')
            append("ANDROID_RELEASE=").append(clean(Build.VERSION.RELEASE ?: "unknown")).append('\n')
            append("ANDROID_SDK=").append(Build.VERSION.SDK_INT).append('\n')
            append("DEVICE_MANUFACTURER=").append(clean(Build.MANUFACTURER ?: "unknown")).append('\n')
            append("DEVICE_MODEL=").append(clean(Build.MODEL ?: "unknown")).append('\n')
            append("DEVICE_ABI=").append(clean(Build.SUPPORTED_ABIS.firstOrNull() ?: "unknown")).append('\n')
            append("LOG_FORMAT=key=value; UTF-8; UTC timestamps\n")
            append("PRIMARY_CODING_ASSISTANT=ChatGPT\n")
            append("AI_HANDOFF_REQUIRED=").append(HANDOFF_INSTRUCTION).append('\n')
        }
        write("session.txt", text)
    }

    private fun record(type: String, name: String, fields: List<Pair<String, String>>): String =
        buildString {
            append("TIME_UTC=").append(now())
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
        val file = java.io.File(appContext.getDir(DIRECTORY, Context.MODE_PRIVATE), name)
        file.appendText(text, Charsets.UTF_8)
        if (file.length() > MAX_FILE_BYTES) {
            val retained = file.readText(Charsets.UTF_8).takeLast(MAX_FILE_BYTES / 2)
            file.writeText("TRUNCATED=older records removed to cap log size\n$retained", Charsets.UTF_8)
        }
    }

    private fun write(name: String, text: String) {
        val file = java.io.File(appContext.getDir(DIRECTORY, Context.MODE_PRIVATE), name)
        file.writeText(text, Charsets.UTF_8)
    }

    private val LOG_NAMES = listOf("session.txt", "events.txt", "errors.txt")
}
