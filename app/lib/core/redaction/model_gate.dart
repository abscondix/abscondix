/// 守门第 3.5 层编排（P4 批2）：端侧模型就绪 + 验收四关通过 → ask() 出网
/// 管线附加模型命中。任何失败静默降级（回落启发式——增强层绝不阻断主流程）。
library;

import 'dart:io' show Directory, Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path_provider/path_provider.dart';

import 'heuristic_ner.dart' show NerHit;
import 'model_inference.dart';

/// 验收标记（meta：'1'=四关已过；删模型/重下时清除）
const kMetaModelAccepted = 'model_acceptance_ok';

/// 平台门（Web/桌面不支持端侧推理——设计稿：ORT-WASM 复杂度后置）
bool get modelGateSupported => !kIsWeb && Platform.isAndroid;

class ModelGate {
  static ModelNerEngine? _engine;

  static Future<Directory> modelDir() async {
    final base = await getApplicationSupportDirectory();
    return Directory('${base.path}${Platform.pathSeparator}models');
  }

  /// ask() 管线调用：不可用/未验收/引擎故障 → 空表（降级不阻断）
  static Future<List<NerHit>> hits(
      Future<String?> Function(String) getMeta, String text) async {
    if (!modelGateSupported || text.isEmpty) return const [];
    try {
      if (await getMeta(kMetaModelAccepted) != '1') return const [];
      _engine ??= await OnnxModelNerEngine.create(await modelDir());
      final e = _engine;
      if (e == null) return const [];
      return await e.detect(text);
    } catch (_) {
      return const []; // 增强层故障不阻断出网（回落启发式）
    }
  }

  /// 删除模型/重下时：弃引擎 + 验收标记由调用方清 meta
  static void reset() {
    _engine?.dispose();
    _engine = null;
  }
}
