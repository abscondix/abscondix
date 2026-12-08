# 端上 OCR（2026-09-10 转文字）：google_mlkit_text_recognition 插件的 Java 侧
# 引用全部五种 script 识别器，而 script 模型（chinese/japanese/korean/devanagari）
# 均为 compileOnly——app 只随包中文模型（text-recognition-chinese），其余三个
# script 类在运行时永不触达（Dart 侧只构造 ChineseScript）。R8 收敛期对缺失类
# dontwarn 即可（插件 README 同款指引），不打包 = 不为用不到的模型付体积。
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
# flutter_onnxruntime（P4 批2）：官方要求 keep 规则
-keep class ai.onnxruntime.** { *; }
