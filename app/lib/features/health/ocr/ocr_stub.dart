/// OCR 平台工厂——web/desktop 桩（由 text_recognizer.dart 条件 import 选中）。
///
/// 转文字仅 Android 启用（ML Kit 端上）；web/desktop 一律 supported=false，
/// UI 不渲染入口（l10n.ocrNotSupported 仅防御性兜底）。
library;

import 'dart:typed_data';

import 'text_recognizer.dart';

class StubTextRecognizer extends TextRecognizer {
  @override
  bool get supported => false;

  @override
  Future<String?> recognize(Uint8List imageBytes) async => null;
}

TextRecognizer createTextRecognizer() => StubTextRecognizer();
