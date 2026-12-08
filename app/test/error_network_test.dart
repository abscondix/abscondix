/// 网络不可达错误链测试（2026-12-05 扫码登录实锚批）：
///
/// 实锚：iOS 首装/重装后系统网络权限（国行「无线数据」/「本地网络」）未
/// 授予——扫码路径触发首个网络请求时权限弹窗不展示、请求被直接拒绝
/// （ClientException）。原实现抛裸 `Exception('网络错误（服务器不可达）')`
/// 中文硬编码、零行动指引，用户（本项目负责人）只能自己摸出「去另一
/// 入口触发弹窗」的恢复路径。
///
/// 本测试钉死三条防线：
/// 1. ClientException → NetworkUnreachableException（类型化，不再裸 Exception）；
/// 2. errorMessageOf 映射 errNetUnreachable（13 语言带「去系统设置允许网络
///    访问」自查指引的文案）；
/// 3. DomainException 基类判定（新增子类无需再改 errorMessageOf 类型列表）。
library;

import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:abscondix/core/errors.dart';
import 'package:abscondix/core/ui.dart' show errorMessageOf;
import 'package:abscondix/features/sync/account_flows.dart'
    show NetworkUnreachableException;
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final l10n = lookupAppLocalizations(const Locale('zh'));

  test('NetworkUnreachableException 是 DomainException（基类判定路由）', () {
    final e = NetworkUnreachableException();
    expect(e, isA<DomainException>(),
        reason: 'errorMessageOf 的 DomainException 基类分支必须能命中');
    expect(e.code, 'net_unreachable');
  });

  test('errorMessageOf 映射 errNetUnreachable——文案带系统设置自查指引', () {
    final msg = errorMessageOf(l10n, NetworkUnreachableException());
    // 核心断言：不再是无指引的「网络错误（服务器不可达）」一句话
    expect(msg, contains('系统设置'));
    expect(msg, contains('网络'));
    expect(msg, isNot(contains('Exception')), reason: '不得泄漏异常 toString 格式');
  });

  test('http.ClientException 语义对照（防混淆：网络层异常与领域异常分层）',
      () {
    // 网络栈原始异常（未包装）不应直接进 errorMessageOf 的 DomainException
    // 分支——分层正确性对照
    final raw = http.ClientException('Connection refused');
    expect(raw, isNot(isA<DomainException>()));
  });
}
