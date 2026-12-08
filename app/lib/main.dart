import 'dart:convert' show jsonDecode;
import 'dart:async' show unawaited;
// ignore: avoid_print

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/rendering.dart' show SemanticsBinding;
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/app_db.dart' show AppDb;
import 'dart:ui' show PlatformDispatcher;
import 'data/seed.dart'
    show seedIfEmpty, seedItemsIfEmpty, ensurePresetData;
import 'features/ledger/ledger_filter.dart' show LedgerPeriod;
import 'features/import/bill_import.dart';
import 'features/ledger/providers.dart' show dbProvider;
import 'features/settings/locale_provider.dart';
import 'features/sync/sync_providers.dart'
    show appContainerProvider, masterKeyProvider;
import 'features/sync/account_flows.dart' show resetE2eeState;
import 'features/sync/auto_lock_providers.dart' show wipeTickProvider;
import 'settings/theme_provider.dart'
    show appThemeDataProvider, themeModeProvider;
import 'l10n/app_localizations.dart';
import 'core/notify/schedule_notify.dart';
import 'core/seed_locale.dart' show seedLang;
import 'core/secure_screen.dart'
    show applySecureDefault, initScreenCaptureGuard,
        screenCapturedNotifier, allowScreenCaptureNotifier;
import 'core/diag_log.dart' show diagLog, installGlobalErrorHandlers;
import 'core/crypto/web_dbk.dart'
    show webDbkStartupPending, webDbkOnGateOpen;
import 'core/crypto/master_key.dart' show MasterKeyStatus;
import 'core/single_tab_guard.dart' show acquireSingleTabLock, onSingleTabLost;
import 'core/env.dart' show kScreenshotMode;
import 'features/help/consent_gate.dart' show ConsentGate;
import 'home_shell.dart' show HomeShell, appLockStateProvider;

/// 事务清单种子（v1.3 N3）：表空播种 6 张预置清单（旅行/急救/考试/搬家/
/// 购物/居家）；uuid 硬编码、两语言同 uuid（同步契约锚点，见 ChecklistDao）。
Future<void> _seedChecklists(AppDb db) async {
  try {
    final raw = await rootBundle.loadString(
        'assets/config/checklist_seeds.json');
    // seedLang（2026-12-06 统一）：跟随系统兜底——原 '?? zh' 对非中文系统
    // 播中文名（与注册链英文种子同源的不同表现）
    final lang = await seedLang(db);
    await db.checklistDao
        .seedIfEmpty(lang: lang, seeds: jsonDecode(raw) as Map<String, dynamic>);
  } catch (e) {
    diagLog.w('seed', '清单种子播种失败（不阻断启动）: $e');
  }
}

Future<void> main() async {
  // ignore: no_leading_underscores_for_local_identifiers
  final bootT0 = DateTime.now();
  // boot 计时（2026-12-06 收编诊断日志：原裸 print release 不可见——
  // 冷启动性能问题用户报障时需可见）
  void boot(String tag) =>
      diagLog.i('boot', '+${DateTime.now().difference(bootT0).inMilliseconds}ms $tag');
  WidgetsFlutterBinding.ensureInitialized();
  // 全局异常兜底（2026-12-06 排障盲区闭环批）：Framework/Dart 双层未捕获
  // 异常全部落诊断日志（release 下原本静默吞掉——大规模用户报障无从查起）
  installGlobalErrorHandlers();
  boot('binding');

  // UI 自测开关（scripts/ui_selftest.py 用）：CanvasKit 下文字画在 canvas、DOM 无文本，
  // 访问 ?semantics 显式启用语义树（aria-label DOM 节点），供 Playwright 断言/交互。
  // 亦兼容屏幕阅读器（带辅助技术的浏览器会自动请求 semantics，无需此参数）。
  if (Uri.base.queryParameters.containsKey('semantics')) {
    SemanticsBinding.instance.ensureSemantics();
  }

  // 单标签锁（2026-10-25 Web Locks 批；2026-11-06 抢占式）：新标签恒持锁
  // （bfcache 冻结页误报根治），被抢占的旧标签=引导页让位+停库隔离。
  // 原生单实例恒放行；无旁路（multi-tab 已移除——负责人 2026-11-08 定档）。
  if (!await acquireSingleTabLock()) {
    return;
  }
  boot('tab-lock');

  // 远程擦除（2026-10-27）：notifier 层 wipe 需要 container 自身——late 声明
  // + 惰性 override（factory 在首次读取时才执行，此时已初始化）。
  late final ProviderContainer container;
  container = ProviderContainer(overrides: [
    appContainerProvider.overrideWith((ref) => container),
  ]);

  // 被抢占隔离（2026-11-06）：失锁=本标签已让位——best-effort 关库，
  // 后台写入源（同步 timer/照片队列）随库关闭一并失效。
  onSingleTabLost = () {
    diagLog.w('tab-lock', '停库隔离触发');
    Future(() async {
      try {
        await container.read(dbProvider).close();
      } catch (_) {/* 已关/未开皆可 */}
    });
  };

  // 系统通知（日程提醒）：初始化失败不阻断启动（提醒是增强功能）。
  // 点通知=打开应用+停止响铃（2026-09-10 铃声通道联动）。
  //（2026-11-13 首启提速批：与词表同移首帧后——首帧前每省一环，
  //  白屏/闪屏期短一截；两者都不影响首屏渲染的数据正确性）
  final postFrame = <Future<void> Function()>[];
  postFrame.add(() async {
    try {
      await SystemNotifyService().initialize();
    } catch (e) {
      diagLog.w('notify', '系统通知初始化失败（不阻断）: $e');
    }
  });

  // 业务词表/种子目录加载（数据与代码分离，2026-09-03）：账单来源词表
  // 全局注入；种子目录由各消费方懒加载（LocationDict/seedIfEmpty）。
  //（2026-11-13 同上移首帧后——记账表单首次打开前完成即可）
  postFrame.add(() async {
    await loadAndSetBillCatalog();
  });

  // 语言恢复完成后再播种（2026-09-01 时序修复）：种子名称依赖 ui_locale
  // （手选 > 系统）；beforeOpen 时刻 meta 未恢复会播错套且无法重播。
  await container.read(localeProvider.notifier).restored;
  boot('locale-restored');
  final db = container.read(dbProvider);
  boot('db-instance');
  // Web at-rest（批次4，2026-10-22）：密文库冷启动判定——**必须先于一切
  // db 触碰**（gate 未放行时任何查询挂起）。锁门期 db 依赖启动段全部
  // 延迟到解锁回调（gate 放行后执行）；明文库/原生平台原链不变。
  final dbkPending = await webDbkStartupPending();
  boot('dbk-pending');
  if (dbkPending) {
    webDbkOnGateOpen(() async {
      // 锁定态库必然播种过（启用前提是有数据），仅做 at-rest 兜底+防截屏恢复
      if (await db.getMeta('e2ee_enabled') == '1') {
        await db.rs.ensureAtRestEncrypted();
      }
      await applySecureDefault(db);
      initScreenCaptureGuard(); // iOS 录屏防护（gate 延迟分支同样初始化）
      // mirror → db 校正（锁门期用的是影子快照）
      container.invalidate(localeProvider);
      container.invalidate(themeModeProvider);
    });
  } else {
    // 八轮白屏根因修复（logcat 实锚）：锁定态下 rs.scan 返回空 → seedIfEmpty
    // 误判空库 → put 被「密钥不可用拒绝明文写入」红线拒 → main 断链 → 白屏。
    // E2EE 已启用=库必然播种过（启用前提是有数据）——冷启动锁定态直接跳过
    // 全部种子（幂等；scan 空判定在锁定态不可信，勿用它判库空）。
    final e2eeOn = await db.getMeta('e2ee_enabled') == '1';
    boot('db-open+meta');
    if (!e2eeOn) {
      // 2026-11-29 iOS 重装白屏实锚：iOS 卸载 App 不清 Keychain——密钥
      // 残留使 masterKey.status=locked，种子明文写被 CR-A1b-003 红线拒
      // → main 断链白屏。全新库（e2ee 未启用）+遗留密钥=孤立残留：
      // canonical 防御重置后继续（真钥可经口令+服务器信封 adopt 恢复，
      // 本机残留无保留价值——与注册/换号链同款幂等守卫）。
      final mk = container.read(masterKeyProvider);
      if (await mk.status() != MasterKeyStatus.notSet) {
        try {
          await resetE2eeState(db, mk);
        } catch (e) {/* hasCipherPayloadRows fail-closed：新库不可能命中 */
          diagLog.w('e2ee', 'iOS 孤立密钥残留重置失败: $e');
        }
      }
      // 2026-12-08 iPhone 装机白屏实锚（第九轮同类）：reset 内 forget 可能
      // 失败被吞（Keychain 残留 locked）→ seedIfEmpty 撞「密钥不可用拒绝
      // 明文写入」红线断链 main→白屏。种子=首启体验优化而非启动必需：
      // 密钥态未归位跳过本轮（幂等，解锁/adopt 后语义不变），且整段兜底
      // ——种子任何失败降级为警告，**永不断链启动**（此为本类白屏根治位）。
      if (await mk.status() != MasterKeyStatus.notSet) {
        diagLog.w('boot', 'E2EE 密钥态未归位（locked 残留），跳过本轮种子');
      } else {
        try {
          await seedIfEmpty(db);
          boot('seed1');
          await seedItemsIfEmpty(db);
          boot('seed2');
          await _seedChecklists(db);
          boot('seed3');
        } catch (e) {
          diagLog.w('boot', '种子写入失败（跳过，不影响启动）: $e');
        }
      }
    }
    // 2026-12-07 预置收敛统一件（分类 v2+成员四分法+旧预置清退——版本化
    // 幂等：ensurePresetRows+seedMembers+清退一体；替换原两段分立调用）
    try {
      await ensurePresetData(db);
      boot('ensurePresetData');
    } catch (e) {/* 收敛失败不阻断启动；解锁钩子会再试 */
      diagLog.w('seed', '预置收敛失败（解锁钩子会再试）: $e');
    }

    // 周起点（2026-11-07 记账域重构批）：用户偏好 > locale 默认
    // （中文=周一；其他=周日——负责人定档）
    {
      final pref = await db.getMeta('ledger_week_start');
      final locale = PlatformDispatcher.instance.locale.toString();
      LedgerPeriod.weekStart = pref != null && pref.isNotEmpty
          ? int.parse(pref)
          : (locale.startsWith('zh') ? 1 : 7);
    }
    // H2 at-rest 落位：E2EE 已启用且 DEK 缓存可用时，把明文 payload 行全量转密文
    // （幂等——正常路径在密钥事件时已转换完毕，这里兜底中断恢复场景）
    if (await db.getMeta('e2ee_enabled') == '1') {
      await db.rs.ensureAtRestEncrypted();
    }
    // 防截屏全局默认（2026-10-22 批次3）：默认禁止（FLAG_SECURE 挂全程），
    // 用户可在设置「允许截屏」放开；仅 Android 原生生效，其他平台 no-op。
    await applySecureDefault(db);
    initScreenCaptureGuard(); // iOS 录屏防护
  }

  boot('pre-runApp');
  // 预设收敛挂解锁钩子（2026-12-07 治本·iPhone 成员清退未生效实锚）：
  // E2EE 已启用设备冷启动跳过种子链（锁定态不可写）——收敛被永久跳过。
  // 解锁态（状态钩子回调）幂等收敛：已收敛（版本相同）零成本跳过。
  container.read(masterKeyProvider).addOnKeyStateChanged(() async {
    try {
      final db2 = container.read(dbProvider);
      if (await db2.masterKey.status() != MasterKeyStatus.unlocked) return;
      await ensurePresetData(db2);
    } catch (e) {/* 收敛失败下次解锁再试（幂等） */
      diagLog.w('seed', '解锁钩子预置收敛失败（下次解锁再试）: $e');
    }
  });
  // 首帧后执行非关键初始化（2026-11-13 首启提速批：通知+词表——
  // 首帧前只留正确性必需链：锁→locale→db 判定→种子）
  WidgetsBinding.instance.addPostFrameCallback((_) {
    boot('first-frame');
    for (final task in postFrame) {
      unawaited(task());
    }
  });
  runApp(UncontrolledProviderScope(container: container, child: const AbscondixApp()));
}

class AbscondixApp extends ConsumerWidget {
  const AbscondixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 擦除后锁门复位（2026-10-28 实锚：吊销自己→擦除清了配置，但
    // appLockStateProvider 缓存旧锁门态→用户输入主口令只会撞「请先配置
    // 服务器」；任何擦除路径都经 wipeToFresh→wipeTick，监听后重读库=
    // 锁门退出回未登录初始态）
    ref.listen(wipeTickProvider, (_, _) {
      ref.invalidate(appLockStateProvider);
    });
    final locale = ref.watch(localeProvider);
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      // locale==null 跟随系统（2026-09-01 i18n：默认系统语言，手选持久化于 meta KV）
      // 截图管线强制中文（2026-10-27 软著材料批：模拟器系统语言不定，
      // 真机截图曾出英文界面——材料全中文口径应一致；kScreenshotMode
      // 仅截图 define 下为 true，发布构建恒 false 零影响）
      locale: kScreenshotMode ? const Locale('zh') : locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // 未知系统语言兜底英文（默认行为是取 supportedLocales 首项=中文，不符合预期）
      localeResolutionCallback: (device, supported) {
        if (device != null) {
          for (final s in supported) {
            if (s.languageCode == device.languageCode) return s;
          }
        }
        return const Locale('en');
      },
      // 主题经 core/theme.dart 构建（2026-09-11 P1：四模式可切换，
      // 选择持久化 meta ui_theme=用户数据；auto 下系统亮度变化重启后生效）
      theme: ref.watch(appThemeDataProvider),
      // iOS 录屏防护遮罩（2026-10-23 批）：screenCapturedNotifier=true 时
      // 全屏遮蔽（MaterialApp.builder 盖一切路由/弹层）。
      builder: (context, child) => ListenableBuilder(
        listenable: Listenable.merge(
            [screenCapturedNotifier, allowScreenCaptureNotifier]),
        builder: (context, _) => Stack(
          children: [
            child ?? const SizedBox.shrink(),
            if (screenCapturedNotifier.value &&
                !allowScreenCaptureNotifier.value)
              Positioned.fill(
                child: Material(
                  color: const Color(0xFF000000),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)?.screenCaptureMask ?? '',
                      style: const TextStyle(color: Color(0xFF9E9E9E)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      home: const ConsentGate(child: HomeShell()),
    );
  }
}
