/// Web 端单标签锁（2026-10-25；2026-11-06 心跳锁重构；2026-11-22 PWA 接管批）。
///
/// 机制：**localStorage 心跳锁**——持有者每 [\_kBeatMs] 刷新
/// `{id, ts}`；新标签取锁时读当前条目：
/// - 无条目/心跳陈旧（>[\_kStaleMs]）→ 写入自己持有（接管：bfcache
///   冻结页/已关闭标签的时间戳停摆，天然让位）；
/// - 心跳新鲜=**活标签持有 → 本标签显示引导页止步**（先开优先，
///   负责人定档 2026-11-06 语义）。
///
/// **PWA 接管（2026-11-22）**：PWA 独立窗口（display-mode: standalone）
/// 与浏览器标签共享 localStorage——安装后打开 PWA 窗口时，浏览器标签
/// 仍持锁 → PWA 被拦。修正：**standalone 窗口优先**——写入接管信号，
/// 持有者心跳检测到信号后主动让位（PWA 窗口获得锁，浏览器标签显示
/// 「已迁移到 App」引导页）。浏览器标签不会反向抢 PWA 的锁（先开优先
/// 语义不变，仅 standalone 身份有接管权）。
///
/// 为什么弃 navigator.locks（2026-11-06 实锚）：Web Locks API 要求
/// **安全上下文**——局域网 http://192.168.x.x 上 `navigator.locks`
/// undefined，守卫 fail-open 全放行=双开畅通；localStorage 心跳在
/// http/https 通用，且冻结页计时器停摆=心跳陈旧，bfcache 误报同治。
///
/// 失锁检测：持有者心跳节拍里发现条目易主（被接管）→ DOM 引导页让位 +
/// [onSingleTabLost] 停库隔离（后台写入源停效）。
///
/// **fail-open（2026-10-25 真机白屏实锚）**：本函数在 main() 启动链上，
/// 任何异常一律放行（锁防护失效好过 app 不可用）。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:math' as math;

/// localStorage 锁键（同域固定=浏览器级单库对应单锁）。
const String kTabLockKey = 'abscondix-single-tab-lock';

/// PWA 接管信号键（standalone 窗口写入 → 持有者让位后清除）。
const String kPwaTakeoverKey = 'abscondix-pwa-takeover';

/// 心跳间隔（ms）。
const int _kBeatMs = 1000;

/// 陈旧阈值（ms）：心跳超过此龄=持有者冻结/已死，可接管。
const int _kStaleMs = 3000;

/// 竞态复核窗（ms）。
const int _kArbitrateMs = 150;

/// PWA 接管等待（ms）：信号写入后等持有者心跳检测+让位。
const int _kPwaTakeoverWaitMs = 2000;

/// 失锁监听：被接管时回调（app 侧停库隔离）。
void Function()? onSingleTabLost;

@JS('navigator.language')
external String? _navLang;

@JS('document.body')
external JSObject? _documentBody;

@JS('window.__isPwaStandalone')
external bool? _isPwaStandalone;

@JS()
@anonymous
extension type _BodyElement._(JSObject o) implements JSObject {
  external set innerHTML(String html);
}

/// 纯 DOM 引导页（零 Flutter 依赖）。
void _showDomGuardPage({bool movedToApp = false}) {
  final zh = (_navLang ?? '').toLowerCase().startsWith('zh');
  final String html;
  if (movedToApp) {
    // PWA 接管让位页：告知用户 App 已在独立窗口打开
    html = zh ? '''
<div style="min-height:100vh;display:flex;align-items:center;justify-content:
  center;background:#faf9fb;font-family:-apple-system,'PingFang SC',
  'Microsoft YaHei',sans-serif;margin:0">
  <div style="max-width:420px;padding:32px;text-align:center;color:#4a4b57">
    <div style="font-size:44px;line-height:1">&#128274;</div>
    <div style="font-size:18px;font-weight:600;margin:18px 0 10px">
      已迁移到 App 窗口</div>
    <div style="font-size:14px;line-height:1.7;color:#757685">
      应用已在安装的独立窗口中打开。<br>
      本标签页可以安全关闭。</div>
  </div>
</div>''' : '''
<div style="min-height:100vh;display:flex;align-items:center;justify-content:
  center;background:#faf9fb;font-family:-apple-system,Helvetica,Arial,
  sans-serif;margin:0">
  <div style="max-width:420px;padding:32px;text-align:center;color:#4a4b57">
    <div style="font-size:44px;line-height:1">&#128274;</div>
    <div style="font-size:18px;font-weight:600;margin:18px 0 10px">
      Moved to App window</div>
    <div style="font-size:14px;line-height:1.7;color:#757685">
      The app is now open in its installed window.<br>
      You can safely close this tab.</div>
  </div>
</div>''';
  } else {
    // 常规引导页：另一标签已打开
    html = zh ? '''
<div style="min-height:100vh;display:flex;align-items:center;justify-content:
  center;background:#faf9fb;font-family:-apple-system,'PingFang SC',
  'Microsoft YaHei',sans-serif;margin:0">
  <div style="max-width:420px;padding:32px;text-align:center;color:#4a4b57">
    <div style="font-size:44px;line-height:1">&#128448;</div>
    <div style="font-size:18px;font-weight:600;margin:18px 0 10px">
      应用已在其他标签页打开</div>
    <div style="font-size:14px;line-height:1.7;color:#757685">
      为保护数据安全，同一浏览器只支持一个标签页。<br>
      请回到已打开的标签页继续使用；<br>
      关闭它后刷新本页即可在此打开。</div>
  </div>
</div>''' : '''
<div style="min-height:100vh;display:flex;align-items:center;justify-content:
  center;background:#faf9fb;font-family:-apple-system,Helvetica,Arial,
  sans-serif;margin:0">
  <div style="max-width:420px;padding:32px;text-align:center;color:#4a4b57">
    <div style="font-size:44px;line-height:1">&#128448;</div>
    <div style="font-size:18px;font-weight:600;margin:18px 0 10px">
      Already open in another tab</div>
    <div style="font-size:14px;line-height:1.7;color:#757685">
      For data safety, only one tab per browser is supported.<br>
      Please return to the open tab; after closing it,<br>
      refresh this page to open here.</div>
  </div>
</div>''';
  }
  final body = _documentBody;
  if (body != null) (body as _BodyElement).innerHTML = html;
}

// ---- localStorage 桥 ----

@JS('localStorage.getItem')
external String? _lsGet(String key);

@JS('localStorage.setItem')
external void _lsSet(String key, String value);

@JS('localStorage.removeItem')
external void _lsRemove(String key);

@JS('Date.now')
external int _dateNow();

String? _readEntry() {
  try {
    return _lsGet(kTabLockKey);
  } catch (_) {
    return null;
  }
}

void _writeEntry(String id) =>
    _lsSet(kTabLockKey, jsonEncode({'id': id, 'ts': _dateNow()}));

String? _entryId(String? raw) {
  if (raw == null) return null;
  try {
    return (jsonDecode(raw) as Map)['id'] as String?;
  } catch (_) {
    return null;
  }
}

int _entryTs(String? raw) {
  if (raw == null) return 0;
  try {
    return (jsonDecode(raw) as Map)['ts'] as int? ?? 0;
  } catch (_) {
    return 0;
  }
}

bool _hasPwaTakeoverSignal() {
  try {
    return _lsGet(kPwaTakeoverKey) != null;
  } catch (_) {
    return false;
  }
}

void _clearPwaTakeoverSignal() {
  try {
    _lsRemove(kPwaTakeoverKey);
  } catch (_) {/* best-effort */}
}

/// 失锁动作（幂等）。
var _lossHandled = false;
void _onLockLost(String via, {bool movedToApp = false}) {
  if (_lossHandled) return;
  _lossHandled = true;
  // ignore: avoid_print
  print('[tab-lock] 失锁（$via）——本标签让位');
  _showDomGuardPage(movedToApp: movedToApp);
  try {
    onSingleTabLost?.call();
  } catch (_) {/* 隔离钩子失败不吞引导页 */}
}

String _newId() {
  final r = math.Random.secure();
  return List.generate(8, (_) => r.nextInt(16).toRadixString(16)).join();
}

/// true=本标签持锁可开库；false=活标签已占用（已注入 DOM 引导页）。
Future<bool> acquireSingleTabLock() async {
  Timer? beat;
  try {
    final myId = _newId();
    final isPwa = _isPwaStandalone ?? false;

    // ① 取锁判定
    var cur = _readEntry();
    var fresh = _dateNow() - _entryTs(cur) < _kStaleMs;
    if (cur != null && fresh && _entryId(cur) != null) {
      if (isPwa) {
        // PWA 接管（2026-11-22）：写信号 → 等持有者让位 → 重新取锁
        // ignore: avoid_print
        print('[tab-lock] PWA standalone 窗口——发接管信号');
        _lsSet(kPwaTakeoverKey, _dateNow().toString());
        await Future<void>.delayed(
            const Duration(milliseconds: _kPwaTakeoverWaitMs));
        _clearPwaTakeoverSignal();
        // 重新检查：持有者应已让位（条目陈旧或被清）
        cur = _readEntry();
        fresh = _dateNow() - _entryTs(cur) < _kStaleMs;
        if (cur != null && fresh && _entryId(cur) != null) {
          // 持有者未让位（可能 bfcache 冻结不执行心跳）——强制接管
          // ignore: avoid_print
          print('[tab-lock] PWA 强制接管（持有者未响应信号）');
        }
      } else {
        // 浏览器标签：先开优先，让位
        // ignore: avoid_print
        print('[tab-lock] 活标签持锁——本标签引导页让位');
        _showDomGuardPage();
        return false;
      }
    }
    _writeEntry(myId);

    // ② 竞态复核
    await Future<void>.delayed(const Duration(milliseconds: _kArbitrateMs));
    final after = _readEntry();
    if (_entryId(after) != myId) {
      // ignore: avoid_print
      print('[tab-lock] 竞态落败——本标签引导页让位');
      _showDomGuardPage();
      return false;
    }

    // ③ 持锁：心跳刷新（含 PWA 接管信号检测）
    beat = Timer.periodic(const Duration(milliseconds: _kBeatMs), (_) {
      // PWA 接管信号：让位给独立窗口
      if (_hasPwaTakeoverSignal()) {
        beat?.cancel();
        _clearPwaTakeoverSignal();
        _onLockLost('pwa-takeover', movedToApp: true);
        return;
      }
      final now = _readEntry();
      if (_entryId(now) != myId) {
        beat?.cancel();
        _onLockLost('overtaken');
        return;
      }
      _writeEntry(myId);
    });
    // ignore: avoid_print
    print('[tab-lock] 持锁成功 id=$myId${isPwa ? ' (PWA)' : ''}');
    return true;
  } catch (_) {
    beat?.cancel();
    return true; // 任何异常：app 可用性优先
  }
}
