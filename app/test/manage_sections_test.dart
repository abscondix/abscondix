/// 管理页 section 护栏测试（审查 B2 测试缺口补强，2026-10-05）：
/// - PrivacySection HIBP 网络异常不静默（CR-B2-001）
/// - 导出审计流错误显示错误态（CR-B2-008）
/// （2026-11-21：ModelSection 用例随 AI 模块下线归档移除）
///
/// 注意：真实 I/O（临时目录/DB boot）一律放 setUp——testWidgets 体运行在
/// FakeAsync zone，体内做真实 I/O 会永久挂起（本文件开发实锚）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/export/outlet.dart';
import 'package:abscondix/core/privacy/hibp.dart';
import 'package:abscondix/data/app_db.dart';
import 'package:abscondix/features/ledger/providers.dart' show dbProvider;
import 'package:abscondix/features/manage/export_section.dart';
import 'package:abscondix/features/manage/privacy_section.dart';

import 'helpers.dart';

/// HIBP 客户端：抛非 HibpException 的网络类异常（CR-B2-001 场景）
class _ThrowingHibp implements HibpClient {
  @override
  Future<BreachCheckResult> queryAccount(String email) async =>
      throw StateError('网络炸了（测试注入）');

  @override
  void close() {}
}

/// 审计 DAO：watchLogs 立即报错（CR-B2-008 场景）
class _ErrorAuditDao extends ExportAuditLogDao {
  _ErrorAuditDao(super.attachedDatabase);

  @override
  Stream<List<ExportLogEntry>> watchLogs() =>
      Stream<List<ExportLogEntry>>.error(StateError('审计流坏了'));
}

void main() {
  late AppDb db;
  late ProviderContainer c;

  setUp(() async {
    (db, c) = await bootTestEnv(extraOverrides: [
      exportAuditDaoProvider.overrideWith(
          (ref) => _ErrorAuditDao(ref.read(dbProvider))),
    ]);
    await db.setMeta('hibp_emails', '["a@example.com"]');
  });

  tearDown(() async {
    c.dispose();
    await db.close();
  });

  Widget wrap(Widget child) => UncontrolledProviderScope(
        container: c,
        child: testApp(Scaffold(body: SingleChildScrollView(child: child))),
      );

  testWidgets('PrivacySection HIBP 网络异常：不静默、报错误文案（CR-B2-001）',
      (tester) async {
    await tester.pumpWidget(wrap(PrivacySection(
        hibpKeyOverride: 'test-key',
        hibpClientFactory: (_) => _ThrowingHibp())));
    await tester.pumpAndSettle();

    final btn = find.text('检查全部邮箱');
    await tester.ensureVisible(btn);
    await tester.tap(btn);
    await tester.pump(); // SnackBar 起始
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('网络炸了'), findsOneWidget,
        reason: '非 HibpException 网络错误必须显式报错（修复前静默穿透）');
  });

  testWidgets('导出审计流错误：显示错误态而非无限转圈（CR-B2-008）',
      (tester) async {
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: testApp(Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: TextButton(
              onPressed: () => showExportAudit(ctx),
              child: const Text('open'),
            ),
          ),
        ),
      )),
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('审计流坏了'), findsOneWidget,
        reason: '流错误必须显示错误态（修复前永久转圈）');
  });
}
