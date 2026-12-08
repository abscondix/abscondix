/// P4 批2 纯函数面：BIO 组装 / 标签映射 / 守门 3.5 合并 / 验收四关逻辑
/// （假引擎注入——VM 测试不触 ONNX 原生库，真机 int8 实测归验收四关本体）。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/redaction/heuristic_ner.dart' show NerHit;
import 'package:abscondix/core/redaction/mapper.dart';
import 'package:abscondix/core/redaction/model_acceptance.dart';
import 'package:abscondix/core/redaction/model_inference.dart';
import 'package:abscondix/core/redaction/service.dart';

void main() {
  group('标签映射（防误杀纪律：排除面不采信）', () {
    test('采信面映射到既有占位符类别', () {
      expect(mapLabelToKind('B-PHONE'), 'PHONE');
      expect(mapLabelToKind('I-PHONE'), 'PHONE');
      expect(mapLabelToKind('B-GIVEN_NAME'), 'NAME');
      expect(mapLabelToKind('B-SURNAME'), 'NAME');
      expect(mapLabelToKind('B-EMAIL'), 'EMAIL');
      expect(mapLabelToKind('B-STREET_ADDRESS'), 'ADDRESS');
      expect(mapLabelToKind('B-SSN'), 'ID_CARD');
      expect(mapLabelToKind('B-CREDIT_DEBIT_CARD'), 'BANK_CARD');
      expect(mapLabelToKind('B-PASSWORD'), 'SECRET');
      expect(mapLabelToKind('B-USERNAME'), 'ACCOUNT');
    });
    test('排除面（日期/时间/URL/公司/年龄/性别/国家）与 O → 空串不采信', () {
      for (final l in [
        'O', 'B-DATE', 'I-DATE', 'B-TIME', 'B-URL', 'B-COMPANY_NAME',
        'B-AGE', 'B-GENDER', 'B-COUNTRY', 'I-COUNTRY',
      ]) {
        expect(mapLabelToKind(l), '', reason: l);
      }
    });
  });


  group('守门第 3.5 层合并（service.redact modelHits）', () {
    test('模型命中进占位符且可还原（对齐关语义）', () {
      const text = '转给王小明 2000 元';
      // 启发式无线索裸名是盲区——模型层补位（王(3,4)? 实际：'王小明' 在 2..5）
      const hits = [NerHit(2, 5, 'NAME')];
      final mapper = TokenMapper();
      final r = RedactionService.redact(text, mapper, modelHits: hits);
      expect(r.counts['NAME'], 1);
      expect(r.text.contains('王小明'), isFalse);
      expect(RedactionService.restore(r.text, mapper), text);
    });
    test('宽松档（min）模型层同关——免打搅只留强规则', () {
      const hits = [NerHit(2, 5, 'NAME')];
      final r = RedactionService.redact('转给王小明 2000 元', TokenMapper(),
          level: RedactionService.kLevelMin, modelHits: hits);
      expect(r.text.contains('王小明'), isTrue);
    });
    test('与规则层重叠时长跨度优先（规则身份证长于模型名）', () {
      const text = '身份证 110101199003078515 一张';
      const modelHits = [NerHit(4, 12, 'ID_CARD')]; // 模型截短了
      final r = RedactionService.redact(text, TokenMapper(),
          modelHits: modelHits);
      // 规则层 ID_CARD 全段 18 位优先占位，模型短 span 被合并掉
      expect(r.counts['ID_CARD'], 1);
      expect(r.text.contains('11010119900307'), isFalse);
    });
  });

  group('验收四关逻辑（假引擎注入）', () {
    test('全对引擎 → 四关过；半瞎引擎 → 不过且细节可读', () async {
      // 假引擎：查全用例全命中期望实体、查准用例零命中、时延 0
      final good = _FakeEngine((text) {
        for (final (t, e) in kRecallCases) {
          if (t == text) {
            final i = text.indexOf(e);
            return [NerHit(i, i + e.length, 'NAME')];
          }
        }
        return const [];
      });
      final ok = await runAcceptance(good);
      expect(ok.pass, isTrue, reason: ok.details.join('; '));
      expect(ok.recallPct, 100);
      expect(ok.falsePositives, 0);
      expect(ok.roundtripOk, isTrue);

      // 瞎引擎：全漏 → 查全关败
      final blind = _FakeEngine((_) => const []);
      final bad = await runAcceptance(blind);
      expect(bad.pass, isFalse);
      expect(bad.recallPct, 0);
    });
  });
}

class _FakeEngine implements ModelNerEngine {
  _FakeEngine(this._fn);

  final List<NerHit> Function(String) _fn;

  @override
  Future<List<NerHit>> detect(String text) async => _fn(text);

  @override
  void dispose() {}
}
