// 真机截图场景集（验收批 2026-10-18：Android 真机 UI 形态回归——
// L1 golden（test VM）测不到真键盘/真弹层/真渲染差异，本层补位；
// 比对在 scripts/device_visual_check.py（Pillow 像素阈值，同 e2e 口径）。
//
// 运行（真机连接态）：
//   flutter drive --driver=test_driver/integration_driver.dart \
//     --target=integration_test/screenshot_test.dart -d <device-id> \
//     --dart-define=SCREENSHOT_MODE=1
//   （SCREENSHOT_MODE=1 跳过全局锁门——真机数据有主口令，冷启动锁门
//   挡驱动实锚；发布构建不传该 define 恒 false 零影响）
// 比对/基线：python3 scripts/device_visual_check.py [--update-baselines]
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:integration_test/integration_test.dart';

import 'package:abscondix/core/env.dart' show kScreenshotMode;
import 'package:abscondix/core/time.dart' show debugNowOverride;
import 'package:abscondix/main.dart' show AbscondixApp;

void main() {
  // 固定时钟（同 golden：2026-10-18）——今天域 hero/表单日期跨日不再漂移
  debugNowOverride = DateTime(2026, 10, 18, 12);
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> shot(String name) async {
    await binding.takeScreenshot(name);
  }

  Future<void> wait2() async {
    // 域切换/弹层动画余量（700ms 时切域未完成就截图实锚——01 拍成旧页）
    await Future<void>.delayed(const Duration(milliseconds: 1500));
  }

  /// 双语锚（模拟器 locale 不定——en/zh 都试；缺则显式报错）。
  /// 幂等双击：冷启动首次 tap 被初始化吞（01 拍成初始页实锚）——第二次
  /// 点击已选中 tab = 无副作用。
  Future<void> tapAny(WidgetTester tester, List<String> keys) async {
    for (final k in keys) {
      final f = find.text(k);
      if (f.evaluate().isNotEmpty) {
        await tester.tap(f.last);
        await Future<void>.delayed(const Duration(milliseconds: 800));
        if (find.text(k).evaluate().isNotEmpty) {
          await tester.tap(find.text(k).last);
        }
        await wait2();
        return;
      }
    }
    throw StateError('tapAny miss: $keys');
  }

  Future<void> tapTooltipAny(WidgetTester tester, List<String> keys) async {
    for (final k in keys) {
      final f = find.byTooltip(k);
      if (f.evaluate().isNotEmpty) {
        await tester.tap(f.last);
        await wait2();
        return;
      }
    }
    throw StateError('tapTooltipAny miss: $keys');
  }

  testWidgets('真机截图场景集：主页×4+域菜单+交易表单+键盘态', (tester) async {
    // 真机截图前置：surface 转 image（takeScreenshot 契约——Android 端
    // 也要求先 convert，否则 StateError；2026-10-25 实锚：曾因插件未注册
    // MissingPluginException 误判为 iOS 专属，根因=MainActivity 未注册
    // integration_test 插件，见彼处注释）。app.main() 必须在 testWidgets
    // 内由 tester 驱动帧（官方示例形态——setUpAll 里调 runApp 首帧=测试
    // 加载页「Test starting...」实锚）
    // PROBE：dart-define 传递核实
    // ignore: avoid_print
    print('[shot] kScreenshotMode=$kScreenshotMode '
        'env=${const String.fromEnvironment('SCREENSHOT_MODE')}');
    await binding.convertFlutterSurfaceToImage();
    // 不跑 app.main()：其 async 初始化链在 integration_test 的 fake async
    // 环境死等（keystore/通知插件真实 IO 回调——实锚）。UI 截图场景自足
    // （数据读/锁门已由 SCREENSHOT_MODE 处置），直挂 AbscondixApp
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container, child: const AbscondixApp()));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // ---- 四域主页（底部导航恒定锚；01=初始页[今天]，记账主页由下方
    // 域内场景覆盖——冷启动首击偶发丢失实锚（观察项）----
    await shot('01_home_initial');
    await tapAny(tester, ['物品', 'Items']);
    await shot('02_home_jiachan');
    await tapAny(tester, ['健康', 'Health']);
    await shot('03_home_health');
    await tapAny(tester, ['事务', 'Today', 'Schedule']);
    await shot('04_home_today');

    // ---- 域齿轮菜单（记账）----
    await tapAny(tester, ['记账', 'Records', 'Ledger']);
    await tapTooltipAny(tester, ['记账设置', 'Ledger settings']);
    await shot('05_domain_menu');
    await tester.tapAt(const Offset(200, 20));
    await wait2();

    // ---- 交易表单（+ 号直开）+ 键盘态 ----
    // 06：截图模式已禁用金额框自动聚焦（软键盘有无随环境抖动——2026-10-19
    // nightly 665/672 双态实锚：有键盘/无键盘两套图来回切）。
    await tapTooltipAny(tester, ['记一笔', 'Add record']);
    await shot('06_sheet_add_txn');
    // 07：固定注入键盘 inset（不依赖模拟器软键盘）。Flutter surface 截图本
    // 就拍不到原生键盘，本场景校验的是 viewInsets 触发的表单布局收缩。
    tester.view.viewInsets =
        FakeViewPadding(bottom: tester.view.devicePixelRatio * 300);
    await wait2();
    await shot('07_sheet_add_txn_kb');
    tester.view.resetViewInsets();
    await wait2();

    // ---- 预算格（第四格，2026-11-07 预算格批）：免责提示条+本期预期+
    // 推演卡（空态）——RecordCard 行与时间轴有数据才现，基线锁空态骨架 ----
    await tapAny(tester, ['预算', 'Budget']);
    await shot('08_ledger_budget');
  });
}
