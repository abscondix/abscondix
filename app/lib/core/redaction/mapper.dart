/// 出网脱敏 v2（占位符映射与还原）。
///
/// - 形态 `[KIND_N]`（NAME_1/PHONE_2…）；同实体多写法（手机去分隔符/+86 归一）
///   映射到同一占位符——云端回复引用占位符时也能正确还原。
/// - 双向映射；restore 只在端上（展示/落库），出网文本永不还原。
/// - 可序列化（会话持久化 → records 路由 `ai_redaction_map`，E2EE 门控）。
/// - 纪律：映射原文只存本地；右括号边界天然防前缀碰撞（测试锁定）。
library;

class RedactionToken {
  const RedactionToken(this.token, this.original, this.kind);

  final String token;
  final String original;
  final String kind;

  Map<String, dynamic> toWire() => {'token': token, 'original': original, 'kind': kind};

  factory RedactionToken.fromWire(Map<String, dynamic> j) => RedactionToken(
        j['token'] as String,
        j['original'] as String,
        j['kind'] as String,
      );
}

class TokenMapper {
  TokenMapper({Iterable<RedactionToken>? preloaded}) {
    if (preloaded != null) {
      for (final t in preloaded) {
        _byEntity['${t.kind}\u0000${_entityKey(t.original, t.kind)}'] = t.token;
        _byToken[t.token] = t.original;
        // 续号防复用：计数器取该类别已有最大 N
        final m = RegExp(r'\[(\w+)_(\d+)\]$').firstMatch(t.token);
        if (m != null) {
          final n = int.parse(m.group(2)!);
          if (n > (_counters[m.group(1)!] ?? 0)) _counters[m.group(1)!] = n;
        }
      }
    }
  }

  final Map<String, String> _byEntity = {};
  final Map<String, String> _byToken = {};
  final Map<String, int> _counters = {};
  final List<RedactionToken> _pending = [];

  /// 自上次 flush 以来新建的词条（持久化增量——只写新 token，不回写旧行）
  List<RedactionToken> takePending() {
    final out = List<RedactionToken>.from(_pending);
    _pending.clear();
    return out;
  }

  /// 手机类做归一（去 +86/分隔符）——同实体多写法同占位符
  static String _entityKey(String original, String kind) {
    if (kind == 'PHONE') {
      var s = original.replaceAll(RegExp(r'[\s\-]'), '');
      if (s.startsWith('+86')) s = s.substring(3);
      if (s.startsWith('86') && s.length == 13) s = s.substring(2);
      return s;
    }
    return original;
  }

  /// 取（或新建）占位符
  String tokenFor(String kind, String original) {
    final key = '$kind\u0000${_entityKey(original, kind)}';
    return _byEntity[key] ??= _newToken(kind, original);
  }

  String _newToken(String kind, String original) {
    final n = (_counters[kind] ?? 0) + 1;
    _counters[kind] = n;
    final t = '[$kind' '_$n]';
    _byToken[t] = original;
    _pending.add(RedactionToken(t, original, kind));
    return t;
  }

  /// 还原（端上展示/落库用；未命中的占位符原样保留）
  String restore(String text) {
    var out = text;
    for (final e in _byToken.entries) {
      if (out.contains(e.key)) out = out.replaceAll(e.key, e.value);
    }
    return out;
  }

  /// 本会话已登记的原文（复现遮蔽：后续消息再出现持续遮蔽）
  Iterable<String> get originals => _byToken.values;

  List<RedactionToken> export() => [
        for (final e in _byEntity.entries)
          RedactionToken(e.value, _byToken[e.value]!, e.key.split('\u0000').first),
      ];
}
