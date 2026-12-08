/// 主题模式 provider（2026-09-11 UI 重设计 P1）：
/// meta `ui_theme`（auto/classic/light/ink，缺省=auto 跟随系统亮度），
/// 手选即持久化——主题选择是用户数据的一部分。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/crypto/web_dbk.dart'
    show webDbkStartupPending, webMirrorRead, webMirrorWrite;
import '../core/theme.dart';
import '../features/ledger/providers.dart' show dbProvider;

const kMetaUiTheme = 'ui_theme';

class ThemeModeNotifier extends StateNotifier<AppThemeMode> {
  ThemeModeNotifier(this._db) : super(AppThemeMode.auto) {
    _load();
  }

  final dynamic _db; // AppDb（避免类型循环导入，鸭子类型用 getMeta/setMeta）

  Future<void> _load() async {
    // 影子配置优先（批次4 web at-rest）：密文库冷启动锁门期 db 读挂起，
    // mirror 即终值；gate 放行后 main 延迟任务 invalidate 校正。
    final m = webMirrorRead(kMetaUiTheme);
    if (m != null) state = _parse(m);
    if (await webDbkStartupPending()) return;
    final raw = await _db.getMeta(kMetaUiTheme) as String?;
    state = _parse(raw);
  }

  Future<void> set(AppThemeMode mode) async {
    state = mode;
    await _db.setMeta(kMetaUiTheme, mode.name);
    webMirrorWrite(kMetaUiTheme, mode.name); // 影子同步（web 锁门期主题快照）
  }

  static AppThemeMode _parse(String? raw) => AppThemeMode.values
      .firstWhere((m) => m.name == raw, orElse: () => AppThemeMode.auto);
}

/// 主题模式（UI 全局读；测试可 override）
final themeModeProvider =
    StateNotifierProvider<ThemeModeNotifier, AppThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(dbProvider));
});

/// 供 MaterialApp 用的最终主题（模式+系统亮度 → ThemeData）
final appThemeDataProvider = Provider<ThemeData>((ref) {
  final mode = ref.watch(themeModeProvider);
  final platformBrightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;
  return buildAppTheme(mode, platformBrightness);
});
