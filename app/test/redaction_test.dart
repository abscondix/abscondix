/// 出网脱敏 v2 P1 引擎测试：规则逐条 + 对抗样本回归基准 + 防误杀对照组 +
/// mapper 归一/还原/续号 + 编排档位。
/// 纪律：误杀与漏杀同等当 bug。
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/redaction/heuristic_ner.dart';
import 'package:abscondix/core/redaction/mapper.dart';
import 'package:abscondix/core/redaction/rules.dart';
import 'package:abscondix/core/redaction/service.dart';

void main() {
  group('规则引擎：逐条', () {
    test('手机三写法 + 归一（同实体同占位符）', () {
      final m = TokenMapper();
      final r = RedactionService.redact(
          '联系 13912345678 或 +86 139-1234-5678 都行', m);
      // 三写法全遮
      expect(r.text.contains('139'), isFalse);
      // 归一：裸号/+86 分隔写法 → 同一占位符（出现两次）
      expect(' '.allMatches(r.text).length >= 4, isTrue);
      expect(RegExp(r'\[PHONE_1\]').allMatches(r.text).length, 2);
    });

    test('身份证 checksum 过/拒', () {
      // 合法测试号（ checksum 正确：110101 19900307 425X 常用示例）
      final ok = RedactionRules.apply('身份证号110101199003074258');
      expect(ok.any((h) => h.kind == 'ID_CARD'), isTrue,
          reason: 'checksum 合法应命中');
      final bad = RedactionRules.apply('编号110101199003074250');
      expect(bad.any((h) => h.kind == 'ID_CARD'), isFalse,
          reason: 'checksum 错误不遮（防普通 18 位误杀）');
    });

    test('银行卡 Luhn + 分组书写 + 连续', () {
      final hits = RedactionRules.apply('卡号 4111 1111 1111 1111 刷的');
      expect(hits.any((h) => h.kind == 'BANK_CARD'), isTrue);
      final cont = RedactionRules.apply('卡号4111111111111111');
      expect(cont.any((h) => h.kind == 'BANK_CARD'), isTrue,
          reason: '16 位连续 Luhn 过=卡');
    });

    test('≥17 位长数字保守遮 NUMBER（Luhn 不过也遮）', () {
      final hits = RedactionRules.apply('序列号12345678901234567哦');
      expect(hits.any((h) => h.kind == 'NUMBER'), isTrue);
    });

    test('邮箱/IPv4', () {
      final hits = RedactionRules.apply('发到 tom@example.com，服务器 203.0.113.10');
      expect(hits.any((h) => h.kind == 'ACCOUNT'), isTrue);
      expect(hits.any((h) => h.kind == 'IP'), isTrue);
      expect(RedactionRules.apply('IP 是 999.1.1.1').any((h) => h.kind == 'IP'),
          isFalse,
          reason: '越段 IP 不遮');
    });

    test('车牌（省+字母+5/6 位；无 I/O）', () {
      expect(
          RedactionRules.apply('车牌照京A12345挂').any((h) => h.kind == 'PLATE'),
          isTrue);
      expect(RedactionRules.apply('车牌京A1234').any((h) => h.kind == 'PLATE'),
          isFalse,
          reason: '字母后不足 5 位不是车牌');
    });

    test('门牌', () {
      expect(
          RedactionRules.apply('住在3栋2单元501室').any((h) => h.kind == 'ADDRESS'),
          isTrue);
    });

    test('键值式密码/账号', () {
      final hits = RedactionRules.apply('密码: Abc!123 微信：wxid_abc99');
      expect(hits.any((h) => h.kind == 'SECRET'), isTrue);
      expect(hits.any((h) => h.kind == 'ACCOUNT'), isTrue);
    });

    test('护照仅键值式', () {
      expect(RedactionRules.apply('护照号 E12345678 过期了').any((h) => h.kind == 'ID_CARD'),
          isTrue);
      expect(RedactionRules.apply('序列 E12345678 是产品号').any((h) => h.kind == 'ID_CARD'),
          isFalse,
          reason: '无键值前缀不认护照（防产品序列号误杀）');
    });
  });

  group('对抗样本回归基准（漏杀侧）', () {
    test('口语式密码', () {
      final r = RedactionService.redact('我的密码是p@ss2026 别外传', TokenMapper());
      expect(r.text.contains('p@ss2026'), isFalse);
    });

    test('分隔符手机（3-4-4 与 +86）', () {
      final r = RedactionService.redact('打 139-1234-5678 或 +8613912345678', TokenMapper());
      expect(r.text.contains('139'), isFalse);
    });

    test('俚语账号', () {
      final r = RedactionService.redact('加vx: abc_8899 聊', TokenMapper());
      expect(r.text.contains('abc_8899'), isFalse);
    });

    test('复姓不被单字截断', () {
      final r =
          RedactionService.redact('欧阳锋说下午到', TokenMapper(), level: 'standard');
      expect(r.text.contains('欧阳锋'), isFalse);
      expect(r.text.contains('[NAME_1]'), isTrue, reason: '整名遮为一个占位符');
    });

    test('会话复现遮蔽（同词第二次出现仍遮）', () {
      final m = TokenMapper();
      final r1 = RedactionService.redact('王大锤欠我钱', m);
      expect(r1.text.contains('王大锤'), isFalse);
      final r2 = RedactionService.redact('再说一次王大锤必须还', m);
      expect(r2.text.contains('王大锤'), isFalse);
    });
  });

  group('防误杀对照组（误杀侧——同等当 bug）', () {
    test('「密码是什么」不遮', () {
      final r = RedactionService.redact('我的密码是什么来着', TokenMapper());
      expect(r.text, contains('密码是什么'));
    });

    test('「司马光砸缸」不遮', () {
      final r = RedactionService.redact('司马光砸缸的故事听过吗', TokenMapper());
      expect(r.text, contains('司马光'));
    });

    test('年份串不遮', () {
      final r = RedactionService.redact('2026年预算回顾', TokenMapper());
      expect(r.total, 0);
    });

    test('订单号（13-16 位非 Luhn）不遮', () {
      final r = RedactionService.redact('订单号12345678901234查一下', TokenMapper());
      expect(r.total, 0, reason: '14 位非 Luhn 连续数字=订单号常见形态，双条件放行');
    });

    test('「马上处理/过马路/思路清晰」不遮', () {
      final r = RedactionService.redact('这个问题马上处理，过马路小心，思路要清晰',
          TokenMapper());
      expect(r.total, 0);
    });

    test('金额与日期正常保留', () {
      final r = RedactionService.redact('2026-09-17 午饭 35.5 元，报销 1200', TokenMapper());
      expect(r.text, contains('35.5'));
      expect(r.text, contains('1200'));
    });
  });

  group('启发式 NER', () {
    test('称谓后缀：王老师 / 张先生', () {
      final hits = HeuristicNer.personNames('王老师和张先生都在');
      expect(hits.length, 2);
    });

    test('动词线索：王大锤说 / 李四欠', () {
      final hits = HeuristicNer.personNames('王大锤说下午到，李四欠我钱');
      expect(hits.length, 2);
    });

    test('前缀动词：去找赵铁柱', () {
      final hits = HeuristicNer.personNames('去找赵铁柱签字');
      expect(hits.any((h) => h.kind == 'NAME'), isTrue);
    });

    test('复姓优先：司马老师不被「马老师」截断', () {
      final hits = HeuristicNer.personNames('司马老师到了');
      expect(hits.length, 1);
      expect(hits[0].end - hits[0].start, 2, reason: '只遮「司马」二字（直接称谓式）');
    });

    test('裸人名不认（已知边界——防误杀优先）', () {
      final hits = HeuristicNer.personNames('王国维早就研究过这个问题');
      expect(hits, isEmpty, reason: '无线索裸名=模型层/隐私档案的活，启发式不猜');
    });

    test('地名：文化巷/幸福小区 + 介词截断', () {
      const t = '店开在文化巷，住在幸福小区';
      final hits = HeuristicNer.places(t);
      expect(hits.length, 2, reason: '两处地名都命中');
      expect(t.substring(hits[0].start, hits[0].end), '文化巷',
          reason: '前导介词截断');
      expect(t.substring(hits[1].start, hits[1].end), '幸福小区');
    });

    test('行政区仅严格档', () {
      final t = '人在杭州市西湖区工作';
      expect(HeuristicNer.apply(t, strict: false).where((h) => t.substring(h.start, h.end).contains('杭州市')).isEmpty, isTrue);
      expect(HeuristicNer.apply(t, strict: true).any((h) => t.substring(h.start, h.end).contains('杭州市')), isTrue);
    });
  });

  group('TokenMapper', () {
    test('同实体多写法归一（手机变体）', () {
      final m = TokenMapper();
      final a = m.tokenFor('PHONE', '139-1234-5678');
      final b = m.tokenFor('PHONE', '+8613912345678');
      final c = m.tokenFor('PHONE', '13912345678');
      expect(a, b);
      expect(b, c);
    });

    test('还原无损', () {
      final m = TokenMapper();
      final r = RedactionService.redact('王大锤说手机13912345678', m);
      expect(m.restore(r.text), '王大锤说手机13912345678');
    });

    test('前缀不碰撞：NAME_1 不误配 NAME_10（右括号边界）', () {
      final m = TokenMapper();
      final toks = [for (var i = 0; i < 12; i++) m.tokenFor('NAME', '假名$i')];
      final t1 = toks[0];
      final t10 = toks[9];
      expect(t1, '[NAME_1]');
      expect(t10, '[NAME_10]');
      expect(m.restore('$t10 和 $t1'), '假名9 和 假名0',
          reason: '还原 [NAME_10] 不得被 [NAME_1] 前缀误吞');
    });

    test('导出/重载续号防复用', () {
      final m = TokenMapper();
      m.tokenFor('NAME', '张三');
      m.tokenFor('NAME', '李四');
      final m2 = TokenMapper(preloaded: m.export());
      expect(m2.tokenFor('NAME', '张三'), '[NAME_1]');
      expect(m2.tokenFor('NAME', '王五'), '[NAME_3]', reason: '续号不回退');
    });
  });

  group('编排档位', () {
    test('宽松档：强规则在、NER 关', () {
      final r = RedactionService.redact(
          '王大锤说密码: x9y8z7', TokenMapper(), level: 'min');
      expect(r.text.contains('x9y8z7'), isFalse, reason: '强规则（密码）宽松档仍遮');
      expect(r.text.contains('王大锤'), isTrue, reason: 'NER 宽松档关闭');
    });

    test('标准/严格差：行政区', () {
      const t = '坐标杭州市西湖区';
      final std = RedactionService.redact(t, TokenMapper(), level: 'standard');
      final max = RedactionService.redact(t, TokenMapper(), level: 'max');
      expect(std.text, contains('西湖区'));
      expect(max.text.contains('西湖区'), isFalse);
    });
  });
}
