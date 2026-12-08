/// 出网脱敏 v2（启发式中文 NER，零依赖纯 Dart）。
///
/// - 人名：百家姓 + 上下文线索（称谓后缀/动词线索/前缀动词/引号包裹）；
///   **复姓优先**（防"司马老师"被单字"马"截断）；排除词表防"马上/张望"误杀；
///   尾部虚词剥离。无线索裸人名是已知盲区（设计边界——由二期隐私档案补位）。
/// - 地名：细粒度（路/街/巷/村/小区/花园/苑/大厦…）+ 前导介词截断 + 常用词排除。
/// - 行政区（仅严格档）：省/市/区/县后缀 + 排除词（超市/市场/城市…）——
///   标准/宽松档保留城市信息（记账健康语境常需）。
library;

class NerHit {
  const NerHit(this.start, this.end, this.kind);

  final int start;
  final int end;
  final String kind;
}

class HeuristicNer {
  /// [strict]=true 额外做行政区
  static List<NerHit> apply(String text, {bool strict = false}) {
    return [...personNames(text), ...places(text), if (strict) ...adminRegions(text)];
  }

  // ---------- 人名 ----------

  static const _compoundSurnames = [
    '欧阳', '司马', '上官', '诸葛', '皇甫', '尉迟', '公孙', '长孙', '慕容', '宇文',
    '左丘', '东门', '西门', '南宫', '独孤', '呼延', '夏侯', '端木', '百里', '东郭',
    '南门', '第五', '万俟', '闻人', '东方', '赫连', '澹台', '公冶', '太叔', '申屠',
  ];
  static const _surnames = [
    '王', '李', '张', '刘', '陈', '杨', '黄', '赵', '吴', '周', '徐', '孙', '马',
    '朱', '胡', '郭', '何', '林', '罗', '高', '郑', '梁', '谢', '宋', '唐', '许',
    '韩', '冯', '邓', '曹', '曾', '彭', '萧', '蔡', '潘', '田', '董', '袁', '于',
    '余', '叶', '蒋', '杜', '苏', '魏', '程', '吕', '丁', '沈', '任', '姚', '卢',
    '傅', '钟', '姜', '崔', '谭', '陆', '汪', '范', '金', '石', '廖', '贾', '夏',
    '韦', '付', '方', '白', '邹', '孟', '熊', '秦', '邱', '江', '尹', '薛', '闫',
    '段', '雷', '侯', '龙', '史', '陶', '黎', '贺', '顾', '毛', '郝', '龚', '邵',
    '万', '钱', '严', '覃', '武', '戴', '莫', '孔', '向', '汤',
  ];
  static const _honorifics = [
    '先生', '女士', '老师', '医生', '大夫', '律师', '教授', '工程师', '经理', '厂长',
    '校长', '局长', '处长', '科长', '主任', '董事长', '总裁', '总监', '同学', '师傅',
    '阿姨', '叔叔', '大爷', '大妈', '书记', '镇长', '县长', '市长', '总', '工',
  ];
  static const _verbCues = [
    '说', '讲', '告诉', '问', '找', '给', '借', '欠', '打', '发', '帮', '陪', '带',
    '叫', '让', '请', '送', '接', '等', '骂', '夸', '劝', '追', '约', '遇', '认识',
    '喜欢', '讨厌', '结婚', '离婚', '去世', '家住',
  ];
  static const _prefixCues = ['去找', '联系', '问问', '问', '找', '叫', '陪', '约', '去'];
  static const _nameExclusions = [
    '马上', '马虎', '马列', '张望', '何必', '周年', '周到', '周围', '周转', '林立',
    '高兴', '黄金', '金色', '王道', '女王', '大王', '李子', '高粱', '高招', '孙后代',
  ];
  static const _trailingParticles = ['的', '了', '是', '在', '和', '与', '就', '都', '也', '很', '把'];

  static List<NerHit> personNames(String t) {
    final hits = <NerHit>[];
    final cjkRe = RegExp(r'[\u4e00-\u9fa5]');
    final honorificStart =
        RegExp('^(?:${_honorifics.map(RegExp.escape).join('|')})');
    final verbStart = RegExp('^(?:${_verbCues.map(RegExp.escape).join('|')})');
    final prefixEnd = RegExp('(?:${_prefixCues.map(RegExp.escape).join('|')})\$');

    // 候选起点：复姓先收集，单字姓排除被复姓覆盖的位置
    final starts = <({int i, int len})>[];
    for (final m in RegExp(_compoundSurnames.join('|')).allMatches(t)) {
      starts.add((i: m.start, len: 2));
    }
    final singleSet = _surnames.toSet();
    for (var i = 0; i < t.length; i++) {
      if (!singleSet.contains(t[i])) continue;
      final covered = starts.any((s) => i >= s.i && i < s.i + s.len);
      if (!covered) starts.add((i: i, len: 1));
    }

    for (final s in starts) {
      // 名长尝试：姓+2 → 姓+1 → 姓（0=直接称谓，如"王老师"）
      for (var extra = 2; extra >= 0; extra--) {
        final givenEnd = s.i + s.len + extra;
        if (givenEnd > t.length) continue;
        if (extra > 0) {
          final given = t.substring(s.i + s.len, givenEnd);
          if (!given.split('').every(cjkRe.hasMatch)) continue;
        }
        var nameEnd = givenEnd;
        // 尾部虚词剥离（姓+2 时末字是虚词 → 缩为姓+1）
        if (extra == 2 && _trailingParticles.contains(t[givenEnd - 1])) {
          nameEnd -= 1;
        }
        if (extra == 1 && _trailingParticles.contains(t[givenEnd - 1])) {
          continue; // 单字虚词非名（"王的说"）
        }
        final name = t.substring(s.i, nameEnd);
        if (name.length > s.len && _nameExclusions.contains(name)) continue;

        var hit = false;
        final after = t.substring(nameEnd);
        if (honorificStart.hasMatch(after)) hit = true;
        if (!hit && extra > 0 && verbStart.hasMatch(after)) hit = true;
        if (!hit && extra > 0) {
          if (prefixEnd.hasMatch(t.substring(0, s.i))) hit = true;
        }
        if (!hit && extra > 0) {
          if (s.i > 0 && nameEnd < t.length && t[s.i - 1] == '“' && t[nameEnd] == '”') {
            hit = true;
          }
        }
        if (hit) {
          hits.add(NerHit(s.i, nameEnd, 'NAME'));
          break;
        }
      }
    }
    return hits;
  }

  // ---------- 地名（细粒度） ----------

  static const _placeSuffixes = [
    '路', '街', '巷', '村', '小区', '花园', '苑', '大厦', '广场', '大楼', '公寓',
    '大道', '胡同',
  ];
  static const _placeExclusions = [
    '马路', '铁路', '思路', '街坊', '网上', '路口', '街头', '街尾', '路上', '村口',
  ];
  static const _prepositions = ['在', '从', '到', '去', '位于', '搬', '回', '经'];

  static List<NerHit> places(String t) {
    final hits = <NerHit>[];
    final re = RegExp(
        '([\u4e00-\u9fa5]{2,12}?(?:${_placeSuffixes.map(RegExp.escape).join('|')}))');
    for (final m in re.allMatches(t)) {
      final name = m.group(1)!;
      if (_placeExclusions.any(name.contains)) continue;
      // 前导介词截断："店开在文化巷"→文化巷——砍掉最后一个介词之前的部分
      var start = m.start;
      var cut = -1;
      for (final p in _prepositions) {
        final i = name.lastIndexOf(p);
        if (i > cut) cut = i;
      }
      if (cut >= 0 && name.length - cut - 1 >= 2) start += cut + 1;
      hits.add(NerHit(start, m.end, 'ADDRESS'));
    }
    return hits;
  }

  // ---------- 行政区（严格档） ----------

  static const _adminExclusions = [
    '超市', '市场', '城市', '都市', '区域', '县域', '网上', '市面', '省市', '县志',
    '省心', '区长', '市长',
  ];

  static List<NerHit> adminRegions(String t) {
    final hits = <NerHit>[];
    final re = RegExp(r'[\u4e00-\u9fa5]{2,8}(?:省|市|区|县)');
    for (final m in re.allMatches(t)) {
      final name = m.group(0)!;
      if (_adminExclusions.any(name.contains)) continue;
      hits.add(NerHit(m.start, m.end, 'ADDRESS'));
    }
    return hits;
  }
}
