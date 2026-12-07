package com.selfbot.starshipflightsimulator

import android.app.Activity
import android.content.Intent
import android.app.AlertDialog
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RadialGradient
import android.graphics.Shader
import android.graphics.Typeface
import android.os.Bundle
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.WindowInsets
import android.widget.Button
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.graphics.drawable.GradientDrawable

class MainActivity : Activity() {
    private var pendingExportName: String? = null
    private var pendingOpenAfterExport: Boolean = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        pendingExportName = savedInstanceState?.getString(STATE_PENDING_EXPORT)
        pendingOpenAfterExport = savedInstanceState?.getBoolean(STATE_PENDING_OPEN, false) ?: false
        DiagnosticsLogger.initialise(this)
        DiagnosticsLogger.event("MAIN_ACTIVITY_CREATED")
        window.statusBarColor = Color.rgb(7, 10, 15)
        window.navigationBarColor = Color.rgb(7, 10, 15)
        setContentView(buildTitleScreen())
    }

    private fun buildTitleScreen(): View {
        val root = FrameLayout(this)
        root.addView(HexTileBackgroundView(this), FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT
        ))

        val content = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(28), dp(24), dp(28), dp(24))
        }

        val eyebrow = label("STARSHIP", 18f, Color.rgb(242, 146, 61), true).apply {
            gravity = Gravity.CENTER
            letterSpacing = 0.34f
        }
        content.addView(eyebrow)

        val title = label("FLIGHT SIMULATOR", 30f, Color.WHITE, true).apply {
            gravity = Gravity.CENTER
            letterSpacing = 0.075f
            setShadowLayer(12f, 0f, 2f, Color.BLACK)
            setPadding(0, dp(5), 0, dp(2))
        }
        content.addView(title)

        val subtitle = label("SANDBOX FLIGHT PROGRAMME", 11f, Color.rgb(185, 194, 202), true).apply {
            gravity = Gravity.CENTER
            letterSpacing = 0.20f
            setPadding(0, dp(10), 0, dp(24))
        }
        content.addView(subtitle)

        val status = label("BETA 0.1.0  /  TITLE SCREEN PREVIEW", 10f, Color.rgb(242, 146, 61), true).apply {
            gravity = Gravity.CENTER
            setPadding(dp(14), dp(9), dp(14), dp(9))
            background = rounded(Color.rgb(19, 22, 26), 8)
        }
        content.addView(status)

        val startButton = Button(this).apply {
            text = "ENTER BETA PREVIEW"
            isAllCaps = false
            textSize = 15f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.rgb(8, 12, 16))
            setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.rgb(242, 146, 61)))
            setOnClickListener { showBetaNotice() }
        }
        content.addView(startButton, LinearLayout.LayoutParams(dp(300), dp(54)).apply {
            topMargin = dp(28)
        })

        val worldsButton = menuButton("WORLDS") { showWorldsPreview() }
        content.addView(worldsButton, LinearLayout.LayoutParams(dp(300), dp(46)).apply {
            topMargin = dp(8)
        })

        val settingsButton = menuButton("SETTINGS") { showSettingsPreview() }
        content.addView(settingsButton, LinearLayout.LayoutParams(dp(300), dp(46)))

        val creditsButton = Button(this).apply {
            text = "Credits & licences"
            isAllCaps = false
            setTextColor(Color.rgb(242, 146, 61))
            setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.TRANSPARENT))
            setOnClickListener { showCredits() }
        }
        content.addView(creditsButton, LinearLayout.LayoutParams(dp(300), dp(48)))

        val diagnosticsButton = Button(this).apply {
            text = "Diagnostics & logs"
            isAllCaps = false
            setTextColor(Color.rgb(205, 213, 220))
            setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.TRANSPARENT))
            setOnClickListener { showDiagnostics() }
        }
        content.addView(diagnosticsButton, LinearLayout.LayoutParams(dp(300), dp(44)))

        val openErrorLogButton = menuButton("OPEN ERROR LOG IN FILES") {
            DiagnosticsLogger.event("ERROR_LOG_OPEN_REQUESTED")
            requestLogExport("errors.txt", openAfterSave = true)
        }
        content.addView(openErrorLogButton, LinearLayout.LayoutParams(dp(300), dp(44)))

        val contentScroll = ScrollView(this).apply {
            isFillViewport = true
            isVerticalScrollBarEnabled = false
            overScrollMode = View.OVER_SCROLL_NEVER
            addView(content, FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT
            ))
        }
        root.addView(contentScroll, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT
        ))

        val footer = label("UNOFFICIAL FAN PROJECT  •  ANDROID EDITION", 9f, Color.rgb(175, 184, 192), true).apply {
            gravity = Gravity.CENTER
            letterSpacing = 0.12f
            setShadowLayer(8f, 0f, 1f, Color.BLACK)
        }
        root.addView(footer, FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT, dp(34), Gravity.BOTTOM
        ))

        // Android 15+ enforces edge-to-edge for targetSdk 35. Keep controls and
        // footer clear of status/navigation bars while the background fills the screen.
        root.setOnApplyWindowInsetsListener { _, insets ->
            val left: Int
            val top: Int
            val right: Int
            val bottom: Int
            if (Build.VERSION.SDK_INT >= 30) {
                val safeInsets = insets.getInsets(
                    WindowInsets.Type.systemBars() or WindowInsets.Type.displayCutout()
                )
                left = safeInsets.left
                top = safeInsets.top
                right = safeInsets.right
                bottom = safeInsets.bottom
            } else {
                left = insets.systemWindowInsetLeft
                top = insets.systemWindowInsetTop
                right = insets.systemWindowInsetRight
                bottom = insets.systemWindowInsetBottom
            }
            content.setPadding(
                dp(28) + left,
                dp(24) + top,
                dp(28) + right,
                dp(24) + bottom + dp(34)
            )
            val footerParams = footer.layoutParams as FrameLayout.LayoutParams
            footerParams.bottomMargin = bottom
            footer.layoutParams = footerParams
            insets
        }
        return root
    }


    override fun onSaveInstanceState(outState: Bundle) {
        outState.putString(STATE_PENDING_EXPORT, pendingExportName)
        outState.putBoolean(STATE_PENDING_OPEN, pendingOpenAfterExport)
        super.onSaveInstanceState(outState)
    }

    override fun onResume() {
        super.onResume()
        DiagnosticsLogger.event("APP_RESUMED")
        val runtime = Runtime.getRuntime()
        DiagnosticsLogger.debug(
            "RUNTIME_SNAPSHOT",
            "heap_used_bytes" to (runtime.totalMemory() - runtime.freeMemory()).toString(),
            "heap_max_bytes" to runtime.maxMemory().toString(),
            "available_processors" to runtime.availableProcessors().toString(),
            "uptime_ms" to android.os.SystemClock.elapsedRealtime().toString()
        )
    }

    override fun onPause() {
        DiagnosticsLogger.event("APP_PAUSED")
        super.onPause()
    }

    private fun menuButton(title: String, action: () -> Unit): Button =
        Button(this).apply {
            text = title
            isAllCaps = false
            textSize = 13f
            typeface = Typeface.create("sans-serif", Typeface.BOLD)
            setTextColor(Color.rgb(226, 232, 237))
            setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.rgb(29, 35, 42)))
            setOnClickListener { action() }
        }

    private fun showBetaNotice() {
        DiagnosticsLogger.event("BETA_PREVIEW_OPENED")
        AlertDialog.Builder(this)
            .setTitle("Beta preview")
            .setMessage(
                "This is the first Android beta: an interactive title screen and app shell.\n\n" +
                "The 3D flight simulator, vehicle controls, launch operations and persistent Worlds " +
                "are not part of this build yet. This button will become the entry point to the sandbox " +
                "when those systems are ready."
            )
            .setPositiveButton("Understood", null)
            .show()
    }

    private fun showWorldsPreview() {
        DiagnosticsLogger.event("WORLDS_PREVIEW_OPENED")
        val slots = arrayOf(
            "WORLD 01  ·  NOT AVAILABLE IN THIS BETA",
            "WORLD 02  ·  NOT AVAILABLE IN THIS BETA",
            "WORLD 03  ·  NOT AVAILABLE IN THIS BETA",
            "WORLD 04  ·  NOT AVAILABLE IN THIS BETA"
        )
        AlertDialog.Builder(this)
            .setTitle("Worlds")
            .setMessage(
                "The game is planned to have exactly four independent persistent Worlds. " +
                "Save creation and loading are not implemented in this title-screen preview."
            )
            .setItems(slots) { _, index ->
                DiagnosticsLogger.event("WORLD_SLOT_PREVIEW_SELECTED", "slot" to (index + 1).toString())
                AlertDialog.Builder(this)
                    .setTitle("World ${index + 1}")
                    .setMessage("World save functionality is not included in this beta.")
                    .setPositiveButton("OK", null)
                    .show()
            }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun showSettingsPreview() {
        DiagnosticsLogger.event("SETTINGS_PREVIEW_OPENED")
        AlertDialog.Builder(this)
            .setTitle("Settings")
            .setMessage(
                "Settings controls will be added alongside the systems they configure.\n\n" +
                "Graphics, audio, touch-control and accessibility settings are not available in this preview."
            )
            .setPositiveButton("Close", null)
            .show()
    }

    private fun showDiagnostics() {
        val choices = arrayOf(
            "Share combined AI-readable log",
            "Export session.txt",
            "Export events.txt",
            "Export errors.txt",
            "Export debug.txt"
        )
        AlertDialog.Builder(this)
            .setTitle("Diagnostics & logs")
            .setMessage("Logs are stored privately by the app. Export individual files or share the combined report. The debug log records lifecycle and runtime breadcrumbs without personal content.")
            .setItems(choices) { _, which ->
                when (which) {
                    0 -> shareDiagnostics()
                    1 -> requestLogExport("session.txt")
                    2 -> requestLogExport("events.txt")
                    3 -> requestLogExport("errors.txt")
                    4 -> requestLogExport("debug.txt")
                }
            }
            .setNegativeButton("Close", null)
            .show()
    }

    private fun shareDiagnostics() {
        DiagnosticsLogger.event("LOG_BUNDLE_SHARE_REQUESTED")
        val intent = Intent(Intent.ACTION_SEND).apply {
            type = "text/plain"
            putExtra(Intent.EXTRA_SUBJECT, "Starship Flight Simulator diagnostics")
            putExtra(Intent.EXTRA_TEXT, DiagnosticsLogger.bundle())
        }
        startActivity(Intent.createChooser(intent, "Share diagnostics"))
    }

    private fun requestLogExport(name: String, openAfterSave: Boolean = false) {
        pendingExportName = name
        pendingOpenAfterExport = openAfterSave
        DiagnosticsLogger.event("LOG_EXPORT_REQUESTED", "file" to name)
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "text/plain"
            putExtra(Intent.EXTRA_TITLE, name)
        }
        startActivityForResult(intent, REQUEST_EXPORT_LOG)
    }

    @Deprecated("Uses the platform document picker for broad Android compatibility")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_EXPORT_LOG) return
        val name = pendingExportName ?: return
        pendingExportName = null
        val openAfterSave = pendingOpenAfterExport
        pendingOpenAfterExport = false
        val uri = data?.data
        if (resultCode != RESULT_OK || uri == null) {
            DiagnosticsLogger.event("LOG_EXPORT_CANCELLED", "file" to name)
            return
        }
        try {
            contentResolver.openOutputStream(uri)?.use { output ->
                output.write(DiagnosticsLogger.read(name).toByteArray(Charsets.UTF_8))
            } ?: error("Android did not provide an output stream")
            DiagnosticsLogger.event("LOG_EXPORTED", "file" to name)
            if (openAfterSave) {
                try {
                    val viewIntent = Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(uri, "text/plain")
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    }
                    startActivity(Intent.createChooser(viewIntent, "Open $name"))
                } catch (failure: Exception) {
                    DiagnosticsLogger.error("LOG_VIEW_FAILED", failure, "file" to name)
                    AlertDialog.Builder(this)
                        .setTitle("Log saved")
                        .setMessage("$name was saved using the Android Files picker, but no text viewer is available to open it.")
                        .setPositiveButton("OK", null)
                        .show()
                }
            } else {
                AlertDialog.Builder(this)
                    .setMessage("$name exported successfully.")
                    .setPositiveButton("OK", null)
                    .show()
            }
        } catch (failure: Exception) {
            DiagnosticsLogger.error("LOG_EXPORT_FAILED", failure, "file" to name)
            AlertDialog.Builder(this)
                .setTitle("Export failed")
                .setMessage(failure.message ?: "Could not export the log file.")
                .setPositiveButton("OK", null)
                .show()
        }
    }

    private fun label(value: String, size: Float, colour: Int, bold: Boolean): TextView =
        TextView(this).apply {
            text = value
            textSize = size
            setTextColor(colour)
            typeface = if (bold) Typeface.create("sans-serif", Typeface.BOLD) else Typeface.DEFAULT
        }

    private fun rounded(colour: Int, radius: Int) = GradientDrawable().apply {
        setColor(colour)
        cornerRadius = dp(radius).toFloat()
        setStroke(dp(1), Color.rgb(75, 68, 59))
    }

    private fun showCredits() {
        AlertDialog.Builder(this)
            .setTitle("Credits & licences")
            .setMessage(
                "Starship Flight Simulator is an independent, unofficial fan project. " +
                "It is not affiliated with or endorsed by SpaceX or NASA.\n\n" +
                "V1 is an original title-screen shell. No third-party game assets or telemetry " +
                "are bundled in this build. Research acknowledgements and licence records " +
                "are maintained in the project's GitHub repository.\n\n" +
                "AI TRANSPARENCY\n" +
                "AI tools assist development through brainstorming, technical planning, research assistance, code generation, debugging and documentation. AI-assisted contributions are reviewed and evaluated. AI output is not treated as authoritative: technical claims, simulation behaviour, tests, source provenance and licence requirements must be checked. AI does not replace engineering judgement or the project author's responsibility for the final product."
            )
            .setPositiveButton("Close", null)
            .show()
    }

    private fun dp(value: Int): Int = (value * resources.displayMetrics.density).toInt()

    companion object {
        private const val REQUEST_EXPORT_LOG = 4102
        private const val STATE_PENDING_EXPORT = "pending_diagnostics_export"
        private const val STATE_PENDING_OPEN = "pending_diagnostics_open_after_export"
    }
}

/** Procedural dark ceramic heat-shield background; no third-party image asset required. */
private class HexTileBackgroundView(context: android.content.Context) : View(context) {
    private val tilePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply { style = Paint.Style.FILL }
    private val seamPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.rgb(3, 5, 8)
        style = Paint.Style.STROKE
        strokeJoin = Paint.Join.ROUND
        strokeWidth = 5f
    }
    private val highlightPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.argb(90, 151, 166, 178)
        style = Paint.Style.STROKE
        strokeWidth = 1.15f
    }
    private val shadePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        canvas.drawColor(Color.rgb(5, 8, 12))
        val side = 28f
        val hexW = side * 2f
        val hexH = (Math.sqrt(3.0) * side).toFloat()
        val colStep = hexW * 0.75f
        val rowStep = hexH
        val rows = (height / rowStep).toInt() + 3
        val cols = (width / colStep).toInt() + 3

        for (row in -1 until rows) {
            for (col in -1 until cols) {
                val cx = col * colStep + if (row % 2 == 0) 0f else colStep / 2f
                val cy = row * rowStep
                val path = Path().apply {
                    for (point in 0 until 6) {
                        val angle = Math.toRadians(60.0 * point)
                        val x = cx + side * Math.cos(angle).toFloat()
                        val y = cy + side * Math.sin(angle).toFloat()
                        if (point == 0) moveTo(x, y) else lineTo(x, y)
                    }
                    close()
                }
                val variation = ((row * 17 + col * 31) and 7) * 3
                val base = 25 + variation
                tilePaint.color = Color.rgb(base, base + 4, base + 8)
                canvas.drawPath(path, tilePaint)
                canvas.drawPath(path, seamPaint)
                canvas.drawPath(path, highlightPaint)
            }
        }

        // Darken the outer edges while keeping the title area clear; avoid a flat full-screen overlay.
        val radius = maxOf(width, height).toFloat() * 0.82f
        shadePaint.shader = RadialGradient(
            width / 2f,
            height / 2f,
            radius,
            intArrayOf(Color.TRANSPARENT, Color.argb(145, 0, 0, 0)),
            floatArrayOf(0.42f, 1f),
            Shader.TileMode.CLAMP
        )
        canvas.drawRect(0f, 0f, width.toFloat(), height.toFloat(), shadePaint)
    }
}
