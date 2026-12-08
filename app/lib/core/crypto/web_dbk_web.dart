/// web_dbk web 实现（批次4：web at-rest 全库加密）。
///
/// 前置阅读：壳文件 `web_dbk.dart` 的设计注释（DBK=HMAC(DEK) 确定性派生）。
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
// （同 key_vault_web.dart 先例：为零新增依赖暂用官方仍在维护的 dart:html；
//  迁移 package:web 需报备新依赖。）
library;

import 'dart:async';
import 'dart:html' show window;

import 'package:cryptography/cryptography.dart';

/// 库密钥启用标志（enable 写 '1'；wipe 清）。密文库存在的唯一判定信号。
const _kDbkOn = 'abscondix.dbk.on';

/// 影子配置前缀（锁门期不依赖 db 的配置快照；与 meta 同步写）。
const _kMirrorPrefix = 'abscondix.mirror.';

/// DBK 派生域前缀（域分离：本用途与 FEK/KEK 等其他派生隔离）。
const _kDbkDomain = 'abscondix.web.dbk.v1:';

final Completer<List<int>?> _gate = Completer<List<int>?>();
bool _startupChecked = false;
bool _pendingSnapshot = false;
List<int>? _dbk;

String? _ls(String k) => window.localStorage[k];
void _lsSet(String k, String? v) {
  // ignore: avoid_catches_without_on_clauses
  try {
    if (v == null) {
      window.localStorage.remove(k);
    } else {
      window.localStorage[k] = v;
    }
  } catch (_) {/* 隐私模式/配额：镜像失败不阻断主流程 */}
}

String _hexEncode(List<int> b) =>
    b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();

/// DBK = HMAC-SHA256(DEK, 域前缀)——DEK 高熵无需慢哈希拉伸；确定性派生
/// （改口令/恢复码恢复均不动 DEK，故库密钥稳定、无 rekey-on-改口令）。
Future<List<int>> _derive(List<int> dek) async {
  final mac = await Hmac.sha256()
      .calculateMac(_kDbkDomain.codeUnits, secretKey: SecretKey(dek));
  return mac.bytes;
}

Future<String> _pragmaKeyValue() async =>
    "x'${_hexEncode(_dbk!)}'"; // hex 字面量；语句整体再以双引号包裹

Future<bool> webDbkStartupPending() async {
  if (_startupChecked) return _pendingSnapshot && !_gate.isCompleted;
  _startupChecked = true;
  if (_ls(_kDbkOn) == '1') {
    _pendingSnapshot = true; // 密文库：等解锁链给 DBK
  } else {
    _pendingSnapshot = false;
    // isCompleted 防御（2026-10-23 family 实锚）：dek_cache 自动恢复路径的
    // 钩子可能先于本函数跑并已放行（明文库 null）——此处勿 double complete
    if (!_gate.isCompleted) _gate.complete(null);
  }
  return _pendingSnapshot;
}

Future<List<int>?> webDbkAwait() => _gate.future;

Future<String?> webDbkHexAfterGate() async {
  final dbk = await _gate.future;
  return dbk == null ? null : _hexEncode(dbk);
}

Future<void> webDbkOnUnlocked(List<int> dek) async {
  if (_gate.isCompleted) return; // 明文模式或已放行（热路径幂等）
  // 库形态判定（2026-10-23 family 实锚）：明文库（无 dbk.on 标志——含 296
  // 时代存量用户）直接放行 null——beforeOpen 不执行 PRAGMA key（对明文库
  // key 会炸 "file is not a database"）；密文库才派生 DBK。
  if (_ls(_kDbkOn) != '1') {
    _gate.complete(null);
    _runGateCbs();
    return;
  }
  _dbk = await _derive(dek);
  _gate.complete(_dbk);
  _runGateCbs();
}

Future<void> webDbkOnEnable(dynamic db, List<int> dek) async {
  _dbk = await _derive(dek);
  // 明文库 → 密文库（一句话 rekey；S3MC 原生重加密，非迁移管线）
  await db.customStatement('PRAGMA rekey = "${await _pragmaKeyValue()}"');
  _lsSet(_kDbkOn, '1');
}

Future<void> webDbkOnWipe() async {
  _lsSet(_kDbkOn, null);
  for (final k in ['e2ee_on', 'ui_locale', 'ui_theme']) {
    _lsSet('$_kMirrorPrefix$k', null);
  }
}

final List<void Function()> _gateCbs = [];

void webDbkOnGateOpen(void Function() cb) {
  // 已放行（明文模式/热路径）立即执行；否则挂 gate 完成回调
  if (_gate.isCompleted) {
    cb();
  } else {
    _gateCbs.add(cb);
  }
}

void _runGateCbs() {
  for (final cb in _gateCbs) {
    cb();
  }
  _gateCbs.clear();
}

String? webMirrorRead(String key) => _ls('$_kMirrorPrefix$key');

void webMirrorWrite(String key, String? value) =>
    _lsSet('$_kMirrorPrefix$key', value);
