#!/bin/bash
set -e
cd ~/nikxcontrol

python3 - << 'PY'
p = 'app/src/main/java/com/nikoxrat/control/MainActivity.kt'
s = open(p).read()
old = '''    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 777 && resultCode == RESULT_OK && data?.data != null) {
            try {
                val stream = contentResolver.openInputStream(data.data!!)
                val bytes = stream?.readBytes() ?: return
                pickedIconB64 = android.util.Base64.encodeToString(bytes, android.util.Base64.NO_WRAP)
                Toast.makeText(this, "Ikon dipilih (${bytes.size/1024} KB)", Toast.LENGTH_SHORT).show()
            } catch (e: Exception) { toast("gagal baca gambar: ${e.message}") }
        }
    }'''
new = '''    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == 777 && resultCode == RESULT_OK && data?.data != null) {
            try {
                val src = android.graphics.BitmapFactory.decodeStream(contentResolver.openInputStream(data.data!!))
                val bmp = android.graphics.Bitmap.createScaledBitmap(src, 256, 256, true)
                val baos = java.io.ByteArrayOutputStream()
                bmp.compress(android.graphics.Bitmap.CompressFormat.JPEG, 80, baos)
                val bytes = baos.toByteArray()
                pickedIconB64 = android.util.Base64.encodeToString(bytes, android.util.Base64.NO_WRAP)
                Toast.makeText(this, "Ikon dipilih (${bytes.size/1024} KB)", Toast.LENGTH_SHORT).show()
            } catch (e: Exception) { toast("gagal baca gambar: ${e.message}") }
        }
    }'''
if old not in s:
    print("FAIL: blok onActivityResult lama gak ketemu")
    exit(1)
open(p, 'w').write(s.replace(old, new))
print("OK: MainActivity.kt updated")
PY
