import 'package:flutter/material.dart';

import '../../insight/insight_section.dart';
import '../../../core/config.dart';
import '../../../l10n/app_localizations.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../import/import_page.dart';
import '../category_hub.dart' show CategoryHub, CategoryHubScope;
import '../../ledger/accounts_section.dart';
import '../../ledger/providers.dart';
import '../../ledger/ledger_filter.dart' show LedgerPeriod;
import '../../settings/layout_prefs.dart' show prefsChangesProvider;
import '../../../core/domain_layout.dart' show saveLastTab;
import '../../settings/locale_provider.dart';
import '../../../settings/theme_provider.dart';
import '../../sync/meta_keys.dart' show kMetaBellEnabled, kMetaBellStyle;
import '../../../core/notify/bell_channel.dart';
import '../cloud_backup_section.dart';
import '../account_section.dart' show AccountSection, warningTextOf;
import '../../sync/sync_providers.dart' show syncNotifierProvider;
import '../../trash/providers.dart';
import '../../trash/trash_page.dart';
import '../../manage/entitlement_section.dart';
import '../../manage/storage_usage_section.dart';
import '../../groups/groups_page.dart';
import '../../help/help_section.dart';
import '../../help/help_footer_info.dart';
import '../export_section.dart';
import '../privacy_section.dart';
import '../../sync/auto_lock_section.dart' show AutoLockSection;
import '../screenshot_section.dart';
import '../../../core/theme.dart';
import '../../../data/entities.dart' show Book;
import '../../../data/seed.dart' show resetSeedLang;
import '../../../core/seed_locale.dart' show seedLang;
import '../../../core/ui.dart'
    show
        AppListTile,
        ManageGroupCard,
        AddRowTile,
        promptNewName,
        showActionSheet,
        confirmDangerous,
        showAppSnackBar;

/// 管理子区（交互 P1 拍板③：tab 内子壳拆解——导航位不动，先降深度）。
/// null=根列表；七区 id 见 [ManagePage.sectionIds]。命令面板/隐私首问深链写此值。
final manageSectionProvider = StateProvider<String?>((ref) => null);

// （manageSectionTitle 已撤——2026-10-16 验收批复活为
// ManagePage.sectionTitle：顶栏显示当前子区名（项目决策：子页标题=当前页
// 自述，域直达/设置中心子壳统一；组图标随组行内联不变））

/// 新增按钮位置偏好（v13 统一律正式化·P4a）：meta `fab_left`，壳 FAB
/// 即时跟随（'1'=左下·左利手；缺省=右下·右利手）
final fabLeftProvider = FutureProvider<bool>((ref) async {
  ref.watch(prefsChangesProvider);
  return await ref.watch(dbProvider).getMeta('fab_left') == '1';
});

class ManagePage extends ConsumerWidget {
  const ManagePage({super.key, this.initialSection});

  /// 域直达模式（2026-10-09 统一验收批①）：固定渲染指定区（无根列表/
  /// 子壳状态切换——域 gear 进来，宿主 AppBar 返回=pop 回域页）。
  /// null=设置中心完整模式（根列表+子壳）。
  final String? initialSection;

  /// 子区 id 常量（命令面板深链 / 测试锚点用；顺序=根列表展示序）。  /// 2026-09-18 IA 重构（项目决策）：原「数据与安全」一锅炖拆为
  /// 「账号与同步」（我是谁/设备怎么连）+「加密与备份」（数据怎么被保护）；
  /// 「家庭共享」升根入口（原埋安全区两层深）；「清空本机数据」归数据主权
  /// （销毁类操作混在同步动作里是旧混乱根源之一）；「账户」更名「记账账户」
  /// （与「账号」消歧）。
  // 2026-09-21 IA 大整顿（项目决策）：账号→数据管理→智能与隐私→记账→
  // 家庭共享→偏好→帮助中心；立即同步/锁定为管理页顶部常驻按钮
  static const sectionIds = [
    // 四组重划（2026-10-13）：me/account_data/data/look_ai/about + 域直达
    // + 旧区 id 兼容（深链/测试写入旧值经 _normalizeSection 归一渲染；
    // sharing=推路由）
    'me', 'account_data', 'data', 'look_ai', 'about', 'help', 'security',
    'account', 'safety', 'privacy', 'subscription', 'prefs', 'ai', 'smart',
    'ledger', 'books', 'ledger_accounts', 'ledger_cats',
    'items_cats', 'health_cats', 'sharing',
  ];

  /// 根列表中走整页推路由的特殊入口（家庭共享=组管理页自身有二级推栈，
  /// 嵌子壳会破坏其内部导航——根入口直推，语义等同旧入口但少一层）
  static const _pushRouteSections = {'sharing'};

  /// 子区标题（2026-10-16 验收批复活）：设置中心子壳与域直达统一显示
  /// 当前子区名（此前子壳恒显「管理」=显示上级，项目决策统一改当前页）
  static String sectionTitle(String id, AppLocalizations l10n) => switch (id) {
    'account_data' => l10n.setGroupMe,
    'data' => l10n.setGroupMyData,
    'ai' => l10n.setGroupSmart,
    'prefs' => l10n.setGroupLook,
    'help' => l10n.setGroupAbout,
    'security' => l10n.setGroupSecurity, // 2026-12-07 负责人 IA 批②：安全与行为组
    'ledger' => l10n.sectionBooks,
    'ledger_accounts' => l10n.accountsSectionTitle,
    'ledger_cats' => l10n.sectionCategories,
    'items_cats' => l10n.itemsDomainCats,
    'health_cats' => l10n.healthDomainCats,
    _ => l10n.navManage, // 兼容旧深链 id：兜底「管理」
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // 域直达模式（initialSection）：固定区渲染，无根/子壳状态——宿主
    // AppBar 返回=pop 回域页
    if (initialSection != null) {
      return ListView(
        children: [
          ..._sectionChildren(context, ref, l10n, initialSection!),
          SizedBox(height: pageBottomPad()),
        ],
      );
    }
    final section = ref.watch(manageSectionProvider);
    // 审查 CR-B2-013：'sharing' 走整页推路由（见 _pushRouteSections），不得
    // 进入子壳——原判定只查 sectionIds，深链/未来改动写入 'sharing' 会落
    // _sectionChildren 的 default 分支，以「家庭共享」标题渲染分类中心。
    // 2026-10-09 统一验收批：区页去自建 Scaffold/AppBar（宿主
    // SettingsCenterPage 统一顶栏——双返回箭头重复累赘实锚）
    if (section != null &&
        sectionIds.contains(section) &&
        !_pushRouteSections.contains(section)) {
      return PopScope(
        // 子区内系统返回=回根列表（非路由 pop——页内子壳不整页退出）
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) ref.read(manageSectionProvider.notifier).state = null;
        },
        child: ListView(
          children: [
            ..._sectionChildren(context, ref, l10n, section),
            SizedBox(height: pageBottomPad()),
          ],
        ),
      );
    }
    // 根列表：顶部常驻高频动作（立即同步/锁定）+ 六组入口 + 构建标识
    // （2026-09-21 IA 整顿批：同步/锁定从区内提出为页面级按钮）
    final syncState = ref.watch(syncNotifierProvider);
    return ListView(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            sectionPadding(),
            formGap(),
            sectionPadding(),
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: syncState.running
                          ? null
                          : () =>
                                ref.read(syncNotifierProvider.notifier).sync(),
                      icon: const Icon(Icons.sync),
                      label: Text(l10n.syncNow),
                    ),
                  ),
                  // 七轮：锁定钮撤——已提全局条顶栏（管理内保留=双入口冗余）
                ],
              ),
              if (syncState.warning != null)
                Padding(
                  padding: EdgeInsets.only(top: fineGap()),
                  child: Text(
                    warningTextOf(l10n, syncState),
                    style: textNotice(context),
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: tightGap()),
        // P4a 根列表=IA 六组卡（2026-10-09 统一验收批修订）：
        // 记账区行删（记账域 gear 唯一入口）；订阅管理入账号与数据组
        // （物品 gear 误放修正）；应急包升应急与安全组一级行（原埋智能
        // 与隐私·隐私防线下两层）；FAB 位置并外观组（"新增"加引号防歧
        // 义——用户反馈④）；「偏好」行名保留=根列表稳定锚
        // P4b（2026-10-12 项目决策）：六组正式组页
        // 四组重划（2026-10-13 项目决策 ABC 全做）：我 / 我的数据 /
        // 外观与 AI / 关于——「账号与数据」双语义拆开（账号管理 vs 数据
        // 管理）、应急与安全组撤（应急包归物品域后名不副实，隐私防线/
        // 迁移归数据组）、订阅组并入「我」组。旧深链 id 分流映射见
        // _normalizeSection。组 id 沿用（account_data/data/look_ai）减少
        // 深链破坏。
        // 五组（2026-10-13 二轮验收修订：用户反馈——「我/我的数据」措辞
        // 奇怪→「账户/数据」；「外观与 AI」差异过大强拆两组；「关于」组
        // 与组内关于页重名→「帮助中心」）。结构=四组重划的内容归位不变
        // （数据组纯数据语义/账户组=账号+家庭+订阅），仅组名与分组粒度修订
        // 六栏（五轮验收重排：账户/数据/共享/智能/外观/帮助中心——用户
        // 拍板顺序；家庭共享行居数据后智能前）
        _group(context, ref, l10n.setGroupMe, [
          (Icons.person_outline, l10n.setGroupMe, 'account_data'),
        ], showHeader: false),
        _group(context, ref, l10n.setGroupMyData, [
          (Icons.inventory_2_outlined, l10n.setGroupMyData, 'data'),
        ], showHeader: false),
        // 家庭共享一级栏目（三轮：自账户组页升根列表直行；五轮序=第三位）
        // 验收批 2026-10-18：手写 Material 卡（默认 surface 色）与其他组卡
        // （surfaceContainerHigh）色差实锚——收敛 ManageGroupCard 统一件
        Padding(
          padding: EdgeInsets.only(top: tightGap()),
          child: ManageGroupCard(
            showHeader: false,
            children: [
              AppListTile(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: tightGap() + 2,
                ),
                icon: Icons.family_restroom_outlined,
                title: l10n.groupSectionTitle,
                titleStyle: const TextStyle(fontWeight: FontWeight.w600),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const GroupsPage()),
                ),
              ),
            ],
          ),
        ),
        _group(context, ref, l10n.setGroupSmart, [
          (Icons.auto_awesome_outlined, l10n.setGroupSmart, 'ai'),
        ], showHeader: false),
        // 2026-12-07 负责人 IA 批②：安全与行为组（七栏）——自动锁定/
        // 允许截屏/生物识别自「账户」与「数据」组移入（安全行为语义独立
        // 成组；负责人拍板「放账户/数据下不合适」）
        _group(context, ref, l10n.setGroupSecurity, [
          (Icons.shield_outlined, l10n.setGroupSecurity, 'security'),
        ], showHeader: false),
        _group(context, ref, l10n.setGroupLook, [
          (Icons.tune, l10n.setGroupLook, 'prefs'),
        ], showHeader: false),
        _group(context, ref, l10n.setGroupAbout, [
          (Icons.help_outline, l10n.setGroupAbout, 'help'),
        ], showHeader: false),
        // 六轮：版本/服务器信息上提管理根（帮助中心组页再上提一级）；
        // 七轮：删旧灰 build 行（与 HelpFooterInfo 重复）
        const HelpFooterInfo(),
        SizedBox(height: pageBottomPad()),
      ],
    );
  }

  /// 组卡（UI 重构二期批1 · 2026-10-17：ManageGroupCard 统一件——原型
  /// proto_settings `_group` 正式版正式化；token 色单源+行分隔 indent 64）
  Widget _group(
    BuildContext context,
    WidgetRef ref,
    String title,
    List<(IconData, String, String)> rows, {
    bool showHeader = true,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: tightGap()),
      child: ManageGroupCard(
        title: title,
        showHeader: showHeader,
        children: [
          for (final r in rows)
            AppListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: tightGap() + 2),
              icon: r.$1,
              title: r.$2,
              titleStyle: const TextStyle(fontWeight: FontWeight.w600),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                final id = r.$3;
                if (_pushRouteSections.contains(id)) {
                  // 家庭共享：整页推路由（组管理页有自身二级推栈）
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const GroupsPage()),
                  );
                  return;
                }
                ref.read(manageSectionProvider.notifier).state = id;
              },
            ),
        ],
      ),
    );
  }

  /// 周起点偏好 tile（2026-11-07）：SegmentedButton 周一/周日——
  /// 改后即时生效（LedgerPeriod.weekStart 静态 + meta 持久化）
  Widget _weekStartTile(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final current = LedgerPeriod.weekStart;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      title: Text(l10n.prefWeekStart),
      subtitle: Text(
          current == 1 ? l10n.prefWeekStartMon : l10n.prefWeekStartSun,
          style: textCaption(context)),
      trailing: SegmentedButton<int>(
        segments: [
          ButtonSegment(value: 1, label: Text(l10n.prefWeekStartMon)),
          ButtonSegment(value: 7, label: Text(l10n.prefWeekStartSun)),
        ],
        selected: {current},
        onSelectionChanged: (s) async {
          LedgerPeriod.weekStart = s.first;
          ref.read(dbProvider).setMeta('ledger_week_start', '${s.first}');
        },
      ),
    );
  }

  /// 「"新增"按钮位置」偏好子项 tile（开关=左下·左利手；关=右下默认；
  /// meta `fab_left` 持久化，壳 FAB 即时跟随）
  Widget _fabPosTile(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final fabLeft = ref.watch(fabLeftProvider).valueOrNull ?? false;
    // 批1 收尾：tile 去 contentPadding（外观区统一卡内行）
    return SwitchListTile(
      secondary: const Icon(Icons.touch_app_outlined),
      title: Text(l10n.setFabPos),
      subtitle: Text(l10n.setFabLeftHint, style: textCaption(context)),
      value: fabLeft,
      onChanged: (v) async {
        await ref.read(dbProvider).setMeta('fab_left', v ? '1' : '0');
        ref.invalidate(fabLeftProvider);
      },
    );
  }

  /// 各子区内容（2026-09-18 IA 重构：按用户心智重切，见 [sectionIds] 注）
  /// 区 id 归一（四组重划 2026-10-13：旧深链/测试锚分流到新四组）
  static String _normalizeSection(String id) => switch (id) {
    'account' || 'me' || 'subscription' => 'account_data', // 订阅入账户组
    'safety' || 'privacy' => 'security', // 2026-12-07 IA 批②：隐私防线移安全与行为组
        'look_ai' || 'smart' => 'ai', // 二轮拆组遗留归智能组（洞察）
    _ => id,
  };

  List<Widget> _sectionChildren(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    String id,
  ) {
    // P4b（2026-10-12 项目决策）：六组正式组页——旧区 id 归一映射
    switch (_normalizeSection(id)) {
      case 'security':
        // 安全与行为组页（2026-12-07 IA 批②修订）：自动锁定（含生物识别）
        // /允许截屏（独立卡——负责人批「埋隐私防线里易被忽视」）/隐私防线
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: const AutoLockSection(),
          ),
          const ScreenshotSection(),
          Padding(
            padding: EdgeInsets.only(top: tightGap()),
            child: const PrivacySection(),
          ),
        ];
      case 'prefs':
        // 外观组页（二轮拆组：外观与 AI 分立——差异大不合组）
        // UI 重构二期批1 收尾（2026-10-17）：五 tile 散铺 → 一张无头
        // ManageGroupCard（行间自动分隔线；tile 去 contentPadding 由卡统一）
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: ManageGroupCard(
              showHeader: false,
              children: [
                _languageSection(context, ref),
                // 重建预置数据（2026-12-06 恢复被删入口：种子语言错了/换语言
                // 后——按当前语言重建预置名；11-21 删它因误触覆盖，本版加
                // 确认弹层（resetSeedLang 保守规则：改过名的预置不动）
                _seedResetTile(context, ref),
                _themeSection(context, ref),
                _bellSwitchTile(context, ref),
                // 周起点（2026-11-07 记账域重构批）：中文默认周一/其他
                // 周日；偏好覆盖——记账域概览/明细期间系统用
                _weekStartTile(context, ref),
                // "新增"按钮位置（2026-10-09 统一验收批④：偏好子项——
                // 开关=左下·左利手；关=右下默认）
                _fabPosTile(context, ref),
              ],
            ),
          ),
        ];
      case 'smart':
      case 'ai':
      case 'look_ai':
        // 智能组页（洞察——纯本地规则引擎，零出口）
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: const InsightSection(),
          ),
        ];
      case 'account':
      case 'me':
      case 'account_data':
        // 「账户」组页（三轮修订：家庭共享升根列表一级栏目——组页内行撤）
        // UI 重构二期批1 收尾（2026-10-17）：_subHeader(setGroupSub) 撤——
        // 双层头收敛为 EntitlementSection 卡头一层；订阅管理行并卡尾
        return [
          // 2026-12-07 负责人 IA 批②修订：会员与配额提为账户组**第一卡**
          //（负责人拍板「放到账号状态前面」——档位信息是用户进账户页
          // 最常看的，前置减少滚动）
          const EntitlementSection(),
          Padding(
            padding: EdgeInsets.only(top: tightGap()),
            child: const AccountSection(),
          ),
        ];
      case 'data':
      case 'safety':
      case 'privacy':
        // 「我的数据」组页（四组重划 2026-10-13）：云备份/数据主权（导入
        // 导出审计）/回收站/迁移/隐私防线——应急包唯一入口在物品域（批③
        // 拍板+入口唯一性双锁 kit_entry_uniqueness_test）
        // UI 重构二期批1（2026-10-17）：散 tile 块套 ManageGroupCard 统一件；
        // 云备份块外层 _subHeader 撤（卡头自带——双层头收敛）
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: const CloudBackupSection(),
          ),
          ManageGroupCard(
            title: l10n.dataImportTitle,
            children: [
              AppListTile(
                icon: Icons.upload_file_outlined,
                title: l10n.dataImportTile,
                subtitle: Text(
                  l10n.dataImportSub,
                  style: TextStyle(fontSize: fontSizeXs()),
                ),
                onTap: () => openImportPage(context),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(top: tightGap()),
            child: ManageGroupCard(
              title: l10n.dataExportTitle,
              children: [_exportEntry(context), _exportAuditEntry(context)],
            ),
          ),
          // 十三轮收敛（项目决策）：全量「已删除」与四域分域回收站 90% 冗余
          // 撤掉（在哪删的去哪找——四域齿轮就近找回）；此处直达全域版独有
          // 的冲突历史（LWW 败者留档），入口名实相符
          Padding(
            padding: EdgeInsets.only(top: tightGap()),
            child: ManageGroupCard(
              title: l10n.trashTabConflicts,
              children: [_conflictHistoryEntry(context, ref)],
            ),
          ),
          // 存储用量（2026-10-15 项目决策）：本机+云端占一眼看全
          const StorageUsageSection(),
          // 数据迁移（与导入导出语义相邻）
        ];
      case 'items_cats':
        // 物品分类与位置（同批②：物品 kind 分类+位置词典——域 gear 直达）
        // 批1 收尾：_subHeader 双层头撤（AppBar 已显区名）；chips 自带头
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: const CategoryHub(scope: CategoryHubScope.items),
          ),
        ];
      case 'health_cats':
        // 健康种类（同批②：检查/指标种类——域 gear 直达）
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: const CategoryHub(scope: CategoryHubScope.health),
          ),
        ];
      case 'ledger':
      case 'books':
        // 记账三件拆分直达（九轮：对象性质不同——账本=切换语境/资金账户=
        // 配置/分类=日常维护，用户意图单一，直达少滚；原三块合一页长滚动
        // 实锚。菜单三项=规则序管理类并列）
        // 批1 收尾：_subHeader 收敛为卡头；行去 contentPadding 由卡统一
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: ManageGroupCard(
              title: l10n.sectionBooks,
              children: _booksBlock(context, ref),
            ),
          ),
        ];
      case 'ledger_accounts':
        // 批1 收尾：_subHeader 撤——AccountsSection 内部文字头已收敛为卡头
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: const AccountsSection(),
          ),
        ];
      case 'ledger_cats':
        // 批1 收尾：_subHeader 双层头撤（AppBar 已显「分类」）
        return [
          Padding(
            padding: EdgeInsets.only(top: rowGap()),
            child: const CategoryHub(scope: CategoryHubScope.ledger),
          ),
        ];
      case 'help':
      case 'about':
        // 帮助中心组页（五轮：关于页撤——版本/服务器信息上提组页尾横线后
        // 直接显示，正常色可读；原灰 build 行+两层关于页均撤）
        return [const HelpSection()];
      default:
        // 分类中心（2026-09-12 拍板：子 tab 统一管理记账/物品各种类/检查
        // 种类/指标种类；字典型种类 user_prefs 可同步；＋新种类=新物品 kind）
        return [const CategoryHub()];
    }
  }

  /// 账本块（2026-09-21 合并批自原独立区迁入）
  /// 验收批 2026-10-18：行尾长按菜单加改名/删除（此前已存在账本无任何
  /// 管理功能——用户验收实锚）；删除=软删行，流水不删不迁（会计准则）
  List<Widget> _booksBlock(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final books = ref.watch(booksProvider).valueOrNull ?? const [];
    // current 撤（2026-11-07：trailing 改 status 开关，选中标记不再走 current）
    return [
      for (final b in books)
        AppListTile(
          icon: b.groupId != null
              ? Icons.family_restroom_outlined
              : Icons.menu_book_outlined,
          title: b.name + (b.status == 'hidden' ? '（${l10n.bookHidden}）' : ''),
          subtitle: Text(
            b.groupId != null
                ? '${b.currency} · ${l10n.bookSharedTooltip}'
                : b.currency,
            style: textCaption(context),
          ),
          // 2026-11-07 负责人定档：开启/关闭（彻底不可用）+显示/隐藏
          // （浏览不进记账可选）双开关；关闭必隐藏
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            if (b.status != 'off')
              IconButton(
                icon: Icon(
                  b.status == 'hidden'
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 18,
                ),
                tooltip: b.status == 'hidden' ? l10n.bookShow : l10n.bookHide,
                onPressed: () => _setBookStatus(
                    ref, b, b.status == 'hidden' ? 'on' : 'hidden'),
              ),
            Switch(
              value: b.status != 'off',
              onChanged: (v) => _setBookStatus(ref, b, v ? 'on' : 'off'),
            ),
          ]),
          onTap: b.status == 'off'
              ? null
              : () =>
                  ref.read(selectedBookUuidProvider.notifier).state = b.uuid,
          onLongPress: () => _bookActions(context, ref, b),
        ),
      AddRowTile(label: l10n.newBook, onTap: () => _addBook(context, ref)),
    ];
  }

  Future<void> _setBookStatus(WidgetRef ref, Book b, String status) async {
    await ref.read(daoProvider).setBookStatus(b.uuid, status);
    ref.invalidate(booksProvider);
  }

  /// 账本行操作（长按菜单：改名/删除——共享账本无删除权）
  Future<void> _bookActions(BuildContext context, WidgetRef ref, Book b) async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showActionSheet<String>(
      context,
      actions: [
        ('rename', Icons.edit_outlined, l10n.rename, danger: false),
        if (b.groupId == null)
          ('delete', Icons.delete_outline, l10n.bookDeleteEntry, danger: true),
      ],
    );
    if (action == null || !context.mounted) return;
    if (action == 'rename') {
      final name = await promptNewName(
        context,
        title: l10n.rename,
        label: l10n.newBookHint,
        initial: b.name,
      );
      if (name == null || name == b.name) return;
      await ref.read(daoProvider).renameBook(b.uuid, name);
      return;
    }
    if (action == 'delete') {
      final ok = await confirmDangerous(
        context,
        title: l10n.bookDeleteEntry,
        message: l10n.bookDeleteConfirm,
        confirmLabel: l10n.bookDeleteEntry,
      );
      if (!ok) return;
      await ref.read(daoProvider).deleteBook(b.uuid);
      // 选中被删账本 → 清选择回落首个（currentBook 自愈）
      if (ref.read(selectedBookUuidProvider) == b.uuid) {
        ref.read(selectedBookUuidProvider.notifier).state = null;
      }
    }
  }

  /// 清空本机数据 tile 已撤（2026-09-23 三轮 E：统一到账号区「恢复出厂」）

  /// 冲突历史入口（2026-09-04 建回收站入口；十三轮收敛改现名——直达全域
  /// 版独有的冲突 tab；全量「已删除」浏览撤冗余，就近找回走四域齿轮）
  Widget _conflictHistoryEntry(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    // CR-B2-004 同款纪律：入口只取条数——轻量 COUNT 流（不拉全量 payload）
    final count = ref.watch(conflictsCountProvider).valueOrNull ?? 0;
    return ListTile(
      leading: const Icon(Icons.history_toggle_off),
      title: Text(l10n.trashTabConflicts),
      subtitle: Text(
        count == 0 ? l10n.conflictSub : l10n.trashCount('$count'),
        style: textCaption(context),
      ),
      onTap: () =>
          Navigator.of(context)
              .push(MaterialPageRoute<void>(builder: (_) => const TrashPage())),
    );
  }

  /// 数据导出入口（P2.5 S1.1/S1.2
  Widget _exportEntry(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(Icons.file_download_outlined),
      title: Text(l10n.exportEntry),
      subtitle: Text(l10n.exportEntrySub, style: textCaption(context)),
      onTap: () => showExportWizard(context),
    );
  }

  /// 导出审计入口（S1.2：数据出口留痕，可查看可清除）
  Widget _exportAuditEntry(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
      leading: const Icon(Icons.receipt_long_outlined),
      title: Text(l10n.exportAuditEntry),
      subtitle: Text(l10n.exportAuditEntrySub, style: textCaption(context)),
      onTap: () => showExportAudit(context),
    );
  }

  /// 语言选择（2026-09-01 i18n）：默认跟随系统；中文/English 已翻译，
  /// 法/阿拉伯/西语占位（选中后暂显英文）。
  /// 每项带视觉标识（2026-09-01 用户反馈：纯文字跨语言用户看不懂、切错难切回）：
  /// 跟随系统=显示器图标；语种=圆角徽章（语言标识，零字体依赖且避开地区争议）。

  /// 清空本机数据（危险）：软删全域数据+照片文件+meta 偏好——服务器数据不动
  /// （E2EE 用户服务器只有密文；明文同步用户需另行在服务器清理）
  /// 主题选择（2026-09-11 UI 重设计 P1）：四模式，选择持久化=用户数据
  Widget _themeSection(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final mode = ref.watch(themeModeProvider);
    String label(AppThemeMode m) => switch (m) {
      AppThemeMode.auto => l10n.themeAuto,
      AppThemeMode.classic => l10n.themeClassic,
      AppThemeMode.light => l10n.themeLight,
      AppThemeMode.ink => l10n.themeInk,
      AppThemeMode.celadon => l10n.themeCeladon,
    };
    return ListTile(
    contentPadding: EdgeInsets.zero, // 2026-12-07 边距治本：卡内 tile 统一零内衬（同周起点/铃铛/FAB 口径）
      leading: const Icon(Icons.palette_outlined),
      title: Text(l10n.themeTitle),
      subtitle: Text(label(mode)),
      onTap: () async {
        final picked = await showDialog<AppThemeMode>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text(l10n.themeTitle),
            // SimpleDialogOption 可点列表（2026-09-11：RadioListTile 语义不导出，
            // web 自动化/无障碍点不到——语言节同款待后续统一改）
            children: [
              for (final m in AppThemeMode.values)
                SimpleDialogOption(
                  onPressed: () => Navigator.pop(ctx, m),
                  child: Row(
                    children: [
                      Icon(
                        m == mode ? Icons.check_circle : Icons.circle_outlined,
                        size: fontSizeTitle(),
                        color: m == mode ? null : context.tokens.textTertiary,
                      ),
                      SizedBox(width: rowGap()),
                      Text(label(m)),
                    ],
                  ),
                ),
            ],
          ),
        );
        if (picked != null) {
          await ref.read(themeModeProvider.notifier).set(picked);
        }
      },
    );
  }

  /// 提醒铃声开关（2026-09-10 MIUI 渠道声劫持治本）：控制 NotifyService 挂通知
  /// 时是否平行挂原生 USAGE_ALARM 铃声闹钟。切关立即全清已挂铃声。
  Widget _bellSwitchTile(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final on = ref.watch(_bellEnabledProvider).valueOrNull ?? true; // 缺省开
    // 批1 收尾：tile 去 contentPadding（外观区统一卡内行）
    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_active_outlined),
          title: Text(l10n.bellSwitchTitle),
          subtitle: Text(l10n.bellSwitchSubtitle),
          value: on,
          onChanged: (v) async {
            await ref.read(dbProvider).setMeta(kMetaBellEnabled, v ? '1' : '0');
            ref.invalidate(_bellEnabledProvider);
            if (!v) {
              // 渠道声不可变时代遗留的已挂铃声闹钟立即失效
              await BellChannel.cancelAll();
            }
          },
        ),
        if (on) _bellStyleTile(context, ref),
      ],
    );
  }

  /// 铃声音色选择（2026-09-11）：默认马林巴；选中写原生 prefs+Dart meta 双落；
  /// 点击即试听（前台 2.5s 预览，仅 Android）。
  Widget _bellStyleTile(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final style =
        ref.watch(_bellStyleProvider).valueOrNull ?? kDefaultBellStyle;
    final label = bellStyles
        .firstWhere((s) => s.$1 == style, orElse: () => bellStyles.first)
        .$2(l10n);
    return ListTile(
      leading: const Icon(Icons.music_note_outlined),
      title: Text(l10n.bellStyleTitle),
      subtitle: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        final picked = await showDialog<String>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text(l10n.bellStyleTitle),
            children: [
              for (final (rawName, labelOf) in bellStyles)
                AppListTile(
                  title: labelOf(l10n),
                  icon: style == rawName
                      ? Icons.check_circle
                      : Icons.circle_outlined,
                  iconSize: fontSizeTitle(),
                  iconColor: style == rawName
                      ? null
                      : context.tokens.textTertiary,
                  // 独立试听按钮（2026-09-11 用户需求：不选中也能试听）
                  trailing: IconButton(
                    tooltip: l10n.bellPreview,
                    icon: const Icon(Icons.volume_up_outlined),
                    onPressed: () => BellChannel.preview(rawName),
                  ),
                  onTap: () => Navigator.pop(ctx, rawName),
                ),
            ],
          ),
        );
        if (picked == null) return;
        await ref.read(dbProvider).setMeta(kMetaBellStyle, picked);
        await BellChannel.setStyle(picked); // 原生真源
        await BellChannel.preview(picked); // 点选即试听
        ref.invalidate(_bellStyleProvider);
      },
    );
  }

  /// 重建预置数据（按当前语言）——种子英文存量修复入口（2026-12-06：
  /// 注册链 lang 兜底修复只保新账号；存量英文种子经此入口一次性纠正）
  Widget _seedResetTile(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return ListTile(
    contentPadding: EdgeInsets.zero, // 2026-12-07 边距治本：卡内 tile 统一零内衬（同周起点/铃铛/FAB 口径）
      leading: const Icon(Icons.build_circle_outlined),
      title: Text(l10n.seedResetTitle),
      subtitle: Text(l10n.seedResetSub),
      onTap: () async {
        final go = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.seedResetTitle),
            content: Text(l10n.seedResetConfirm),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(l10n.cancel)),
              FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(l10n.admOk)),
            ],
          ),
        );
        if (go != true || !context.mounted) return;
        final db = ref.read(dbProvider);
        final r = await resetSeedLang(db, await seedLang(db));
        if (!context.mounted) return;
        showAppSnackBar(context,
            message: l10n.seedResetDone(r.total), isError: false);
      },
    );
  }

  Widget _languageSection(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = ref.watch(localeProvider);
    return ListTile(
    contentPadding: EdgeInsets.zero, // 2026-12-07 边距治本：卡内 tile 统一零内衬（同周起点/铃铛/FAB 口径）
      leading: const Icon(Icons.translate),
      title: Text(l10n.language),
      subtitle: Text(_languageLabel(l10n, chosen)),
      onTap: () async {
        // await 前取当前生效语言（跨 async gap 不用 context）
        final before = Localizations.localeOf(context).languageCode;
        final picked = await showDialog<String>(
          context: context,
          builder: (ctx) => SimpleDialog(
            title: Text(l10n.language),
            children: [
              RadioGroup<String>(
                groupValue: _codeOf(ref.read(localeProvider)),
                onChanged: (v) => Navigator.pop(ctx, v),
                child: Column(
                  children: [
                    for (final (code, name, translated)
                        in LocaleNotifier.choices)
                      RadioListTile<String>(
                        value: code,
                        secondary: _languageBadge(context, code),
                        title: Text(
                          code == 'system'
                              ? l10n.followSystem
                              : (translated
                                    ? name
                                    : '$name · ${l10n.notTranslated}'),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
        if (picked == null) return;
        // 2026-09-20 修复：'system'（跟随系统）是合法选择——旧守卫把它与
        // 取消对话框混为一谈，导致选了跟随系统后无法切回（实锚）。
        // setByCode('system') 落 meta + state 置 null；预设重置询问仅在
        // 生效语言实际变化时弹（system 的生效语言=平台语言，重建后自见）。
        final resolved = LocaleNotifier.resolve(picked);
        final changed = resolved != null && resolved.languageCode != before;
        await ref.read(localeProvider.notifier).setByCode(picked);
        if (!changed || !context.mounted) return;
      },
    );
  }

  /// 切换语言后询问：是否把未修改的预置数据重置为新语言。
  /// 文案在 dialog builder 内取——此时新语言已生效，保证显示新语言（用户反馈：
  /// 语言切换后自己可能看不懂新语言，重置/暂后按钮用新语言+徽章上下文可回切）。

  /// 语言项视觉标识：跟随系统=显示器；语种=圆角徽章（zh 用汉字"中"，其余语言码）
  Widget _languageBadge(BuildContext context, String code) {
    if (code == 'system') {
      return SizedBox(
        width: langBadgeWidth(),
        height: langBadgeHeight(),
        child: Icon(
          Icons.desktop_windows_outlined,
          size: 24,
          color: context.tokens.textSecondary,
        ),
      );
    }
    const colors = {
      'zh': Color(0xFFDE2910), // 中国红
      'en': Color(0xFF0A3161), // 深蓝
      'fr': Color(0xFF002395), // 法国蓝
      'ar': Color(0xFF006C35), // 沙特绿
      'es': Color(0xFFAA151B), // 西班牙红
    };
    final label = code == 'zh' ? '中' : code.toUpperCase();
    return Container(
      width: langBadgeWidth(),
      height: langBadgeHeight(),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors[code] ?? context.tokens.infoSoft,
        borderRadius: BorderRadius.circular(langBadgeRadius()),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: context.tokens.textOnAccent,
          fontWeight: FontWeight.w700,
          fontSize: fontSizeMd(),
        ),
      ),
    );
  }

  String _codeOf(Locale? locale) => locale?.languageCode ?? 'system';

  String _languageLabel(AppLocalizations l10n, Locale? locale) {
    final code = _codeOf(locale);
    for (final (c, name, translated) in LocaleNotifier.choices) {
      if (c == code) {
        return code == 'system'
            ? l10n.followSystem
            : (translated ? name : '$name · ${l10n.notTranslated}');
      }
    }
    return l10n.followSystem;
  }

  /// 折叠分组（2026-09-06 分组化）：低频管理项归组收纳，默认收起
  /// 数据与安全区内的小节标题（2026-09-17 重排可见化：四块各自有caption）
  /// 区头统一件已退役（批1 收尾 2026-10-17）：_subHeader 双层头全部收敛为
  /// ManageGroupCard 卡头——ManageSectionHeader 无使用者，文件已删。

  Future<void> _addBook(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await promptNewName(
      context,
      title: l10n.newBook,
      label: l10n.newBookHint,
    );
    if (name == null) return;
    final uuid = await ref.read(daoProvider).insertBook(name: name);
    // 验收批 2026-10-19：新建账本后自动切到新账本（用户实锚：建完仍选中
    // 旧账本——FAB 记账/统计都落旧本）；selectedBook+记账格位双写（chips
    // 高亮与统计口径即时联动）
    ref.read(selectedBookUuidProvider.notifier).state = uuid;
    final books = ref.read(booksProvider).valueOrNull ?? const [];
    final idx = books.indexWhere((b) => b.uuid == uuid);
    if (idx >= 0) {
      ref.read(ledgerBookSegProvider.notifier).state = idx + 1;
      saveLastTab(ref.read(dbProvider), 'ledger', uuid);
    }
  }
  // unify U3 拍板④：账本共享入口撤除（_bookMenu 已删）——共享管理全部集中
  // 在 家庭共享→组详情→共享范围目录树；此处仅保留归属徽标展示。
}

/// 铃声开关状态（2026-09-10）：meta `bell_enabled`，缺省=开
final _bellEnabledProvider = FutureProvider<bool>((ref) async {
  return await ref.watch(dbProvider).getMeta(kMetaBellEnabled) != '0';
});

/// 铃声音色状态（2026-09-11）：meta `bell_style`，缺省=马林巴
/// （原生 prefs 是播放真源，此处为 UI 镜像——两处同写于选择时）
final _bellStyleProvider = FutureProvider<String>((ref) async {
  return await ref.watch(dbProvider).getMeta(kMetaBellStyle) ??
      kDefaultBellStyle;
});
