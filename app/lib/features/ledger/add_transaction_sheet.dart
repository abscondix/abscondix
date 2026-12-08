import 'dart:async' show unawaited;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import '../../core/money.dart';
import '../../core/config.dart';
import '../../core/env.dart' show kScreenshotMode;
import '../../core/time.dart' show appNow;
import '../../l10n/app_localizations.dart';
import '../help/ocr_feedback.dart' show sendOcrFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/fx_rate.dart';
import '../../core/design_tokens.dart' show DtRadius;
import '../../data/entities.dart';
import 'account_providers.dart';
import '../../data/member_dao.dart' show kSelfMemberUuid;
import 'providers.dart';
import 'receipt_scan.dart' show ReceiptScanResult;
import '../groups/providers.dart' show myUserIdProvider;
import '../../core/theme.dart';
import '../../core/ui.dart';
import 'category_picker_sheet.dart';

/// 快速记账底部弹层：金额 / 收支 / 分类 / 日期 / 备注
class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet(
      {super.key, this.prefillAmountCents, this.prefillNote, this.prefillOccurredAt, this.scanReceipt, this.bookUuid,
      this.prefillKind, this.prefillCategoryUuid, this.prefillAccountUuid,
      this.prefillMemberUuid,
      this.closeGuard});

  /// 全屏壳返回守卫（2026-11-12 试点）：initState 绑定 _confirmClose、
  /// dispose 解绑——× / 系统返回与行内取消同管线。
  final FormCloseGuard? closeGuard;

  /// 预填（2026-09-11 扫收据入口）：全 null=手工记账现行为不变
  final int? prefillAmountCents;
  final String? prefillNote;
  final DateTime? prefillOccurredAt;

  /// 转记账预填（2026-11-07 预算格批——预期项「记一笔」）：方向/分类/账户；
  /// 全 null=现行为不变（prefillKind 仅接受 expense|income，其余忽略）
  final String? prefillKind;
  final String? prefillCategoryUuid;
  final String? prefillAccountUuid;

  /// 成员预填（2026-12-06 成员批：转记账/编辑回显）
  final String? prefillMemberUuid;

  /// 落账本（验收批 2026-10-18）：FAB 按记账页账本格位传入；null=回落
  /// 当前账本（selectedBook）。表单内可改选（账本下拉）。
  final String? bookUuid;

  /// 表单内「扫收据」入口（十三轮方案 B：拍照/相册→OCR→**回填当前表单**
  /// =预填语义——+ 号直开表单后就地扫，高频路径零增步）；null=不显示按钮
  /// （平台不支持/入口不挂）。签名收 (context, ref)——表单用自身上下文调用。
  final Future<ReceiptScanResult?> Function(BuildContext, WidgetRef)?
      scanReceipt;

  @override
  ConsumerState<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _amountCtrl = TextEditingController();

  /// 弹层内联校验错误（2026-09-24 普适化统一件，见 core/ui.dart 组注释）：
  /// 本表单是 bottom sheet——SnackBar 挂页面 Scaffold 会被盖住（用户实锚）
  late final _errs = InlineFormErrors(setState);
  final _noteCtrl = TextEditingController();
  String _kind = 'expense';
  String? _categoryUuid;
  String? _accountUuid; // 记账挂账户（spec-currency 切片2；null=未分类资金）
  String? _transferToUuid; // 转账目标账户（kind=transfer 时用）
  final _rateCtrl = TextEditingController(); // 换汇汇率（1 from = X to，可手动调整）
  bool _rateFromDefault = true; // 汇率是否仍是默认值（用户改过则 false）
  late DateTime _occurredAt = appNow();
  // 记账成员（2026-12-06 负责人需求「这笔钱为谁而花」）：null=不指定
  String? _memberUuid;
  // 落账本（验收批 2026-10-18）：格位传入优先，null=当前账本（initState 补）
  String? _bookUuid;

  /// 未保存修改判定（2026-11-12 全屏试点返回管线）：任一输入有内容
  /// 或选择偏离初始空态即视为 dirty——预填（扫收据/转记账）天然命中
  /// （controller 已有文本），符合「预填≠自动记账，退出须确认」语义。
  bool get _dirty =>
      _amountCtrl.text.isNotEmpty ||
      _noteCtrl.text.isNotEmpty ||
      _rateCtrl.text.isNotEmpty ||
      _categoryUuid != null ||
      _accountUuid != null ||
      _transferToUuid != null ||
      _kind != 'expense' ||
      !_rateFromDefault ||
      widget.prefillOccurredAt != null ||
      widget.prefillCategoryUuid != null ||
      widget.prefillAccountUuid != null;

  /// 返回管线（× / 系统返回 / 行内取消共用）：dirty 先确认再关。
  Future<bool> _confirmClose() async {
    if (!_dirty) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(
      context,
      message: l10n.formDiscardChangesHint,
      confirmLabel: l10n.formDiscardChangesConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
  }

  /// 行内取消钮（经守卫管线关壳）。
  Future<void> _requestClose() async {
    if (await _confirmClose()) {
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
    // 扫收据预填（cents→元字符串与手工输入同格式，校对后保存）
    final cents = widget.prefillAmountCents;
    if (cents != null) {
      _amountCtrl.text = formatCents(cents);
    }
    if (widget.prefillNote != null) _noteCtrl.text = widget.prefillNote!;
    if (widget.prefillOccurredAt != null) _occurredAt = widget.prefillOccurredAt!;
    // 转记账预填（2026-11-07 预算格批）：方向/分类/账户——用户核对后
    // 正常保存才落账（预期态隔离律：预填≠自动记账）
    final pk = widget.prefillKind;
    if (pk == 'expense' || pk == 'income') _kind = pk!;
    _categoryUuid = widget.prefillCategoryUuid;
    _accountUuid = widget.prefillAccountUuid;
    // 成员默认=本人（2026-12-07 负责人验收批：不选即本人语义落地——
    // 预填优先，否则默认本人 uuid；预置未播的边缘态下拉回落不指定）
    _memberUuid = widget.prefillMemberUuid ?? kSelfMemberUuid;
    // 落账本默认值：格位传入 > 当前账本（selectedBook）——books 加载竞态
    // 时 valueOrNull 为 null，build 期 watch books 后再兜底一次
    _bookUuid = widget.bookUuid ??
        ref.read(currentBookProvider).valueOrNull?.uuid;
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _rateCtrl.dispose(); // 2026-12-06 UI 深审修复：换汇弹层每次开关漏一个
    super.dispose();
  }

  /// 行内新建账户（统一下拉的 onNew：名 + 默认储蓄类型/CNY；完整编辑在管理页）
  Future<String?> _newAccount() async {
    final l10n = AppLocalizations.of(context)!;
    final name = await promptNewName(context,
        title: l10n.newCategoryInline, label: l10n.accountPicker);
    if (name == null) return null;
    final uuid = await ref.read(accountDaoProvider).insertAccount(
        name: name, kind: 'savings', currency: 'CNY');
    ref.invalidate(accountsProvider);
    return uuid;
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(2000),
      lastDate: appNow(),
    );
    if (d != null && mounted) {
      // 2026-12-06：日期选择保留**已选时刻**（原取 now——先改时间再改日期
      // 会把时间覆盖掉；时刻的默认值在打开表单时已定）
      final cur = _occurredAt;
      setState(() {
        _occurredAt =
            DateTime(d.year, d.month, d.day, cur.hour, cur.minute, cur.second);
      });
    }
  }

  /// 时间字段（时:分——2026-12-06）：默认当前（=打开表单时刻）；选后仅改
  /// 时分（日期不动、秒清零——业务粒度到分）
  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _occurredAt.hour, minute: _occurredAt.minute),
    );
    if (t != null && mounted) {
      final cur = _occurredAt;
      setState(() {
        _occurredAt = DateTime(cur.year, cur.month, cur.day, t.hour, t.minute);
      });
    }
  }

  String _fmtTime(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  /// 行内新建成员（统一下拉 onNew——重名幂等返回既有）
  Future<String?> _newMember() async {
    final l10n = AppLocalizations.of(context)!;
    final name = await promptNewName(context,
        title: l10n.memberPicker, label: l10n.memberNameLabel);
    if (name == null) return null;
    final uuid =
        await ref.read(dbProvider).memberDao.insertMember(name);
    ref.invalidate(membersProvider);
    return uuid;
  }

  /// 行内新建账本（2026-12-07 验收批：+号表单账本下无新建）：名即建
  /// （默认 CNY；完整编辑在管理-记账区）；建后即选+刷新下拉
  Future<String?> _newBook() async {
    final l10n = AppLocalizations.of(context)!;
    final name = await promptNewName(context,
        title: l10n.sectionBooks, label: l10n.newCategoryInline);
    if (name == null) return null;
    final uuid = await ref
        .read(dbProvider)
        .ledgerDao
        .insertBook(name: name.trim());
    ref.invalidate(booksProvider);
    ref.invalidate(currentBookProvider);
    return uuid;
  }

  /// 表单内扫收据（十三轮方案 B）：扫完回填**当前表单**（金额/备注/日期
  /// 覆盖——收据=权威来源；识别不到金额=内联提示人工填，绝不阻断）。
  bool _scanning = false;
  Future<void> _runScan() async {
    if (_scanning) return;
    setState(() => _scanning = true);
    try {
      final r = await widget.scanReceipt!(context, ref);
      if (!mounted || r == null) return; // 取消/异常=静默
      final l10n = AppLocalizations.of(context)!;
      setState(() {
        final cents = r.totalCents;
        if (cents != null) {
          _amountCtrl.text = formatCents(cents);
          _errs.clear('amount');
        } else {
          // 金额是记账刚需（含 OCR 空文本）：内联提示人工填+常驻反馈链接
          //（2026-12-06 UX 修复：原 snackbar 带动作一闪而过不可发现——
          // 链接移至内联错误下方常驻，见表单 scan 错误行）
          _errs.set('scan', l10n.receiptScanNoAmount);
        }
        final noteParts = [
          if (r.merchant != null) r.merchant!,
          if (r.occurredAt != null) '${r.occurredAt!.month}/${r.occurredAt!.day}',
        ];
        if (noteParts.isNotEmpty) _noteCtrl.text = noteParts.join(' ');
        if (r.occurredAt != null) _occurredAt = r.occurredAt!;
      });
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final cents = parseYuanToCents(_amountCtrl.text);
    if (cents == null || cents <= 0) {
      _errs.set('amount', l10n.amountInvalid);
      return;
    }
    final dao = ref.read(daoProvider);
    // 转账模式（2026-09-02 项目决策：明细区像记一笔一样转账，一次转账一条记录）
    if (_kind == 'transfer') {
      if (_accountUuid == null || _transferToUuid == null) {
        _errs.set('accounts', l10n.transferSameAccount);
        return;
      }
      final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
      final fromAcc = accounts.where((a) => a.uuid == _accountUuid).firstOrNull;
      final toAcc = accounts.where((a) => a.uuid == _transferToUuid).firstOrNull;
      int? rate;
      if (fromAcc != null && toAcc != null && fromAcc.currency != toAcc.currency) {
        final parsed = double.tryParse(_rateCtrl.text.trim());
        if (parsed == null || parsed <= 0) {
          _errs.set('rate', l10n.rateInvalid);
          return;
        }
        rate = (parsed * fxRateScale()).round();
      }
      await ref.read(accountDaoProvider).transferBetweenAccounts(
            fromAccountUuid: _accountUuid!,
            toAccountUuid: _transferToUuid!,
            fromAmountCents: cents,
            rateX10000: rate,
            // 拍板 2026-10-05：转账流水落当前选中账本（缺省回落默认）
            bookUuid: _bookUuid ?? ref.read(currentBookProvider).valueOrNull?.uuid,
          );
      if (mounted) Navigator.pop(context);
      return;
    }
    if (_categoryUuid == null) {
      _errs.set('category', l10n.pickCategoryFirst);
      return;
    }
    // 落本（验收批 2026-10-18）：表单选择（格位传入/用户改选）优先 >
    // 当前账本 > 默认账本——三层回落保非空
    String? bookUuid = _bookUuid ??
        ref.read(currentBookProvider).valueOrNull?.uuid;
    bookUuid ??= (await dao.defaultBook())?.uuid;
    final book = (await ref.read(booksProvider.future))
        .where((b) => b.uuid == bookUuid)
        .firstOrNull;
    // 币种随账户（未分类资金=CNY）
    final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
    final acc = accounts.where((a) => a.uuid == _accountUuid).firstOrNull;
    // 保存触觉（2026-09-11 P3：fire-and-forget 不阻塞写库路径；测试/端到端影响零）
    unawaited(HapticFeedback.mediumImpact());
    await dao.insertTransaction(
          bookUuid: book!.uuid,
          categoryUuid: _categoryUuid!,
          kind: _kind,
          amount: cents,
          note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
          occurredAt: _occurredAt,
          accountUuid: _accountUuid,
          currency: acc?.currency ?? 'CNY',
          memberUuid: _memberUuid,
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final catsAsync = ref.watch(categoriesProvider);
    final cats = catsAsync.valueOrNull ?? const [];
    final accounts = ref.watch(accountsProvider).valueOrNull ?? const [];
    // 数据区批②（§11.5 跨边界引用禁令）：分类/账户选择器只列自己的
    // （'me'/本账号 owner）——他人共享行不得被私有流水引用（否则对方取消
    // 共享后墓碑清引用行=显示断裂）
    final myUid = ref.watch(myUserIdProvider).valueOrNull;
    final myCats = cats
        .where((c) =>
            c.ownerId == 'me' ||
            (myUid != null && c.ownerId == myUid))
        .toList();
    final myAccounts = accounts
        .where((a) =>
            a.ownerId == 'me' ||
            (myUid != null && a.ownerId == myUid))
        // 2026-12-06 负责人实锚：隐藏账户（status=hidden）不出现在记账/
        // 转账候选——「既然隐藏了就是不想看到」；已被选中（编辑既有流水/
        // 预填）的目标行保留（value 不失配，避免旧流水显示断裂）
        .where((a) =>
            a.status == 'on' ||
            a.uuid == _accountUuid ||
            a.uuid == _transferToUuid)
        .toList();
    // 三轮 BugC 防御：provider pending（升级首启重负载时 watch 首查排队）不得
    // 渲染成「无分类」——显式 loading 行，避免空下拉被误读为数据丢失
    final catsLoading = catsAsync.isLoading && myCats.isEmpty;
    final kindCats = myCats.where((c) => c.kind == _kind).toList();
    // 金额前缀符号随所选账户币种（未选=¥）
    final selectedAccount = accounts.where((a) => a.uuid == _accountUuid).firstOrNull;
    final prefix = currencySymbol(selectedAccount?.currency ?? 'CNY');

    return Padding(
      // 键盘避让归位 showDtSheet 分派层（2026-10-24 键盘遮挡根修批）——
      // 此处只留内容底距（原 viewInsets 自算与分派统一双重上推）
      padding: EdgeInsets.only(
        left: sectionPadding(),
        right: sectionPadding(),
        top: sectionPadding(),
        bottom: sectionPadding(),
      ),
      // 键盘弹出/横屏时内容可能超出可用高度，允许滚动防溢出
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 表单顶部「扫收据」（十三轮方案 B：数据来源动作在最前——扫完
            // 回填下方字段人工校对；平台不支持时不显示）
            if (widget.scanReceipt != null) ...[
              OutlinedButton.icon(
                onPressed: _scanning ? null : _runScan,
                icon: _scanning
                    ? SizedBox(
                        width: progressSize(),
                        height: progressSize(),
                        child: const CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.document_scanner_outlined),
                label: Text(l10n.receiptScanBtn),
              ),
              InlineErrorText(_errs.of('scan')),
              // 识别质量反馈常驻链接（2026-12-06 UX 修复批·用户实锚
              //「反馈按钮没看到」：snackbar 4 秒一闪而过不可发现——改为
              // 错误下方常驻可点链接，与内联错误互补常驻）
              if (_errs.of('scan') != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: () => sendOcrFeedback(context, ref),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text(
                        l10n.ocrFbLink,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              decoration: TextDecoration.underline,
                            ),
                      ),
                    ),
                  ),
                ),
              SizedBox(height: formGap()),
            ],
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'expense', label: Text(l10n.kindExpense)),
                ButtonSegment(value: 'income', label: Text(l10n.kindIncome)),
                // 转账与记账同入口（2026-09-02 项目决策）
                ButtonSegment(value: 'transfer', label: Text(l10n.transferTab)),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => setState(() {
                _kind = s.first;
                _categoryUuid = null;
              }),
            ),
            SizedBox(height: rowGap()),
            // 账本下拉（验收批 2026-10-18）：落本可改选——默认=格位传入/
            // 当前账本（纯表达式显示，用户改选才落 _bookUuid；_save 同款
            // 三层回落）。此前表单无账本入口，「切格记账落错本」实锚。
            Builder(builder: (_) {
              final books = ref.watch(booksProvider).valueOrNull ?? const [];
              final effective =
                  _bookUuid ?? ref.watch(currentBookProvider).valueOrNull?.uuid;
              return AppDropdown<String?>(
                value: books.any((b) => b.uuid == effective) ? effective : null,
                label: l10n.sectionBooks,
                isDense: true,
                options: [
                  for (final b in books) (b.uuid, b.name),
                ],
                // 行内新建账本（2026-12-07 负责人验收批：+号表单的账本下
                // 无新建——管理页外零入口）；建后即选
                onNew: () => _newBook(),
                onChanged: (v) => setState(() => _bookUuid = v),
              );
            }),
            SizedBox(height: formGap()),
            if (_kind == 'transfer')
              // 转账模式：转出账户 + 转入账户 + 金额 +（跨币种）汇率/到账
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                AppDropdown<String?>(
                  value: _accountUuid,
                  label: reqMark(l10n.transferFrom),
                  isDense: true,
                  options: [
                    for (final a in myAccounts) (a.uuid, '${a.name}（${currencySymbol(a.currency)}）'),
                  ],
                  onNew: () => _newAccount(),
                  onChanged: (v) => setState(() {
                    _accountUuid = v;
                    _errs.clear('accounts');
                    _refreshDefaultRate();
                  }),
                ),
                SizedBox(height: formGap()),
                AppDropdown<String?>(
                  value: _transferToUuid,
                  label: reqMark(l10n.transferTo),
                  isDense: true,
                  options: [
                    for (final a in myAccounts.where((a) => a.uuid != _accountUuid))
                      (a.uuid, '${a.name}（${currencySymbol(a.currency)}）'),
                  ],
                  onNew: () => _newAccount(),
                  onChanged: (v) => setState(() {
                    _transferToUuid = v;
                    _errs.clear('accounts');
                    _refreshDefaultRate();
                  }),
                ),
                // 内联错误（2026-09-24 统一件）：非文本控件下方红字，弹层内必可见
                InlineErrorText(_errs.of('accounts')),
                SizedBox(height: formGap()),
              ]),
            TextField(
              controller: _amountCtrl,
              // 截图模式禁用自动聚焦：模拟器软键盘有无随环境抖动（2026-10-19
              // nightly 665/672 双态实锚），不聚焦才能拍出稳定基线。
              autofocus: !kScreenshotMode,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => _errs.clear('amount'),
              decoration: InputDecoration(
                labelText: _kind == 'transfer'
                    ? reqMark(l10n.transferFromAmount(prefix))
                    : reqMark(l10n.amountLabel),
                errorText: _errs.of('amount'),
                prefixText: '$prefix ',
                border: const OutlineInputBorder(),
              ),
            ),
            if (_kind == 'transfer')
              Builder(builder: (_) {
                final fromAcc =
                    accounts.where((a) => a.uuid == _accountUuid).firstOrNull;
                final toAcc =
                    accounts.where((a) => a.uuid == _transferToUuid).firstOrNull;
                if (fromAcc == null || toAcc == null) {
                  return const SizedBox.shrink();
                }
                final cross = fromAcc.currency != toAcc.currency;
                final rate = cross
                    ? (double.tryParse(_rateCtrl.text.trim()) ?? 1.0)
                    : 1.0;
                final amount = parseYuanToCents(_amountCtrl.text) ?? 0;
                final receive = (amount * rate).round();
                return Padding(
                  padding: EdgeInsets.only(top: formGap()),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 到账金额行（2026-09-04 用户需求）：同币种等额、跨币种按汇率，
                      // 便于转账前核对两侧金额
                      Text(
                        l10n.transferReceiveEstimate(
                            currencySymbol(toAcc.currency),
                            formatCents(receive)),
                        style: TextStyle(fontSize: fontSizeBase(), color: context.tokens.textSecondary, fontFeatures: kTabularNums),
                      ),
                      if (cross) ...[
                        SizedBox(height: formGap()),
                        TextField(
                          controller: _rateCtrl,
                          keyboardType:
                              const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: l10n.transferRateLabel(
                                currencySymbol(fromAcc.currency),
                                currencySymbol(toAcc.currency)),
                            errorText: _errs.of('rate'),
                            helperText: l10n.transferRateHint,
                            border: const OutlineInputBorder(),
                          ),
                          onChanged: (_) {
                            _errs.clear('rate');
                            setState(() => _rateFromDefault = false);
                          },
                        ),
                      ],
                    ],
                  ),
                );
              }),
            SizedBox(height: formGap()),
            if (_kind != 'transfer') ...[
              // 账户下拉（spec-currency 切片2）：币种联动符号；null=未分类资金（兼容存量）
              AppDropdown<String?>(
                value: _accountUuid,
                label: l10n.accountPicker,
                isDense: true,
                leadingNullOption: l10n.uncategorizedFunds,
                // 2026-12-06 修复：原用原始 accounts——①隐藏账户泄漏（负责人
                // 实锚：隐藏=不想看到）②owner 过滤也漏（§11.5 禁令只有转账
                // 模式在做——普通记账竟可挂他人共享账户）；统一走 myAccounts
                options: [
                  for (final a in myAccounts) (a.uuid, '${a.name}（${currencySymbol(a.currency)}）'),
                ],
                onNew: () => _newAccount(),
                onChanged: (v) => setState(() => _accountUuid = v),
              ),
              SizedBox(height: rowGap()),
              // 分类级联下拉（2026-11-13 负责人批：原一二级全平铺 chips
              // 太冗长——改一级/二级两连下拉，二级随一级联动；与账户下拉
              // 同为 AppDropdown 统一形态）
              if (catsLoading)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: formGap()),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(
                      width: progressSize(),
                      height: progressSize(),
                      child: const CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: rowGap()),
                    Text(l10n.loadingCategories, style: textCaption(context)),
                  ]),
                )
              else ...[
                Builder(builder: (ctx) {
                  // 单栏分类选择（2026-12-06 负责人批：原一级/二级两连下拉
                  // 不方便——改一个分类字段点开弹层：一级列表点选自动展开
                  // 二级；无二级直接选定；已展开再点=就用这一级）
                  final cur = kindCats
                      .where((c) => c.uuid == _categoryUuid)
                      .firstOrNull;
                  final curName = cur == null
                      ? null
                      : (cur.parentUuid == null
                          ? cur.name
                          : '${_topNameOf(kindCats, cur.parentUuid!)}/${cur.name}');
                  return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(DtRadius.control),
                          onTap: () async {
                            final v = await showCategoryPickerSheet(
                              ctx,
                              categories: kindCats,
                              selectedUuid: _categoryUuid,
                              onNewTop: () => _newCategory(parent: null),
                              onNewSub: (topUuid) =>
                                  _newCategory(parent: topUuid),
                            );
                            if (v != null) {
                              setState(() {
                                _categoryUuid = v;
                                _errs.clear('category');
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: l10n.categoryTier1,
                              border: const OutlineInputBorder(),
                              isDense: true,
                              suffixIcon: const Icon(Icons.expand_more),
                            ),
                            child: Text(curName ?? l10n.categoryTier2None,
                                style: curName == null
                                    ? textBodySecondary(context)
                                    : textBody(context)),
                          ),
                        ),
                      ]);
                }),
              ],
              // 分类必填的内联错误（下拉下方红字——SnackBar 在弹层下看不见）
              InlineErrorText(_errs.of('category')),
              SizedBox(height: rowGap()),
              // 记账成员（2026-12-06 负责人需求「这笔钱为谁而花」）：预置
              // 常用+行内自建；不指定=不落字段（null）
              Builder(builder: (ctx) {
                final members =
                    ref.watch(membersProvider).valueOrNull ?? const <MemberEntry>[];
                return AppDropdown<String?>(
                  value: members.any((m) => m.uuid == _memberUuid)
                      ? _memberUuid
                      : null,
                  label: l10n.memberPicker,
                  isDense: true,
                  leadingNullOption: l10n.memberPickerNone,
                  options: [
                    for (final m in members) (m.uuid, m.name),
                  ],
                  onNew: _newMember,
                  onChanged: (v) => setState(() => _memberUuid = v),
                );
              }),
            ],
            SizedBox(height: rowGap()),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _noteCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.noteOptional,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: formGap()),
                OutlinedButton(
                  onPressed: _pickDate,
                  child: Text(_fmtDate(_occurredAt)),
                ),
                // 时间字段（2026-12-06 负责人需求「加时-分，默认当前时刻」）：
                // occurredAt 本就存完整时刻（默认=打开表单时刻但用户看不到
                // 也改不了）——此处补展示+可编辑；日期选择保留已选时刻
                SizedBox(width: fineGap()),
                OutlinedButton(
                  onPressed: _pickTime,
                  child: Text(_fmtTime(_occurredAt)),
                ),
              ],
            ),
            SizedBox(height: blockGap()),
            // 取消/保存并排（2026-11-06 负责人定档统一律：表单类取消与
            // 保存同行——与 form 族 FormSheet 按钮行同构；本表单经
            // showAddTransactionSheet 关闭壳级底部取消防双取）
            //（2026-11-12 全屏试点：行内取消改走 _dirty 守卫——与 × /
            //  系统返回同一条返回管线，未保存修改不静默丢）
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _requestClose,
                  child: Text(l10n.cancel),
                ),
              ),
              SizedBox(width: formGap()),
              Expanded(
                child: FilledButton(onPressed: _save, child: Text(l10n.save)),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  /// 一级名反查（分类字段显示「一级/二级」）
  String _topNameOf(List<Category> cats, String uuid) {
    final t = cats.where((c) => c.uuid == uuid).firstOrNull;
    return t?.name ?? uuid;
  }

  String _fmtDate(DateTime d) {
    final now = appNow();
    final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
    if (isToday) return AppLocalizations.of(context)!.today;
    return d.year == now.year ? '${d.month}/${d.day}' : '${d.year}/${d.month}/${d.day}';
  }

  /// 换汇默认汇率链（2026-09-03 用户需求）：当日汇率 → 最近历史快照 → 1:1。
  /// 用户改过汇率后不再覆盖（_rateFromDefault 守卫）。
  Future<void> _refreshDefaultRate() async {
    final accounts = ref.read(accountsProvider).valueOrNull ?? const [];
    final fromAcc = accounts.where((a) => a.uuid == _accountUuid).firstOrNull;
    final toAcc = accounts.where((a) => a.uuid == _transferToUuid).firstOrNull;
    if (fromAcc == null || toAcc == null || fromAcc.currency == toAcc.currency) {
      return;
    }
    if (!_rateFromDefault) return;
    final db = ref.read(dbProvider);
    final daily = await fetchDailyRate(
      fromAcc.currency,
      toAcc.currency,
      readCache: (k) => db.getMeta(k),
      writeCache: (k, v) => db.setMeta(k, v),
    );
    final rateX = daily?.rateX10000 ??
        await ref.read(accountDaoProvider).lastRateFor(fromAcc.currency, toAcc.currency) ??
        fxRateScale();
    if (!mounted || !_rateFromDefault) return;
    setState(() {
      _rateCtrl.text = (rateX / 10000).toStringAsFixed(4);
      _rateFromDefault = true;
    });
  }

  /// 分类选中样式：一级加粗
  /// 级联下拉的行内新建分类（2026-11-13 分类级联批）：parent=null=建一级；
  /// 挂二级时 kind 随一级（下拉上下文里取当前 _kind）。建完返回新 uuid
  /// （AppDropdown onNew 契约：返回值=选中新项）。
  Future<String?> _newCategory({required String? parent}) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await promptNewName(context,
        title: l10n.newCategoryInline, label: l10n.fieldCategory);
    if (name == null) return null;
    await ref
        .read(daoProvider)
        .insertCategory(name: name, kind: _kind, parentUuid: parent);
    ref.invalidate(categoriesProvider);
    final cats = await ref.read(categoriesProvider.future);
    final created = cats.where((c) =>
        c.kind == _kind && c.parentUuid == parent && c.name == name);
    final uuid = created.isEmpty ? null : created.last.uuid;
    if (mounted && uuid != null) {
      setState(() {
        _categoryUuid = uuid;
        _errs.clear('category');
      });
    }
    return uuid;
  }
}

/// 供列表页展示用的统一入口（prefill 三参=扫收据等自动识别入口；
/// [scanReceipt]=表单内「扫收据」按钮的扫描链，null=不显示按钮）
Future<void> showAddTransactionSheet(BuildContext context,
    {int? prefillAmountCents, String? prefillNote, DateTime? prefillOccurredAt,
    Future<ReceiptScanResult?> Function(BuildContext, WidgetRef)? scanReceipt,
    String? bookUuid, String? prefillKind, String? prefillCategoryUuid,
    String? prefillAccountUuid}) async {
  // 批2（2026-10-17）：容器规格统一 showDtSheet；键盘避让同批归位分派层
  //（2026-11-12 全屏试点：App 全屏壳 + FormCloseGuard 返回管线——
  //  × / 系统返回 / 行内取消统一经 _confirmClose（dirty 先确认））
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showDtSheet<void>(
    context: context,
    cancelButton: false, // 行内取消/保存并排（2026-11-06 统一律）
    fullscreen: true,
    fullscreenTitle: l10n.quickCaptureTxn,
    onWillClose: guard.intercept,
    builder: (_) => AddTransactionSheet(
        closeGuard: guard,
        prefillAmountCents: prefillAmountCents,
        prefillNote: prefillNote,
        prefillOccurredAt: prefillOccurredAt,
        scanReceipt: scanReceipt,
        bookUuid: bookUuid,
        prefillKind: prefillKind,
        prefillCategoryUuid: prefillCategoryUuid,
        prefillAccountUuid: prefillAccountUuid),
  );
}
