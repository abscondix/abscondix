/// BIP39 12 词恢复码（128bit 熵 + 4bit 校验和）。
///
/// 词表来源：bitcoin/bips（经 npm `bip39@3.1.0` 分发），ISC；
/// assets/bip39/LICENSE.txt 随包。首期支持 en / zh-Hans，架构按 lang 参数扩展。
///
/// 安全边界：恢复码明文只在生成/恢复事件的内存中；不落盘、不进日志。
library;

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter/services.dart' show rootBundle;

import '../errors.dart';

class Bip39Exception extends DomainException {
  const Bip39Exception(super.message);
}

class Bip39Wordlist {
  Bip39Wordlist(this.lang, List<String> words)
      : words = List.unmodifiable(words),
        _index = {for (var i = 0; i < words.length; i++) words[i]: i};

  final String lang;
  final List<String> words;
  final Map<String, int> _index;

  int indexOf(String word) => _index[word] ?? -1;
}

class Bip39 {
  static const supportedLanguages = ['en', 'zh-Hans'];
  static const _assets = {
    'en': 'assets/bip39/english.txt',
    'zh-Hans': 'assets/bip39/chinese_simplified.txt',
  };
  static final Map<String, Bip39Wordlist> _cache = {};

  static Future<Bip39Wordlist> load(String lang) async {
    final cached = _cache[lang];
    if (cached != null) return cached;
    final asset = _assets[lang];
    if (asset == null) {
      throw Bip39Exception('不支持的恢复码词表：$lang');
    }
    final text = await rootBundle.loadString(asset);
    final words = [
      for (final line in const LineSplitter().convert(text))
        if (line.trim().isNotEmpty) line.trim(),
    ];
    if (words.length != 2048) {
      throw Bip39Exception('恢复码词表损坏（${words.length} 词，期望 2048）');
    }
    final wl = Bip39Wordlist(lang, words);
    _cache[lang] = wl;
    return wl;
  }

  /// 输入语言检测：含 CJK 走中文词表，否则英文。
  static String detectLanguage(String input) =>
      RegExp(r'[\u4e00-\u9fff]').hasMatch(input) ? 'zh-Hans' : 'en';

  /// 生成 12 词（默认 en）。测试可注入 Random 以固定熵。
  static Future<String> generate({String lang = 'en', Random? random}) async {
    final wl = await load(lang);
    final rnd = random ?? Random.secure();
    final entropy = List<int>.generate(16, (_) => rnd.nextInt(256));
    return fromEntropy(entropy, wl);
  }

  /// 由 16 字节熵生成 12 词（测试/确定性场景）。
  static String fromEntropy(List<int> entropy, Bip39Wordlist wl) {
    if (entropy.length != 16) {
      throw const Bip39Exception('恢复码熵必须为 16 字节');
    }
    final hash = sha256.convert(entropy).bytes;
    final bits = <int>[];
    for (final b in entropy) {
      for (var i = 7; i >= 0; i--) {
        bits.add((b >> i) & 1);
      }
    }
    // BIP39 checksum = SHA256(entropy) 前 4 bit
    for (var i = 0; i < 4; i++) {
      bits.add((hash[0] >> (7 - i)) & 1);
    }
    final words = <String>[];
    for (var i = 0; i < 12; i++) {
      var idx = 0;
      for (var j = 0; j < 11; j++) {
        idx = (idx << 1) | bits[i * 11 + j];
      }
      words.add(wl.words[idx]);
    }
    return words.join(' ');
  }

  /// 归一化并校验 12 词；返回 canonical（单空格连接）供 KDF 使用。
  /// 支持英文大小写/多余空白/序号标点，以及中文有无空格两种输入。
  static Future<String> normalize(String input, {String? lang}) async {
    final l = lang ?? detectLanguage(input);
    final wl = await load(l);
    final words = _tokenize(input, l);
    if (words.length != 12) {
      throw Bip39Exception('恢复码必须为 12 个词（当前 ${words.length} 个）');
    }
    final indices = <int>[];
    for (final w in words) {
      final i = wl.indexOf(w);
      if (i < 0) {
        throw Bip39Exception('恢复码含词表外单词：$w');
      }
      indices.add(i);
    }
    final bits = <int>[];
    for (final idx in indices) {
      for (var j = 10; j >= 0; j--) {
        bits.add((idx >> j) & 1);
      }
    }
    final entropy = List<int>.generate(16, (i) {
      var b = 0;
      for (var j = 0; j < 8; j++) {
        b = (b << 1) | bits[i * 8 + j];
      }
      return b;
    });
    final hash = sha256.convert(entropy).bytes;
    for (var i = 0; i < 4; i++) {
      if (bits[128 + i] != ((hash[0] >> (7 - i)) & 1)) {
        throw const Bip39Exception('恢复码校验和不匹配——请检查抄录');
      }
    }
    return [for (final idx in indices) wl.words[idx]].join(' ');
  }

  static Future<bool> validate(String input, {String? lang}) async {
    try {
      await normalize(input, lang: lang);
      return true;
    } on Bip39Exception {
      return false;
    }
  }

  static List<String> _tokenize(String input, String lang) {
    var s = input.trim().toLowerCase();
    // 序号与常见标点归一为空格（恢复码词表不含这些字符）
    s = s.replaceAll(
        RegExp(r'[.,;:!?，。；：！？、（）()\[\]【】“”"`]'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return const [];
    var tokens = s
        .split(' ')
        .where((t) => t.isNotEmpty && !RegExp(r'^\d+$').hasMatch(t))
        .toList();
    if (lang == 'zh-Hans') {
      // 中文词表全是单字：优先按 CJK 字符提取，容忍用户不输空格。
      final chars = <String>[];
      for (final ch in tokens.join().split('')) {
        if (RegExp(r'[\u4e00-\u9fff]').hasMatch(ch)) chars.add(ch);
      }
      if (chars.length == 12) return chars;
    }
    return tokens;
  }
}
