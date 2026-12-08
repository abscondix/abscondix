import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/money.dart';
import '../../core/time.dart' show localYmd, nowUtcIso, appNow;
import '../../core/uuid.dart' show newUuid;
import '../../data/entities.dart';
import '../../l10n/app_localizations.dart';
import '../../data/item_dao.dart' show ItemDao;
import 'attachment_field.dart' show AttachmentField;
import 'photo_store.dart';
import 'providers.dart';
import '../groups/providers.dart' show myUserIdProvider;
import '../../core/theme.dart';
import '../../core/ui.dart';

String _plusOneYearYmd() {
  // 审查 CR-B3-009：日期格式化单源 core/time（原与 item_event_dialog 各持副本）
  final n = appNow();
  return localYmd(DateTime(n.year + 1, n.month, n.day));
}

/// 属主可见性（§11.5 跨边界引用禁令）：仅本人（'me'）或本机登录 uid 的分类
/// 可被私有物品引用——下拉展示与保存兜底必须同规则（CR-B3-001：旧兜底漏过滤，
/// 可把私有物品绑到他人共享分类，对方取消共享即引用断裂）。
bool _isMyCategory(ItemCategory c, String? myUid) =>
    c.ownerId == 'me' || (myUid != null && c.ownerId == myUid);

/// 保存成功后需物理删除的旧照片文件（CR-B3-006）：原 meta 中含、当前表单
/// 不再引用者。旧实现预览删除即删文件——取消表单不落库，DB meta 仍引用已删
/// 文件（未上云照片永久丢失）；改为保存成功后才清文件。
List<String> photoFilesToDelete(Iterable<String> originalFiles,
        Iterable<ItemPhotoMetaEntry> current) =>
    [
      for (final f in originalFiles)
        if (!current.any((p) => p.file == f)) f
    ];

/// 新建/编辑物品对话框。
/// 差异字段按 kind 动态显示（physical：位置/保修；virtual：发卡方/有效期/续费/余额）；
/// 退货/试用期默认 7 天（spec-items.md，负责人要求）。
class ItemFormDialog extends ConsumerStatefulWidget {
  const ItemFormDialog({super.key, this.existing, this.initialKind, this.closeGuard});

  /// null = 新建
  final ItemEntry? existing;

  /// 新建时预选 kind（批A4：kind 格 FAB 直派——实物格+→直接实物表单，
  /// 不再走表单内 kind 切换；编辑态忽略（kind 只读））
  final String? initialKind;

  /// 全屏壳返回守卫（2026-11-12 铺开批③）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<ItemFormDialog> createState() => _ItemFormDialogState();
}

class _ItemFormDialogState extends ConsumerState<ItemFormDialog> {
  final _nameCtrl = TextEditingController();

  /// 弹层内联校验错误（2026-09-24 普适化统一件，见 core/ui.dart 组注释）
  late final _errs = InlineFormErrors(setState);
  final _noteCtrl = TextEditingController();
  final _qtyCtrl = TextEditingController(text: '1');
  final _priceCtrl = TextEditingController();
  final _returnDaysCtrl = TextEditingController();
  final _roomCtrl = TextEditingController();
  final _spotCtrl = TextEditingController();
  final _issuerCtrl = TextEditingController();
  final _balanceCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _accountRefCtrl = TextEditingController();

  late String _kind;
  String? _categoryUuid;
  String? _acquiredDate;
  String? _warrantyUntil;
  String? _validUntil;
  bool _autoRenew = false;
  bool _loaded = false;
  String? _status; // 编辑模式手动状态（2026-09-12：状态由事件自动推进之外的显式覆盖）

  // 照片（切片4：本地留存，photo_meta 只记文件名/备注）
  List<ItemPhotoMetaEntry> _photos = const [];

  /// 进入编辑时原 meta 的文件名集（CR-B3-006：区分"已入库照片"与"本次新增"，
  /// 决定删除照片时文件立即删还是延迟到保存成功后删）。
  final _originalPhotoFiles = <String>{};

  // 位置建议：聚焦对应输入框时才显示 chips（2026-08-31 负责人反馈）
  final _roomFocus = FocusNode();
  final _spotFocus = FocusNode();
  bool _showRoomChips = false;
  bool _showSpotChips = false;

  /// 交互即脏（2026-11-12 铺开批③）：长表单字段多（10+ 控制器+chips+
  /// 附件），逐字段对比不可维护——controller 输入监听 + 关键选择点手动
  /// 置位（kind 切换/分类/照片）；编辑态打开即视为可能修改的意图场景。
  bool _touched = false;
  void _markDirty() => _touched = true;

  Future<bool> _confirmClose() async {
    if (!_touched) return true;
    final l10n = AppLocalizations.of(context)!;
    return confirmDialog(
      context,
      message: l10n.formDiscardChangesHint,
      confirmLabel: l10n.formDiscardChangesConfirm,
      confirmColor: Theme.of(context).colorScheme.error,
    );
  }

  Future<void> _requestClose() async {
    if (await _confirmClose() && mounted) Navigator.pop(context);
  }

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
    _roomFocus.addListener(() {
      if (mounted) setState(() => _showRoomChips = _roomFocus.hasFocus);
    });
    _spotFocus.addListener(() {
      if (mounted) setState(() => _showSpotChips = _spotFocus.hasFocus);
    });
    final e = widget.existing;
    if (e != null) {
      _nameCtrl.text = e.name;
      _noteCtrl.text = e.note ?? '';
      _qtyCtrl.text = '${e.quantity}';
      _priceCtrl.text = e.priceCents == null ? '' : formatCents(e.priceCents!);
      _returnDaysCtrl.text = e.returnDays == null ? '' : '${e.returnDays}';
      _roomCtrl.text = e.locationRoom ?? '';
      _spotCtrl.text = e.locationSpot ?? '';
      _issuerCtrl.text = e.issuer ?? '';
      _balanceCtrl.text = e.balanceCents == null ? '' : formatCents(e.balanceCents!);
      _websiteCtrl.text = e.website ?? '';
      _accountRefCtrl.text = e.accountRef ?? '';
      _kind = e.kind;
      _status = e.status;
      _categoryUuid = e.categoryUuid;
      _acquiredDate = e.acquiredDate;
      _warrantyUntil = e.warrantyUntil;
      _validUntil = e.validUntil;
      _autoRenew = e.autoRenew;
      _photos = parsePhotoMeta(e.photoMeta);
      _originalPhotoFiles.addAll(_photos.map((p) => p.file));
    } else {
      _kind = widget.initialKind ?? 'physical';
      // 验收反馈：默认值预填（退货期7天/购入今天/保修一年，均可改可清）
      _returnDaysCtrl.text = '$kDefaultReturnDays';
      _acquiredDate = localYmd(appNow());
      _warrantyUntil = _plusOneYearYmd();
    }
    // 脏监听必须挂在本段回填之后（编辑态/默认值 set text 会触发
    // listener——2026-11-12 铺开批·quick_capture 实锚）
    bindTextChangeListeners([
      _nameCtrl, _noteCtrl, _qtyCtrl, _priceCtrl, _returnDaysCtrl,
      _roomCtrl, _spotCtrl, _issuerCtrl, _balanceCtrl, _websiteCtrl,
      _accountRefCtrl,
    ], _markDirty);
  }

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    _roomFocus.dispose();
    _spotFocus.dispose();
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    _qtyCtrl.dispose();
    _priceCtrl.dispose();
    _returnDaysCtrl.dispose();
    _roomCtrl.dispose();
    _spotCtrl.dispose();
    _issuerCtrl.dispose();
    _balanceCtrl.dispose();
    _websiteCtrl.dispose();
    _accountRefCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(void Function(String?) set) async {
    final d = await pickLocalDate(context,
        initialDate: appNow(),
        firstDate: DateTime(1990),
        lastDate: appNow().add(const Duration(days: 365 * 5)));
    if (d != null && mounted) setState(() => set(localYmd(d)));
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      // 弹层内联校验（2026-09-24 普适化统一件）：SnackBar 挂页面 Scaffold 会被
      // 本弹层盖住——用户实锚「报错在最底层看不到」
      _errs.set('name', l10n.toastNameRequired);
      return;
    }
    final myUid = ref.read(myUserIdProvider).valueOrNull;
    final cats = await ref.read(itemCategoriesProvider.future);
    final category = _categoryUuid ??
        cats
            .where((c) => _isMyCategory(c, myUid))
            .where((c) => c.kind == _kind && c.parentUuid == null)
            .firstOrNull?.uuid;
    if (category == null) {
      _toast(l10n.toastCategoryRequired);
      return;
    }
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 1;
    final price = _priceCtrl.text.trim().isEmpty ? null : parseYuanToCents(_priceCtrl.text);
    if (_priceCtrl.text.trim().isNotEmpty && price == null) {
      _errs.set('price', l10n.toastPriceInvalid);
      return;
    }
    final balance = _balanceCtrl.text.trim().isEmpty ? null : parseYuanToCents(_balanceCtrl.text);
    if (_balanceCtrl.text.trim().isNotEmpty && balance == null) {
      _errs.set('balance', l10n.toastBalanceInvalid);
      return;
    }
    final returnDays = _returnDaysCtrl.text.trim().isEmpty
        ? null
        : int.tryParse(_returnDaysCtrl.text.trim());

    final dao = ref.read(itemDaoProvider);
    final e = widget.existing;
    // 照片 meta 序列化：空列表存 '[]'（显式清空——updateItem 的 null 语义是"不修改"，
    // 删光照片必须走非 null 值才能覆盖旧 meta；parse 对 '[]' 与 null 等价，数据无害）
    final photoMeta = _photos.isEmpty ? '[]' : encodePhotoMeta(_photos);
    // 位置记忆：输入过的房间/收纳自动成为下次的建议项
    final room = _roomCtrl.text.trim();
    final spot = _spotCtrl.text.trim();
    if (room.isNotEmpty) {
      await ref.read(locationDictProvider.notifier).rememberRoom(room);
      if (spot.isNotEmpty) {
        await ref.read(locationDictProvider.notifier).rememberSpot(room, spot);
      }
    }
    // M1-7 去重：新建/编辑唯一装配点（字段装配一次，DAO 内分流）
    final now = nowUtcIso();
    final entry = ItemEntry(
      uuid: e?.uuid ?? newUuid(),
      createdAt: e?.createdAt ?? now,
      updatedAt: now,
      kind: _kind,
      name: name,
      categoryUuid: category,
      status: _status ?? e?.status ?? 'in_place',
      quantity: qty,
      returnDays: returnDays,
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
      acquiredDate: _acquiredDate,
      priceCents: price,
      locationRoom: room.isEmpty ? null : room,
      locationSpot: spot.isEmpty ? null : spot,
      warrantyUntil: _warrantyUntil,
      issuer: _issuerCtrl.text.trim().isEmpty ? null : _issuerCtrl.text.trim(),
      validUntil: _validUntil,
      autoRenew: _autoRenew,
      balanceCents: balance,
      website: _websiteCtrl.text.trim().isEmpty ? null : _websiteCtrl.text.trim(),
      accountRef:
          _accountRefCtrl.text.trim().isEmpty ? null : _accountRefCtrl.text.trim(),
      photoMeta: photoMeta,
    );
    await dao.saveItemForm(entry);
    if (e != null && _status != null && _status != e.status) {
      // 手动改状态留痕（映射外事件不改 status——由保存显式改；
      // 事件仅备查审计，与"状态=事件驱动"原则兼容：manual_status 开放类型）
      await dao.insertItemEvent(
        itemUuid: e.uuid,
        eventType: 'manual_status',
        eventDate: localYmd(DateTime.now()),
        note: _status,
      );
    }
    // 照片文件延迟清理（CR-B3-006）：保存成功后才物理删除本次移除的旧照片；
    // 同文件若被重新引用（内容寻址同名）不删——以当前 meta 引用为准。
    final removedPhotos = photoFilesToDelete(_originalPhotoFiles, _photos);
    if (removedPhotos.isNotEmpty) {
      final photoSvc = ref.read(photoServiceProvider);
      for (final f in removedPhotos) {
        await photoSvc.delete(ItemPhotoMetaEntry(file: f),
            groupId: widget.existing?.groupId);
      }
    }
    if (mounted) Navigator.pop(context);
  }

  // ---------- 照片/附件（2026-10-16 附件统一批：私有照片段逻辑并入
  // AttachmentField 统一件——本表单仅注入延迟删策略；保存成功后的物理
  // 清理在 _save 内 photoFilesToDelete，两段职责不变） ----------

  /// 附件统一区挂载（physical/virtual 同款）：onPhotoRemove=CR-B3-006
  /// 延迟删策略——本次新增未入库=立即删文件（无 DB 引用）；已入库=仅移
  /// 列表，物理删延迟到保存成功（取消表单不落库，提前删文件留悬空引用）。
  Widget _attachmentField() => AttachmentField(
        all: _photos,
        onAllChanged: (v) => setState(() => _photos = v),
        groupId: widget.existing?.groupId,
        onPhotoRemove: (p) async {
          if (!_originalPhotoFiles.contains(p.file)) {
            await ref
                .read(photoServiceProvider)
                .delete(p, groupId: widget.existing?.groupId);
          }
        },
      );

  void _toast(String msg) {
    showAppSnackBar(context, message: msg);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kinds = ref.watch(itemKindsProvider).valueOrNull ?? const {'physical', 'virtual'};
    final allCatsRaw = ref.watch(itemCategoriesProvider).valueOrNull ?? const [];
    // 数据区批②（§11.5 跨边界引用禁令）：分类选择器只列自己的——他人共享
    // 分类不得被私有物品引用（对方取消共享→墓碑清分类→私有物品断裂）
    final myUid = ref.watch(myUserIdProvider).valueOrNull;
    final allCats =
        allCatsRaw.where((c) => _isMyCategory(c, myUid)).toList();
    final kindCats = allCats.where((c) => c.kind == _kind).toList();
    // 编辑时分类可能不在预置列表（自定义/跨 kind 改动），兜底显示其自身
    final categoryItems = <ItemCategory>[
      ...kindCats,
      if (_categoryUuid != null && !kindCats.any((c) => c.uuid == _categoryUuid))
        ...allCats.where((c) => c.uuid == _categoryUuid),
    ];
    final isPhysical = _kind == 'physical';
    final isVirtual = _kind == 'virtual';
    final e = widget.existing;

    if (e != null && !_loaded) {
      // 编辑模式的 kind 只读提示：跨 kind 迁移涉及分类树，v1 不做
      _loaded = true;
    }

    // 批A4 统一新增风格（速记同款）：标题=种类名（实物/虚拟——kind 直派
    // 后不再显示 kind chips，标题即上下文）
    return FormSheetViewportLayout(
      // 全屏铺开批③：壳 AppBar 已有标题——内容内改为轻量类型徽示可选，
      // 此处保留（类型切换后的表单段头有导航价值），不重复壳标题文案
      title: widget.closeGuard == null
          ? Text(kindDisplayName(_kind, l10n))
          : Text(kindDisplayName(_kind, l10n),
              style: Theme.of(context).textTheme.titleSmall),
      actions: formDialogActions(context,
          onCancel: _requestClose,
          onDelete: e == null
              ? null
              : () async {
                  // 防误删确认（2026-08-31 负责人要求：软删也必须有确认）
                  final ok = await confirmDangerous(context,
                      title: l10n.deleteItemTitle,
                      message: l10n.deleteItemConfirm(e.name),
                      confirmLabel: l10n.deleteItem,
                      confirmColor: context.tokens.dangerBright);
                  if (!ok) return;
                  await ref.read(itemDaoProvider).softDeleteItem(e.uuid);
                  if (context.mounted) Navigator.pop(context);
                },
          onConfirm: _save,
          confirmLabel: e == null ? l10n.save : l10n.btnUpdate),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FormSegmentHeader(l10n.segBasic, icon: Icons.info_outline, first: true),
            if (e == null && widget.initialKind == null) ...[
                // kind 切换 chips（仅无直派上下文时显示——批A4：kind 格
                // FAB 直派 initialKind 后隐去；「+新种类」入口撤（项目决策
                // 2026-10-25：不确定性多，没想好前先去掉——重做记录见
                // backlog）
                Wrap(
                  spacing: 8,
                  children: [
                    for (final k in kinds)
                      ChoiceChip(
                        label: Text(kindDisplayName(k, l10n)),
                        selected: _kind == k,
                        onSelected: (_) => setState(() {
                          _kind = k;
                          _markDirty();
                          _categoryUuid = null;
                        }),
                      ),
                  ],
                ),
                SizedBox(height: fineGap()),
                Text(l10n.kindHint,
                    style: TextStyle(fontSize: fontSizeXs(), color: context.tokens.textDisabled)),
                SizedBox(height: formGap()),
              ],
              TextField(
                controller: _nameCtrl,
                autofocus: e == null,
                onChanged: (_) => _errs.clear('name'),
                decoration: InputDecoration(
                    // 名称必填：arb 的 fieldName 已带 * 星号（存量历史做法；
                    // 新表单用 reqMark()——见 core/ui.dart 统一件注释）
                    labelText: reqMark(l10n.fieldName),
                    errorText: _errs.of('name'),
                    border: const OutlineInputBorder()),
              ),
              SizedBox(height: formGap()),
              if (e != null) ...[
                // 手动状态编辑（2026-09-12：固定域 8 枚举——统一下拉件、无行内
                // 新建；未知值兜底置顶；改动写 manual_status 事件留痕）
                AppDropdown<String>(
                  value: _status,
                  label: l10n.itemStatusField,
                  options: [
                    for (final st in ItemDao.itemDaoStatuses)
                      (st, itemStatusName(st, l10n)),
                  ],
                  onChanged: (v) => setState(() => _status = v),
                ),
                SizedBox(height: formGap()),
              ],
              // 分类下拉（统一件：行内新建=创建随手可得，破坏归分类中心）
              AppDropdown<String?>(
                value: _categoryUuid,
                label: reqMark(l10n.fieldCategory),
                options: [
                  for (final c in categoryItems)
                    (c.uuid, c.parentUuid == null ? c.name : '　${c.name}'),
                ],
                onNew: () async {
                  final name = await promptNewName(context,
                      title: l10n.newCategoryInline, label: l10n.fieldCategory);
                  if (name == null) return null;
                  await ref.read(itemDaoProvider)
                      .insertItemCategory(kind: _kind, name: name);
                  ref.invalidate(itemCategoriesProvider);
                  final cats = await ref.read(itemCategoriesProvider.future);
                  final created =
                      cats.where((c) => c.kind == _kind && c.name == name);
                  return created.isEmpty ? null : created.last.uuid;
                },
                onChanged: (v) => setState(() => _categoryUuid = v),
              ),
              FormSegmentHeader(l10n.segDetail, icon: Icons.notes_outlined),
              Row(children: [
                Flexible(child: TextField(
                  controller: _qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                      labelText: l10n.fieldQuantity, border: const OutlineInputBorder()),
                )),
                SizedBox(width: formGap()),
                Flexible(child: TextField(
                  controller: _priceCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  onChanged: (_) => _errs.clear('price'),
                  decoration: InputDecoration(
                      labelText: l10n.fieldPrice,
                      errorText: _errs.of('price'),
                      // 审查 CR-B3-014：币种符号单点（物品默认币种口径）
                      prefixText: '${currencySymbol(defaultCurrency())} ',
                      border: const OutlineInputBorder()),
                )),
                SizedBox(width: formGap()),
                Flexible(child: TextField(
                  controller: _returnDaysCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                      labelText: l10n.fieldReturnDays,
                      hintText: '7',
                      border: const OutlineInputBorder()),
                )),
              ]),
              SizedBox(height: formGap()),
              _dateField(l10n.fieldAcquiredDate, _acquiredDate, (v) => _acquiredDate = v),
              if (isPhysical) ...[
                SizedBox(height: formGap()),
                Row(children: [
                  Expanded(child: TextField(
                    controller: _roomCtrl,
                    focusNode: _roomFocus,
                    onChanged: (_) => setState(() {}), // 刷新收纳级联建议
                    decoration: InputDecoration(
                        labelText: l10n.fieldLocationRoom, border: const OutlineInputBorder()),
                  )),
                  SizedBox(width: formGap()),
                  Expanded(child: TextField(
                    controller: _spotCtrl,
                    focusNode: _spotFocus,
                    decoration: InputDecoration(
                        labelText: l10n.fieldLocationSpot, border: const OutlineInputBorder()),
                  )),
                ]),
              _locationSuggestions(context, ref),
              FormSegmentHeader(l10n.segExtra, icon: Icons.tune_outlined),
              _dateField(l10n.fieldWarranty, _warrantyUntil, (v) => _warrantyUntil = v),
              SizedBox(height: formGap()),
              _attachmentField(),
            ],
            if (isVirtual) ...[
              FormSegmentHeader(l10n.segExtra, icon: Icons.tune_outlined),
                TextField(
                  controller: _issuerCtrl,
                  decoration: InputDecoration(
                      labelText: l10n.fieldIssuer, border: const OutlineInputBorder()),
                ),
                SizedBox(height: formGap()),
                Row(children: [
                  Expanded(
                    child: _dateField(l10n.fieldValidUntil,
                        _validUntil == kItemUnlimitedDate ? kItemUnlimitedDate : _validUntil,
                        (v) => _validUntil = v),
                  ),
                  SizedBox(width: formGap()),
                  FilterChip(
                    label: Text(l10n.unlimited),
                    selected: _validUntil == kItemUnlimitedDate,
                    onSelected: (v) => setState(() => _validUntil = v ? kItemUnlimitedDate : null),
                  ),
                ]),
                SizedBox(height: formGap()),
                TextField(
                  controller: _websiteCtrl,
                  decoration: InputDecoration(
                      labelText: l10n.fieldWebsite,
                      hintText: l10n.websiteHint,
                      border: const OutlineInputBorder()),
                ),
                SizedBox(height: formGap()),
                TextField(
                  controller: _accountRefCtrl,
                  decoration: InputDecoration(
                    labelText: l10n.fieldAccountRef,
                    hintText: l10n.accountRefHint,
                    border: const OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: formGap()),
                Row(children: [
                  Expanded(child: TextField(
                    controller: _balanceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => _errs.clear('balance'),
                    decoration: InputDecoration(
                        labelText: l10n.fieldBalance,
                        errorText: _errs.of('balance'),
                        border: const OutlineInputBorder()),
                  )),
                  SizedBox(width: formGap()),
                  FilterChip(
                    label: Text(l10n.autoRenew),
                    selected: _autoRenew,
                    onSelected: (v) => setState(() => _autoRenew = v),
                  ),
                ]),
                SizedBox(height: formGap()),
                _attachmentField(), // virtual 补挂（2026-10-16 附件统一模型批）
              ],
              SizedBox(height: formGap()),
              TextField(
                controller: _noteCtrl,
                decoration: InputDecoration(
                    labelText: l10n.noteLabel, border: const OutlineInputBorder()),
              ),
              SizedBox(height: blockGap()),
            ],
          ),
        ),
    );
  }

  /// 位置建议 chips：**聚焦对应输入框时才显示**（点击填入 / 长按删除预置）。
  /// 焦点在即展示全量候选（仅排除已选值自身）；收纳随房间级联（房间空时提示先选房间）。



  Widget _locationSuggestions(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final dict = ref.watch(locationDictProvider);
    final room = _roomCtrl.text.trim();
    final spotNow = _spotCtrl.text.trim();
    // 焦点在即全量显示（2026-09-01 用户反馈：已填值把其余候选滤掉导致无法改换）；
    // 仅排除当前已选值自身，收纳仍按房间级联
    final roomChips = dict.rooms.where((r) => r != room).toList();
    final spotChips = room.isEmpty
        ? const <String>[]
        : dict.spotsOf(room).where((s) => s != spotNow).toList();

    Widget chip(String label, IconData icon, VoidCallback onTap, VoidCallback onLongPress) {
      return GestureDetector(
        onLongPress: onLongPress,
        child: InputChip(
          avatar: Icon(icon, size: 13, color: context.tokens.textDisabled),
          label: Text(label, style: TextStyle(fontSize: fontSizeXs())),
          visualDensity: VisualDensity.compact,
          onPressed: onTap,
        ),
      );
    }

    Widget hint = Padding(
      padding: EdgeInsets.only(top: fineGap()),
      child: Text(l10n.suggestionsHint,
          style: TextStyle(fontSize: fontSizeTiny(), color: context.tokens.outlineSubtle)),
    );

    // TextFieldTapRegion 与输入框同组：点选建议不算"输入框外点击"，chips 不消失
    // （否则 pointer-down 即失焦 → 建议 rebuild 消失 → 点选被取消，2026-08-31 实锤 bug）
    Widget grouped(Widget child) => TextFieldTapRegion(child: child);


    if (_showRoomChips) {
      return Padding(
        padding: EdgeInsets.only(top: tightGap()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (roomChips.isEmpty)
              Text(l10n.noMatchHint, style: TextStyle(fontSize: fontSizeXs(), color: context.tokens.textDisabled))
            else
              grouped(Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final r in roomChips)
                    chip(r, Icons.home_outlined, () {
                      _roomCtrl.text = r;
                      setState(() {});
                      _roomFocus.requestFocus(); // 点选后保持建议显示
                    }, () => _confirmRemove(context, ref,
                        l10n.removeRoomConfirm(r),
                        l10n.removeRoomImpact,
                        () => ref.read(locationDictProvider.notifier).removeRoom(r))),
                ],
              )),
            hint,
          ],
        ),
      );
    }
    if (_showSpotChips) {
      return Padding(
        padding: EdgeInsets.only(top: tightGap()),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (room.isEmpty)
              Text(l10n.pickRoomFirst,
                  style: TextStyle(fontSize: fontSizeXs(), color: context.tokens.textDisabled))
            else if (spotChips.isEmpty)
              Text(l10n.noMatchHint, style:  TextStyle(fontSize: fontSizeXs(), color: context.tokens.textDisabled))
            else
              grouped(Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final s in spotChips)
                    chip(s, Icons.shelves, () {
                      _spotCtrl.text = s;
                      setState(() {});
                      _spotFocus.requestFocus();
                    }, () => _confirmRemove(context, ref,
                        l10n.removeSpotConfirm(s),
                        l10n.removeSpotImpact(room),
                        () => ref.read(locationDictProvider.notifier).removeSpot(room, s))),
                ],
              )),
            if (room.isNotEmpty) hint,
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Future<void> _confirmRemove(
      BuildContext context, WidgetRef ref, String title, String msg, Future<void> Function() onConfirm) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirmDangerous(context,
        title: title,
        message: msg,
        confirmLabel: l10n.deleteItem,
        confirmColor: context.tokens.dangerBright);
    if (ok) await onConfirm();
  }

  Widget _dateField(String label, String? value, void Function(String?) setter) {
    final l10n = AppLocalizations.of(context)!;
    return datePickTile(context,
        label: label,
        value: value,
        display: value == kItemUnlimitedDate ? l10n.unlimitedLabel : null,
        onTap: () => _pickDate(setter),
        onClear: () => setState(() => setter(null)));
  }
}

Future<void> showItemFormDialog(BuildContext context,
    {ItemEntry? existing, String? initialKind}) {
  // 交互 P2：长表单走分段 bottom sheet（FormSheet 容器）
  //（2026-11-12 全屏铺开批③：物品表单全屏——壳标题固定「物品」，
  //  类型切换的分段标题留在内容内）
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showFormSheetViewport(
      context: context,
      fullscreen: true,
      fullscreenTitle: l10n.itemsTitle,
      onWillClose: guard.intercept,
      builder: (_) => ItemFormDialog(
          existing: existing, initialKind: initialKind, closeGuard: guard));
}
