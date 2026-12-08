/// OCR 平台工厂——IO 平台（Android：ML Kit 中文 v2 端上识别）。
///
/// - 仅 Android 启用（`Platform.isAndroid` 门控）；Windows 桌面/测试 VM 落到
///   supported=false，**永不触 ML Kit 平台通道**（VM 测试安全）。
/// - 照片在端上是 FEK 密文，识别前已由调用方解密为内存字节；审查 CR-B4-010
///   后**常规路径零明文落盘**：image 包解码 + bakeOrientation 烘平方向 →
///   RGBA 内存 bitmap 直喂 ML Kit（InputImage.fromBitmap）。仅当 image 包
///   解不开（罕见 HEIC 变体）才退回文件通道写应用缓存临时文件（用后即删）。
/// - 初始化失败/异常一律返回 null 不抛（S1 契约：轻提示不阻断）。
///
/// 两条真机反馈修复（2026-09-10，密集多列表格识别质量）：
/// 1. **表格行重组**：`RecognizedText.text` 按块拼接会串行/错位（列被拆散重排）
///   → 按 boundingBox 聚类：同一水平线的行拼一条（簇内按 x 序），恢复行结构。
/// 2. **条带识别**：整页 4000px 级原图被 ML Kit 内部降采样 ~3 倍 → 小字列丢失
///   → 长边超阈值时切横条带（全宽竖切、相邻重叠防边界行丢、每条带负责区去重），
///   条带长边压到 config 上限再识别，行框坐标换算回整图系后统一重组。
library;

import 'dart:io' show Platform;
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:image/image.dart' as img;

import '../../../core/config.dart';
import 'text_recognizer.dart';

/// 行重组输入行（与 ML Kit 类型解耦，纯函数可单测）。
class OcrRowLine {
  final String text;

  /// 行框中心 y（聚类键；条带路径已换算到整图缩放坐标系）
  final double y;

  /// 行框左缘 x（簇内排序键）
  final double x;

  /// 行框高（推典型行高→聚类容差）
  final double h;
  const OcrRowLine(this.text, this.y, this.x, this.h);
}

/// 表格行重组（修复①：串行/列打散）：
/// 按行框中心 y 贪心聚类（相邻 y 差 ≤ 中位行高×0.6 视为同一文本行），
/// 簇内按 x 左缘排序以列间双空格拼接，簇间换行。
String layoutRowsForTable(List<OcrRowLine> input) {
  final rows = input.where((r) => r.text.trim().isNotEmpty).toList()
    ..sort((a, b) => a.y.compareTo(b.y));
  if (rows.isEmpty) return '';
  if (rows.length == 1) return rows.first.text.trim();
  final hs = rows.map((r) => r.h).toList()..sort();
  var tol = hs[hs.length ~/ 2] * 0.6; // 中位行高更抗异常框
  if (tol <= 0) tol = 1.0; // 全零高框兜底：y 完全相等才同簇
  final clusters = <List<OcrRowLine>>[
    [rows.first]
  ];
  for (final r in rows.skip(1)) {
    if ((r.y - clusters.last.last.y).abs() <= tol) {
      clusters.last.add(r);
    } else {
      clusters.add([r]);
    }
  }
  return clusters.map((c) {
    c.sort((a, b) => a.x.compareTo(b.x));
    return c.map((r) => r.text.trim()).join('  ');
  }).join('\n');
}

/// 条带切分计划的一段的四个 y 边界（纯函数可单测，不依赖 image 包）。
class OcrStrip {
  /// 条带裁剪区间 [top, bottom)
  final int top, bottom;

  /// 负责区间 [ownTop, ownBottom)：重叠区按半分归邻段，行中心落此区间才采纳
  /// （同一边界行会在相邻两段各识别一次，负责区去重防重复拼接）。
  final int ownTop, ownBottom;
  const OcrStrip(this.top, this.bottom, this.ownTop, this.ownBottom);

  @override
  bool operator ==(Object other) =>
      other is OcrStrip &&
      other.top == top &&
      other.bottom == bottom &&
      other.ownTop == ownTop &&
      other.ownBottom == ownBottom;

  @override
  int get hashCode => Object.hash(top, bottom, ownTop, ownBottom);
}

/// 条带切分计划（修复②入口）：给缩放后图高与条带几何，返回切分序列。
/// 首段 ownTop=0、末段 ownBottom=height（页缘行不丢）。
List<OcrStrip> ocrStripPlan(int height,
    {required int stripH, required int step}) {
  assert(stripH > 0 && step > 0 && step <= stripH, '条带几何参数非法');
  final out = <OcrStrip>[];
  final overlap = stripH - step;
  var top = 0;
  while (true) {
    final bottom = math.min(top + stripH, height);
    final ownTop = top == 0 ? 0 : top + overlap ~/ 2;
    final ownBottom = bottom >= height ? height : bottom - overlap ~/ 2;
    out.add(OcrStrip(top, bottom, ownTop, ownBottom));
    if (bottom >= height) break;
    top += step;
  }
  return out;
}

class IoTextRecognizer extends TextRecognizer {
  /// 端上 OCR 通道（2026-10-19 A 方案）：Android=原生 MLKit（OcrPlugin，
  /// RGBA 内存直传）；iOS=Apple Vision。Flutter 插件 google_mlkit_* 退役
  /// （MLKit 无 iOS 模拟器 slice=模拟器构建死结的根因）。失败回 null 不抛。
  static const _channel = MethodChannel('abscondix/ocr');

  @override
  void close() {} // 原生侧生命周期随引擎插件（无需显式释放）

  @override
  bool get supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  @override
  Future<String?> recognize(Uint8List imageBytes) async {
    if (!supported) return null;
    // iOS：Vision 通道（大图由系统处理；无条带/行重组重复实现）
    if (Platform.isIOS) {
      try {
        return await _channel
            .invokeMethod<String>('recognize', {'bytes': imageBytes});
      } catch (_) {
        return null;
      }
    }
    // Android：条带/行重组保留在 Dart（契约同旧 MLKit 路径）
    try {
      final img.Image decoded;
      try {
        decoded = img.bakeOrientation(img.decodeImage(imageBytes)!);
      } catch (_) {
        return null; // 解码失败（罕见 HEIC 变体）——Android 侧无系统兜底
      }
      final longEdge = math.max(decoded.width, decoded.height);
      if (longEdge <= ocrStripThresholdPx()) {
        return await _recognizeWholeBitmap(decoded);
      }
      return await _recognizeStripsBitmap(decoded);
    } catch (_) {
      return null; // 平台异常：不抛
    }
  }

  /// 内存 RGBA 直传原生通道（零明文落盘；方向已由 bakeOrientation 烘平）。
  Future<List<OcrRowLine>?> _recognizeRgba(img.Image im) async {
    try {
      final rows = await _channel.invokeMethod<List<dynamic>>('recognizeRgba', {
        'bytes': im.getBytes(order: img.ChannelOrder.rgba),
        'width': im.width,
        'height': im.height,
      });
      if (rows == null) return null;
      return [
        for (final r in rows)
          OcrRowLine(
            ((r as Map)['text'] as String?) ?? '',
            ((r)['y'] as num).toDouble(),
            ((r)['x'] as num).toDouble(),
            ((r)['h'] as num).toDouble(),
          )
      ];
    } catch (_) {
      return null;
    }
  }

  /// 整图识别（小图主路径）。
  Future<String?> _recognizeWholeBitmap(img.Image im) async {
    final rows = await _recognizeRgba(im);
    return rows == null ? null : layoutRowsForTable(rows);
  }

  /// 条带识别（修复②主路径）：整图缩放 → 横条带 → 各自识别 → 负责区过滤
  /// → 坐标换算回整图缩放系 → 统一行重组。单条带失败跳过。
  Future<String?> _recognizeStripsBitmap(img.Image src) async {
    final maxEdge = ocrStripMaxEdgePx();
    final scale = math.min(1.0, maxEdge / src.width);
    final whole = scale < 1.0
        ? img.copyResize(src,
            width: (src.width * scale).round(),
            height: (src.height * scale).round())
        : src;
    final stripH = maxEdge;
    final step = (stripH * (1 - ocrStripOverlapRatio())).round();
    final rows = <OcrRowLine>[];
    for (final s in ocrStripPlan(whole.height, stripH: stripH, step: step)) {
      try {
        final strip = img.copyCrop(whole,
            x: 0, y: s.top, width: whole.width, height: s.bottom - s.top);
        final got = await _recognizeRgba(strip);
        if (got != null) {
          rows.addAll(got
              .map((r) => OcrRowLine(r.text, r.y + s.top, r.x, r.h))
              .where((r) => r.y >= s.ownTop && r.y < s.ownBottom));
        }
      } catch (_) {
        continue; // 单条带失败跳过：丢一段不毁整页
      }
    }
    return layoutRowsForTable(rows);
  }
}

TextRecognizer createTextRecognizer() => IoTextRecognizer();
