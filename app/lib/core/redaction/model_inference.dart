/// 端侧 NER 推理引擎（P4 批2，守门第 3.5 层）。
///
/// 架构：纯函数（标签映射/BIO 组装）与原生执行（ONNX 会话）分离——
/// [mapLabelToKind] VM 可测；[OnnxModelNerEngine] 只在
/// 真机可用（flutter_onnxruntime 原生库）。ask() 出网守门在启发式层后
/// 合并本层命中（并集去重，service.redact(modelHits:)）。
///
/// 模型：Wismut/nym-pii-multilingual int8（ModernBertForTokenClassification，
/// 81 标签 BIO，词表 256k，位宽 8192——实际按 [kModelMaxTokens] 截断分块，
/// 手机 CPU int8 长序列不现实，脱敏出网文本多为短段）。
library;

import 'dart:io';
import 'dart:typed_data' show Int64List;

import 'package:dart_sentencepiece_tokenizer/dart_sentencepiece_tokenizer.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';

import '../../core/config.dart';
import 'heuristic_ner.dart' show NerHit;

/// 模型输出标签表（int8/config.json id2label，81 项——与模型 SHA256 同版锁定；
/// 改模型=改 manifest=改此表，三处同源核对）
const kId2Label = <String>[
  'O', 'B-ACCOUNT_NUMBER', 'I-ACCOUNT_NUMBER', 'B-AGE', 'I-AGE', 'B-API_KEY',
  'I-API_KEY', 'B-BUILDING_NUMBER', 'I-BUILDING_NUMBER', 'B-CITY', 'I-CITY',
  'B-COMPANY_NAME', 'I-COMPANY_NAME', 'B-COUNTRY', 'I-COUNTRY',
  'B-CREDIT_DEBIT_CARD', 'I-CREDIT_DEBIT_CARD', 'B-CUSTOMER_ID',
  'I-CUSTOMER_ID', 'B-CVV', 'I-CVV', 'B-DATE', 'I-DATE', 'B-DATE_OF_BIRTH',
  'I-DATE_OF_BIRTH', 'B-DRIVERS_LICENSE', 'I-DRIVERS_LICENSE', 'B-EMAIL',
  'I-EMAIL', 'B-EMPLOYEE_ID', 'I-EMPLOYEE_ID', 'B-FAX_NUMBER', 'I-FAX_NUMBER',
  'B-GENDER', 'I-GENDER', 'B-GIVEN_NAME', 'I-GIVEN_NAME', 'B-GOVERNMENT_ID',
  'I-GOVERNMENT_ID', 'B-IBAN', 'I-IBAN', 'B-LICENSE_PLATE', 'I-LICENSE_PLATE',
  'B-MAC_ADDRESS', 'I-MAC_ADDRESS', 'B-MEDICAL_RECORD_NUMBER',
  'I-MEDICAL_RECORD_NUMBER', 'B-PASSPORT', 'I-PASSPORT', 'B-PASSWORD',
  'I-PASSWORD', 'B-PHONE', 'I-PHONE', 'B-PIN', 'I-PIN', 'B-ROUTING_NUMBER',
  'I-ROUTING_NUMBER', 'B-SECONDARY_ADDRESS', 'I-SECONDARY_ADDRESS', 'B-SSN',
  'I-SSN', 'B-STATE', 'I-STATE', 'B-STREET_ADDRESS', 'I-STREET_ADDRESS',
  'B-STREET_NAME', 'I-STREET_NAME', 'B-SURNAME', 'I-SURNAME', 'B-SWIFT_BIC',
  'I-SWIFT_BIC', 'B-TAX_ID', 'I-TAX_ID', 'B-TIME', 'I-TIME', 'B-URL',
  'I-URL', 'B-USERNAME', 'I-USERNAME', 'B-ZIP_CODE', 'I-ZIP_CODE',
];

/// 模型标签 → 守门 kind（与 rules.dart 既有占位符类别对齐；'' = 不采信）。
///
/// 排除面（防误杀纪律——误杀与漏杀同等对待）：DATE/TIME（记账提示词满篇
/// 日期，全遮会绞碎语义；日期敏感由档位语义另行处理）、URL/COMPANY_NAME/
/// AGE/GENDER/COUNTRY（我方场景高频正常词，模型跨语种泛化误杀风险大）。
/// 采信面=强身份/强联系方式/金融账户/住址细粒度——与我方三档守门语义一致。
String mapLabelToKind(String label) {
  if (label.length < 2 || label.startsWith('O')) return '';
  final e = label.substring(2);
  return switch (e) {
    'GIVEN_NAME' || 'SURNAME' => 'NAME',
    'PHONE' || 'FAX_NUMBER' => 'PHONE',
    'EMAIL' => 'EMAIL',
    'STREET_ADDRESS' || 'SECONDARY_ADDRESS' || 'STREET_NAME' ||
    'BUILDING_NUMBER' || 'CITY' || 'STATE' || 'ZIP_CODE' => 'ADDRESS',
    'CREDIT_DEBIT_CARD' || 'CVV' || 'IBAN' || 'ROUTING_NUMBER' ||
    'SWIFT_BIC' => 'BANK_CARD',
    'SSN' || 'GOVERNMENT_ID' || 'PASSPORT' || 'DRIVERS_LICENSE' ||
    'TAX_ID' || 'MEDICAL_RECORD_NUMBER' => 'ID_CARD',
    'PASSWORD' || 'API_KEY' || 'PIN' => 'SECRET',
    'USERNAME' || 'CUSTOMER_ID' || 'EMPLOYEE_ID' || 'ACCOUNT_NUMBER' =>
      'ACCOUNT',
    'LICENSE_PLATE' || 'MAC_ADDRESS' => 'NUMBER',
    _ => '', // DATE/TIME/URL/COMPANY_NAME/AGE/GENDER/COUNTRY 及未知 → 不采信
  };
}


/// 引擎接口（验收器与测试以假实现注入；VM 测试不触原生库）
abstract class ModelNerEngine {
  Future<List<NerHit>> detect(String text);
  void dispose();
}

/// 真机实现：tokenizer（HF tokenizer.json）+ ORT int8 会话。
class OnnxModelNerEngine implements ModelNerEngine {
  OnnxModelNerEngine._(this._tok, this._session);

  final SentencePieceTokenizer _tok;
  final OrtSession _session;

  /// 文件齐则加载（12MB tokenizer 解析 + 375MB 会话 mmap——设备一次）。
  static Future<OnnxModelNerEngine?> create(Directory modelDir) async {
    final onnx = File('${modelDir.path}/model_int8.onnx');
    final tokJson = File('${modelDir.path}/tokenizer.json');
    if (!onnx.existsSync() || !tokJson.existsSync()) return null;
    final tok = await TokenizerJsonLoader.fromJsonFile(tokJson.path);
    final ort = OnnxRuntime();
    final session =
        await ort.createSession(onnx.path, options: OrtSessionOptions());
    return OnnxModelNerEngine._(tok, session);
  }

  @override
  Future<List<NerHit>> detect(String text) async {
    if (text.isEmpty) return const [];
    // 分块（[kModelMaxTokens] 截断；换行优先切——账单/病历快照天然分行）
    final hits = <NerHit>[];
    final maxLen = modelMaxTokens();
    var base = 0;
    for (final chunk in _splitChunks(text, maxLen)) {
      final enc = _tok.encode(chunk, addSpecialTokens: true);
      if (enc.length == 0) continue;
      final ids = enc.ids.toList();
      final mask = enc.attentionMask.toList();
      final inputs = <String, OrtValue>{
        'input_ids': await OrtValue.fromList(
            Int64List.fromList(ids), [1, ids.length]),
        'attention_mask': await OrtValue.fromList(
            Int64List.fromList(mask), [1, mask.length]),
      };
      final outputs = await _session.run(inputs);
      // logits [1, seq, 81]：asList 两维解包（num 动态类型显式比较）
      final raw = await outputs.values.first.asList();
      final seqRows = raw[0] as List<dynamic>;
      // argmax → 每标签签
      final labels = <String>[];
      for (final r in seqRows) {
        final row = r as List<dynamic>;
        var best = 0;
        for (var i = 1; i < row.length; i++) {
          if ((row[i] as num) > (row[best] as num)) best = i;
        }
        labels.add(best < kId2Label.length ? kId2Label[best] : 'O');
      }
      // span 定位（2026-09-19 真机实锚修复）：分词器偏移坐标在中文上错位
      // （拉丁实体恰对、中文 +1~2 漂移，王/张等字被 (0,0) 偏移误跳）——
      // 不再信任 offsets，改「实体 run 的 token 解码面文 + 原文单调搜索锚定」；
      // 子实体碎片（北京市/海淀区/中关村大街/27号）同 kind 邻接合并。
      hits.addAll(_runsToSpans(labels, ids, enc.offsets, text, base));
      base += chunk.length;
    }
    return hits;
  }

  /// 标签序列 → 实体 run → 解码面文搜索锚定 → 邻接同 kind 合并。
  /// [offsets] 仅作搜索起点提示（可全错）；[base]=块在全文中的起点。
  List<NerHit> _runsToSpans(List<String> labels, List<int> ids,
      List<(int, int)> offsets, String text, int base) {
    final runs = <(String kind, List<int> runIds, int hint)>[];
    var curKind = '';
    var curIds = <int>[];
    var curHint = 0;
    void flush() {
      if (curKind.isNotEmpty && curIds.isNotEmpty) {
        runs.add((curKind, curIds, curHint));
      }
      curKind = '';
      curIds = <int>[];
      curHint = 0;
    }

    for (var i = 0; i < labels.length; i++) {
      final lab = labels[i];
      final (os, oe) = offsets[i];
      if (os == oe && os == 0) {
        // 特殊 token（bos/eos/pad）——ids 也跳过（防止面文混入控制符）
        continue;
      }
      if (lab.startsWith('B-')) {
        flush();
        final kind = mapLabelToKind(lab);
        if (kind.isNotEmpty) {
          curKind = kind;
          curIds = [ids[i]];
          curHint = base + os;
        }
      } else if (lab.startsWith('I-') && curKind.isNotEmpty) {
        if (mapLabelToKind(lab) == curKind) {
          curIds.add(ids[i]);
        } else {
          flush();
        }
      } else {
        flush();
      }
    }
    flush();

    // 面文搜索锚定：decode(runIds) 得实体原文（SentencePiece 无损）；在全文
    // 从上一命中后单调前搜（提示位附近优先，失败全局兜底）
    final spans = <NerHit>[];
    var searchFrom = 0;
    for (final (kind, runIds, hint) in runs) {
      var surface = _tok.decode(runIds, skipSpecialTokens: true).trim();
      if (surface.isEmpty) continue;
      var idx = _indexOfFrom(
          text: text, needle: surface, from: searchFrom, hint: hint);
      if (idx < 0) continue; // 解码面文与原文不符（罕见：unk 形变）→ 弃该段
      spans.add(NerHit(idx, idx + surface.length, kind));
      searchFrom = idx + surface.length;
    }

    // 邻接同 kind 合并（子实体碎片拼整段：北京市+海淀区+中关村大街+27号；
    // 姓/名碎片；跨 ≤1 空白间隙）
    final merged = <NerHit>[];
    for (final s in spans) {
      final last = merged.isEmpty ? null : merged.last;
      if (last != null &&
          last.kind == s.kind &&
          s.start - last.end <= 1 &&
          s.end > last.end) {
        merged[merged.length - 1] = NerHit(last.start, s.end, last.kind);
      } else {
        merged.add(s);
      }
    }
    return merged;
  }

  /// 单调搜索：提示位附近 ±窗先试，失败从 from 起全局。
  /// 审查 CR-B8-013：hint 命中若早于 from（上一 span 已消费）→ 回落
  /// `indexOf(needle, from)`，保证 searchFrom 单调不回退（宁弃该段不锚错）。
  int _indexOfFrom(
      {required String text, required String needle, required int from, required int hint}) {
    final low = (hint - 8).clamp(0, text.length);
    final i = text.indexOf(needle, low);
    if (i >= from) return i;
    return text.indexOf(needle, from);
  }

  List<String> _splitChunks(String text, int maxTokens) {
    // 粗切：token≈字符的 1~1.5 倍（中文一字一 token 上界）——按行累积，
    // 行内超限再硬切。仅防超长；短提示词（常态）单块直过。
    final approxChars = maxTokens;
    final lines = text.split('\n');
    final chunks = <String>[];
    final buf = StringBuffer();
    for (final line in lines) {
      if (buf.length + line.length + 1 > approxChars && buf.isNotEmpty) {
        chunks.add(buf.toString());
        buf.clear();
      }
      if (line.length > approxChars) {
        for (var i = 0; i < line.length; i += approxChars) {
          chunks.add(line.substring(i, i + approxChars > line.length
              ? line.length
              : i + approxChars));
        }
      } else {
        if (buf.isNotEmpty) buf.write('\n');
        buf.write(line);
      }
    }
    if (buf.isNotEmpty) chunks.add(buf.toString());
    return chunks;
  }

  @override
  void dispose() {
    _session.close();
  }
}
