package com.nikoxrat.control

import android.content.Intent
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.os.BatteryManager
import android.os.Build
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.*
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {
    private var torchOn = false
    private var overlayView: View? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        buildUi()
    }

    private fun buildUi() {
        val scroll = ScrollView(this).apply { setBackgroundColor(Color.parseColor("#FDF4DD")) }
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(36, 60, 36, 60)
        }

        root.addView(TextView(this).apply {
            text = "[ LAB DASHBOARD ]\nNikoOffiaciall SR ||"
            textSize = 17f
            setTextColor(Color.parseColor("#0B0B12"))
            setTypeface(null, Typeface.BOLD)
        })

        // status device
        val bm = getSystemService(BATTERY_SERVICE) as BatteryManager
        val bat = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        val status = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(22, 22, 22, 22)
            background = GradientDrawable().apply {
                setColor(Color.WHITE)
                cornerRadius = 22f
                setStroke(5, Color.parseColor("#0B0B12"))
            }
            layoutParams = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply { setMargins(0, 20, 0, 20) }
        }
        status.addView(TextView(this).apply {
            text = "${Build.MANUFACTURER} ${Build.MODEL}"
            textSize = 14f; setTextColor(Color.parseColor("#0B0B12")); setTypeface(null, Typeface.BOLD)
        })
        status.addView(TextView(this).apply {
            text = "BATERAI $bat%"
            textSize = 12f; setTextColor(Color.parseColor("#0B0B12"))
        })
        root.addView(status)

        root.addView(TextView(this).apply {
            text = "PILIH MENU"
            textSize = 12f; setTextColor(Color.parseColor("#64748B")); setTypeface(null, Typeface.BOLD)
            setPadding(0, 0, 0, 12)
        })

        // grid 2 kolom
        val grid = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
        }
        val row1 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        row1.addView(btnTile("SENTER", "⚡", "#FFC93C") { toggleTorch() }, 1)
        row1.addView(btnTile("LOCK LAYAR", "🔒", "#FF8AA8") { showLockOverlay() }, 1)
        grid.addView(row1)

        val row2 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        row2.addView(btnTile("LOCK APP", "⊞", "#7FB8FF") { showLockOverlay(true) }, 1)
        row2.addView(btnTile("CAMERA", "📷", "#FFA43C") { openCamera() }, 1)
        grid.addView(row2)

        val row3 = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        row3.addView(btnTile("LOCK V2 (HTML)", "</>", "#4CE0B3") { showLockOverlay() }, 1)
        row3.addView(btnTile("STATUS", "ℹ", "#B8B8C8") { toast("Torch: ${if (torchOn) "ON" else "OFF"}") }, 1)
        grid.addView(row3)

        root.addView(grid)
        scroll.addView(root)
        setContentView(scroll)
    }

    private fun btnTile(label: String, ico: String, color: String, onClick: () -> Unit): View {
        val tile = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(18, 24, 18, 24)
            background = GradientDrawable().apply {
                setColor(Color.parseColor(color))
                cornerRadius = 18f
                setStroke(5, Color.parseColor("#0B0B12"))
            }
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply { setMargins(6, 6, 6, 6) }
            setOnClickListener { onClick() }
        }
        tile.addView(TextView(this).apply {
            text = ico; textSize = 22f; gravity = Gravity.CENTER; setTextColor(Color.parseColor("#0B0B12"))
        })
        tile.addView(TextView(this).apply {
            text = label; textSize = 12f; setTypeface(null, Typeface.BOLD); setTextColor(Color.parseColor("#0B0B12")); gravity = Gravity.CENTER
        })
        return tile
    }

    private fun toggleTorch() {
        try {
            val cam = getSystemService(CAMERA_SERVICE) as CameraManager
            val id = cam.cameraIdList.firstOrNull {
                cam.getCameraCharacteristics(it).get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            } ?: run { toast("gak ada flash"); return }
            torchOn = !torchOn
            cam.setTorchMode(id, torchOn)
            toast("Senter: ${if (torchOn) "ON" else "OFF"}")
        } catch (e: Exception) { toast("err: ${e.message}") }
    }

    private fun showLockOverlay(kiosk: Boolean = false) {
        if (overlayView != null) return
        val wm = getSystemService(WINDOW_SERVICE) as android.view.WindowManager
        val ll = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setBackgroundColor(Color.parseColor("#0B0B12"))
            setPadding(40, 60, 40, 60)
        }
        ll.addView(TextView(this).apply {
            text = "LAYAR TERKUNCI"
            textSize = 22f; setTextColor(Color.WHITE); setTypeface(null, Typeface.BOLD)
        })
        ll.addView(TextView(this).apply {
            text = "Ini overlay lokal di HP kamu sendiri."
            textSize = 12f; setTextColor(Color.parseColor("#AAB2C0")); setPadding(0, 12, 0, 24)
        })
        ll.addView(Button(this).apply {
            text = "UNLOCK"
            setOnClickListener { hideLockOverlay() }
        })
        val lp = android.view.WindowManager.LayoutParams(
            android.view.WindowManager.LayoutParams.MATCH_PARENT,
            android.view.WindowManager.LayoutParams.MATCH_PARENT,
            if (Build.VERSION.SDK_INT >= 26) android.view.WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            else android.view.WindowManager.LayoutParams.TYPE_PHONE,
            android.view.WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            android.graphics.PixelFormat.TRANSLUCENT
        )
        wm.addView(ll, lp)
        overlayView = ll
    }

    private fun hideLockOverlay() {
        overlayView?.let { (getSystemService(WINDOW_SERVICE) as android.view.WindowManager).removeView(it) }
        overlayView = null
    }

    private fun openCamera() {
        val i = Intent(android.provider.MediaStore.ACTION_IMAGE_CAPTURE)
        if (i.resolveActivity(packageManager) != null) startActivity(i) else toast("kamera gak ada")
    }

    private fun toast(m: String) { Toast.makeText(this, m, Toast.LENGTH_SHORT).show() }

    override fun onDestroy() {
        super.onDestroy()
        hideLockOverlay()
    }
}
