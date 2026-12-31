cd ~/nikxcontrol
cat > app/src/main/java/com/nikoxrat/control/LoginActivity.kt << 'EOF'
package com.nikoxrat.control

import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.text.InputType
import android.view.Gravity
import android.view.View
import android.widget.*
import androidx.appcompat.app.AppCompatActivity

class LoginActivity : AppCompatActivity() {
    private val USER = "NIKO"
    private val PASS = "NIKOZXZ22"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (getSharedPreferences("nikx", MODE_PRIVATE).getBoolean("logged", false)) {
            startActivity(Intent(this, MainActivity::class.java))
            finish()
            return
        }

        val root = FrameLayout(this).apply { setBackgroundColor(Color.parseColor("#FDF4DD")) }

        val card = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            setPadding(40, 40, 40, 40)
            background = GradientDrawable().apply {
                setColor(Color.WHITE)
                cornerRadius = 36f
                setStroke(8, Color.parseColor("#0B0B12"))
            }
            elevation = 14f
        }

        val grid = GridLayout(this).apply { columnCount = 3; rowCount = 2 }
        val cellColors = intArrayOf(0xFFF6C56B.toInt(), 0xFFF28B82.toInt(), 0xFFF6C56B.toInt(),
            0xFFF28B82.toInt(), 0xFFF6C56B.toInt(), 0xFFF28B82.toInt())
        for (i in 0 until 6) {
            val v = View(this).apply {
                setBackgroundColor(cellColors[i])
                layoutParams = GridLayout.LayoutParams().apply {
                    width = 0; height = 220
                    columnSpec = GridLayout.spec(i % 3, 1f)
                    rowSpec = GridLayout.spec(i / 3)
                    setMargins(4, 4, 4, 4)
                }
            }
            grid.addView(v)
        }
        val gridWrap = FrameLayout(this).apply {
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#FFE8A3"))
                cornerRadius = 22f
                setStroke(6, Color.parseColor("#0B0B12"))
            }
            setPadding(8, 8, 8, 8)
            addView(grid)
        }
        card.addView(gridWrap)

        card.addView(TextView(this).apply {
            text = "SELAMAT DATANG DI NIKO\nPROJECT-29"
            textSize = 18f
            setTextColor(Color.parseColor("#0B0B12"))
            setTypeface(null, Typeface.BOLD)
            gravity = Gravity.CENTER
            setPadding(0, 26, 0, 6)
        })
        card.addView(TextView(this).apply {
            text = "Masukan username dan password"
            textSize = 12f
            setTextColor(Color.parseColor("#64748B"))
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, 18)
        })

        fun mkInput(hint: String, pw: Boolean = false) = EditText(this).apply {
            this.hint = hint
            setHintTextColor(Color.parseColor("#7A7A85"))
            setTextColor(Color.parseColor("#0B0B12"))
            textSize = 14f
            setTypeface(null, Typeface.BOLD)
            setPadding(28, 24, 28, 24)
            inputType = if (pw) InputType.TYPE_CLASS_TEXT or InputType.TYPE_TEXT_VARIATION_PASSWORD
            else InputType.TYPE_CLASS_TEXT
            background = GradientDrawable().apply {
                setColor(Color.WHITE)
                cornerRadius = 22f
                setStroke(6, Color.parseColor("#0B0B12"))
            }
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT
            ).apply { setMargins(0, 8, 0, 8) }
        }

        val inUser = mkInput("Username")
        val inPass = mkInput("Password", true)
        card.addView(inUser)
        card.addView(inPass)

        val errTv = TextView(this).apply {
            setTextColor(Color.parseColor("#B91C1C"))
            textSize = 11f
            gravity = Gravity.CENTER
            setPadding(0, 6, 0, 0)
            visibility = View.GONE
        }
        card.addView(errTv)

        val btn = Button(this).apply {
            text = "MASUK"
            textSize = 15f
            setTypeface(null, Typeface.BOLD)
            setTextColor(Color.WHITE)
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#EF4444"))
                cornerRadius = 22f
                setStroke(6, Color.parseColor("#0B0B12"))
            }
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT, 130
            ).apply { setMargins(0, 18, 0, 0) }
            setOnClickListener {
                val u = inUser.text.toString().trim()
                val p = inPass.text.toString().trim()
                if (u == USER && p == PASS) {
                    getSharedPreferences("nikx", MODE_PRIVATE).edit().putBoolean("logged", true).apply()
                    startActivity(Intent(this@LoginActivity, MainActivity::class.java))
                    finish()
                } else {
                    errTv.text = "USERNAME / PASSWORD SALAH"
                    errTv.visibility = View.VISIBLE
                }
            }
        }
        card.addView(btn)

        val lp = FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT,
            FrameLayout.LayoutParams.WRAP_CONTENT
        ).apply { setMargins(48, 0, 48, 0); gravity = Gravity.CENTER }
        root.addView(card, lp)
        setContentView(root)
    }
}
EOF
