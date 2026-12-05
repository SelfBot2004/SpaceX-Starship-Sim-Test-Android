package com.selfbot.starshipflightsimulator

import android.app.Activity
import android.app.AlertDialog
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.Typeface
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import android.graphics.drawable.GradientDrawable

class MainActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.statusBarColor = Color.rgb(8, 13, 19)
        window.navigationBarColor = Color.rgb(8, 13, 19)
        setContentView(buildTitleScreen())
    }

    private fun buildTitleScreen(): View {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(dp(28), dp(18), dp(28), dp(18))
            background = GradientDrawable(
                GradientDrawable.Orientation.TL_BR,
                intArrayOf(Color.rgb(8, 13, 19), Color.rgb(15, 25, 36), Color.rgb(8, 13, 19))
            )
        }

        val content = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            gravity = Gravity.CENTER
        }
        val mark = BrandMarkView(this)
        content.addView(mark, LinearLayout.LayoutParams(dp(190), dp(250)))

        val textColumn = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_VERTICAL
            setPadding(dp(28), 0, 0, 0)
        }
        textColumn.addView(label("STARSHIP", 17f, Color.rgb(242, 140, 40), true))
        textColumn.addView(label("FLIGHT SIMULATOR", 34f, Color.WHITE, true))
        textColumn.addView(label("SANDBOX FLIGHT PROGRAMME", 12f, Color.rgb(154, 168, 181), true).apply {
            letterSpacing = 0.16f
            setPadding(0, dp(8), 0, dp(18))
        })
        val status = label("V1.0.0  /  TITLE SCREEN BUILD", 11f, Color.rgb(242, 140, 40), true)
        status.setPadding(dp(12), dp(8), dp(12), dp(8))
        status.background = rounded(Color.rgb(38, 35, 30), 8)
        textColumn.addView(status)

        val launchButton = Button(this).apply {
            text = "FLIGHT SYSTEMS  ·  COMING SOON"
            isAllCaps = false
            isEnabled = false
            alpha = 0.72f
            setTextColor(Color.WHITE)
            setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.rgb(75, 83, 91)))
        }
        textColumn.addView(launchButton, LinearLayout.LayoutParams(dp(310), dp(54)).apply {
            topMargin = dp(22)
        })

        val creditsButton = Button(this).apply {
            text = "Credits & licences"
            isAllCaps = false
            setTextColor(Color.rgb(242, 140, 40))
            setBackgroundTintList(android.content.res.ColorStateList.valueOf(Color.TRANSPARENT))
            setOnClickListener { showCredits() }
        }
        textColumn.addView(creditsButton, LinearLayout.LayoutParams(dp(310), dp(48)))

        content.addView(textColumn, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
        root.addView(content, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f
        ))

        val footer = label("UNOFFICIAL FAN PROJECT  •  ANDROID EDITION", 10f, Color.rgb(113, 128, 141), true)
        footer.gravity = Gravity.CENTER
        footer.letterSpacing = 0.12f
        root.addView(footer, LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, dp(30)
        ))
        return root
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
        setStroke(dp(1), Color.rgb(92, 76, 57))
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
}

private class BrandMarkView(context: android.content.Context) : View(context) {
    private val orange = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.rgb(242, 140, 40); style = Paint.Style.STROKE; strokeWidth = 4f
    }
    private val white = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.rgb(235, 241, 246); style = Paint.Style.STROKE; strokeWidth = 2.5f
    }
    private val grid = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.argb(35, 180, 200, 220); strokeWidth = 1f
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val cx = width / 2f
        val cy = height / 2f
        val scale = minOf(width / 190f, height / 250f)
        canvas.save()
        canvas.translate(cx, cy)
        canvas.scale(scale, scale)
        for (i in -3..3) {
            canvas.drawLine(-86f, i * 28f, 86f, i * 28f, grid)
            canvas.drawLine(i * 28f, -112f, i * 28f, 112f, grid)
        }
        canvas.drawCircle(0f, 0f, 88f, grid)
        val ship = Path().apply {
            moveTo(0f, -105f); cubicTo(-26f, -70f, -25f, -8f, -22f, 43f)
            lineTo(-42f, 73f); lineTo(-17f, 65f); lineTo(0f, 94f)
            lineTo(17f, 65f); lineTo(42f, 73f); lineTo(22f, 43f)
            cubicTo(25f, -8f, 26f, -70f, 0f, -105f); close()
        }
        orange.style = Paint.Style.FILL
        canvas.drawPath(ship, orange)
        val window = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.rgb(14, 24, 34); style = Paint.Style.FILL }
        canvas.drawOval(-8f, -40f, 8f, -16f, window)
        canvas.drawLine(-16f, 54f, -30f, 78f, white)
        canvas.drawLine(16f, 54f, 30f, 78f, white)
        canvas.restore()
    }
}
