package com.abscondix.app

import android.graphics.Bitmap
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * 端上 OCR 通道（2026-10-19 A 方案：Flutter 插件 google_mlkit_text_recognition
 * 退役，直用 Android MLKit standalone SDK——iOS 端已改 Apple Vision；插件包
 * 因 MLKit 缺 iOS 模拟器 slice 整体移出 pubspec）。
 *
 * 合规：健康数据不出设备——输入为调用方已解密 RGBA 内存字节，识别全端上、
 * 零明文落盘（RGBA→ARGB Bitmap 纯内存，2026-09-10 OCR 批纪律延续）。
 *
 * 契约：recognizeRgba(bytes: ByteArray[RGBA], width, height) -> List<Map>
 * （每行 {text, x, y, h}——行框中心 y/左缘 x/行高；表格行重组与条带拼接
 * 仍在 Dart 侧 layoutRowsForTable/ocrStripPlan）。
 */
class OcrPlugin : FlutterPlugin, MethodChannel.MethodCallHandler {
    private var channel: MethodChannel? = null
    private val recognizer by lazy {
        TextRecognition.getClient(ChineseTextRecognizerOptions.Builder().build())
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(binding.binaryMessenger, "abscondix/ocr").also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        recognizer.close()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "recognizeRgba") {
            result.notImplemented()
            return
        }
        val bytes = call.argument<ByteArray>("bytes")
        val width = call.argument<Int>("width") ?: 0
        val height = call.argument<Int>("height") ?: 0
        if (bytes == null || width <= 0 || height <= 0 ||
            bytes.size < width * height * 4
        ) {
            result.error("bad_args", "RGBA bytes/width/height required", null)
            return
        }
        try {
            val pixels = IntArray(width * height)
            var i = 0
            for (p in 0 until width * height) {
                val r = bytes[i].toInt() and 0xFF
                val g = bytes[i + 1].toInt() and 0xFF
                val b = bytes[i + 2].toInt() and 0xFF
                val a = bytes[i + 3].toInt() and 0xFF
                pixels[p] = (a shl 24) or (r shl 16) or (g shl 8) or b
                i += 4
            }
            val bitmap = Bitmap.createBitmap(pixels, width, height, Bitmap.Config.ARGB_8888)
            val image = InputImage.fromBitmap(bitmap, 0)
            recognizer.process(image)
                .addOnSuccessListener { text ->
                    val rows = ArrayList<Map<String, Any>>()
                    for (block in text.textBlocks) {
                        for (line in block.lines) {
                            val box = line.boundingBox ?: continue
                            rows.add(
                                mapOf(
                                    "text" to line.text,
                                    "x" to box.left.toDouble(),
                                    "y" to box.centerY().toDouble(),
                                    "h" to box.height().toDouble()
                                )
                            )
                        }
                    }
                    bitmap.recycle()
                    result.success(rows)
                }
                .addOnFailureListener { e ->
                    bitmap.recycle()
                    result.error("ocr_failed", e.message, null)
                }
        } catch (e: Exception) {
            result.error("ocr_failed", e.message, null)
        }
    }
}
