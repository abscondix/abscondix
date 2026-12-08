/// 更新流程弹层（2026-09-20）：确认→下载→校验→授权→就绪 状态机。
/// 注入 Updater（mock 下载/通道）与目标目录——零网络零平台通道零 path_provider。
library;

import 'dart:io';

import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:abscondix/core/app_info.dart';
import 'package:abscondix/core/updater.dart';
import 'package:abscondix/features/help/update_flow.dart';
import 'package:abscondix/l10n/app_localizations.dart';

/// mock 下载字节与摘要（测试字面量；sha 匹配才可过 B7-004 校验）
final _mockBytes = List<int>.filled(2048, 1);
final _mockSha = sha256.convert(_mockBytes).toString();

void main() {
  Widget host(Widget child, {String? sha}) => MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('zh'),
        home: Scaffold(
          body: Builder(
            builder: (ctx) => Center(
              child: TextButton(
                onPressed: () => showUpdateDialog(
                  ctx,
                  info: AppInfo(
                    appVersion: '9.9.9+99',
                    apkUrl: 'http://mock/apk.bin',
                    apkSha256: sha,
                  ),
                  currentVersion: '1.0.0+1',
                  updater: _MockUpdater(),
                  destDirOverride: () async =>
                      Directory.systemTemp.createTempSync('upd-flow-'),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

  test('CR-B7-006 sha256Of：小文件同步路径摘要正确；≥阈值走 Isolate.run 一致', () async {
    final dir = Directory.systemTemp.createTempSync('sha-test-');
    final small = File('${dir.path}/small.bin')..writeAsBytesSync(_mockBytes);
    expect(await sha256Of(small), _mockSha, reason: '小文件同步路径');

    final bigBytes = List<int>.generate(9 * 1024 * 1024, (i) => i & 0xff);
    final big = File('${dir.path}/big.bin')..writeAsBytesSync(bigBytes);
    expect(await sha256Of(big), sha256.convert(bigBytes).toString(),
        reason: '≥8MiB 走 Isolate.run：摘要一致（主 isolate 不阻塞）');
  });

  testWidgets('确认→下载→就绪→安装（注入链全程）', (tester) async {
    _MockUpdater.installed = false;
    await tester.pumpWidget(host(const SizedBox(), sha: _mockSha));
    Future<void> pumpN(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    await tester.tap(find.text('open'));
    await pumpN(4); // 有界泵（弹层/进度可能含动画，pumpAndSettle 会假死）

    expect(find.textContaining('发现新版本'), findsOneWidget);
    expect(find.text('开始下载'), findsOneWidget);
    await tester.tap(find.text('开始下载'));
    await pumpN(10); // 下载→校验→就绪

    expect(find.textContaining('校验通过'), findsOneWidget, reason: '下载校验完→就绪');
    expect(find.text('安装'), findsOneWidget);
    await tester.tap(find.text('安装'));
    await pumpN(3);
    expect(_MockUpdater.installed, isTrue, reason: '安装通道被调起');
  });

  testWidgets('临时文件名嵌期望 sha——跨版本下载互不续传拼接（2026-12-06 根治实锚）',
      (tester) async {
    // 根因：固定名 abscondix-latest.apk 跨版本残留半文件，Range 续传拼
    // 出损坏包→sha 永不符→「重开再试才好」的反复竞态。修法：文件名嵌
    // 期望 sha 前 8 位——跨版本不同名=物理隔离；同 sha 断网续传保留。
    _MockUpdater.installed = false;
    final dir = Directory.systemTemp.createTempSync('upd-isol-');
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: TextButton(
              onPressed: () => showUpdateDialog(
                ctx,
                info: AppInfo(
                  appVersion: '9.9.9+99',
                  apkUrl: 'http://mock/apk.bin',
                  apkSha256: _mockSha, // 与 mock 字节匹配（下载即成功）
                ),
                currentVersion: '1.0.0+1',
                updater: _MockUpdater(),
                destDirOverride: () async => dir,
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    Future<void> pumpN(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    await tester.tap(find.text('open'));
    await pumpN(4);
    await tester.tap(find.text('开始下载'));
    await pumpN(10);

    expect(find.textContaining('校验通过'), findsOneWidget, reason: '下载链走完');
    // 下载产物文件名嵌期望 sha 前 8 位（updates/ 子目录下）
    final files = Directory('${dir.path}/updates').listSync()
        .whereType<File>().toList();
    expect(files, isNotEmpty);
    expect(files.first.path, contains('abscondix-${_mockSha.substring(0, 8)}'),
        reason: '文件名嵌期望 sha——跨版本即换新文件，旧半文件不参与续传');
    expect(files.first.path, isNot(contains('abscondix-latest')),
        reason: '固定名（跨版本拼接根源）不复存在');
  });

  testWidgets('服务器未登记 sha256 → 拒绝安装并删除安装包（CR-B7-004）', (tester) async {
    _MockUpdater.installed = false;
    await tester.pumpWidget(host(const SizedBox())); // sha 缺省 null
    Future<void> pumpN(int n) async {
      for (var i = 0; i < n; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
    }

    await tester.tap(find.text('open'));
    await pumpN(4);
    await tester.tap(find.text('开始下载'));
    await pumpN(10); // 下载→校验拒绝→错误态

    expect(find.textContaining('未提供安装包校验值'), findsOneWidget,
        reason: '缺 sha=拒绝安装（fail-closed，不再静默跳过校验）');
    expect(find.text('安装'), findsNothing, reason: '不得进入可安装态');
    expect(_MockUpdater.installed, isFalse, reason: '安装通道不得被调起');
    expect(find.text('用浏览器下载'), findsOneWidget,
        reason: 'App 内下载失败/拒绝后给浏览器兜底入口');
  });

  testWidgets('正文恒显最新版本——titleOverride 覆盖标题后仍可见（web 直下实锚）',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('zh'),
      home: Scaffold(
        body: Builder(
          builder: (ctx) => Center(
            child: TextButton(
              // 复刻 web 端「安装包下载」入口：titleOverride 盖掉「发现新版本 X」
              onPressed: () => showUpdateDialog(
                ctx,
                info: const AppInfo(
                  appVersion: '1.9.46+69',
                  apkUrl: 'http://mock/apk.bin',
                  apkSha256: null,
                ),
                currentVersion: '1.9.44+66',
                titleOverride: '安装包（APK）下载',
                updater: _MockUpdater(),
                destDirOverride: () async =>
                    Directory.systemTemp.createTempSync('upd-flow-'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('open'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }

    // 标题被覆盖，最新版号必须仍在正文（2026-10-01 验收后批：旧版只剩
    // 「当前版本 1.9.44」——用户无从得知安装包是否新版）
    expect(find.text('最新版本：1.9.46+69（安装包）'), findsOneWidget,
        reason: '最新版号恒显（加粗行）');
    expect(find.text('当前版本：1.9.44+66'), findsOneWidget, reason: '当前版号仍在');
    expect(find.text('安装包（APK）下载'), findsOneWidget, reason: '覆盖标题不受影响');
  });
}

class _MockUpdater extends Updater {
  static bool installed = false;
  _MockUpdater()
      : super(
          client: MockClient.streaming((req, body) async {
            return http.StreamedResponse(
                http.ByteStream.fromBytes(_mockBytes), 200,
                contentLength: _mockBytes.length);
          }),
          canInstallOverride: () => true,
          installOverride: (p) async => installed = true,
        );
}
