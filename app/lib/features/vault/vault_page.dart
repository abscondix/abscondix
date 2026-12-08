/// 密码保险库页（v1.2 P3）：站点凭据保管。
/// - 锁：已启用 E2EE 时每次冷启动后首次进入需主口令（session 级记住）；
///   未启用 E2EE 不锁（本地明文库=与全库一致的边界，页内提示）
/// - 红线：密码明文只在内存/payload 密文；复制后剪贴板 30s 自动清
/// - HIBP 密码级（免费 k-anonymity）：保存时检查 + 批量体检
library;

import 'dart:async';

import 'package:cryptography/helpers.dart' show randomBytes;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/clipboard.dart' show copyToClipboard;
import '../../core/crypto/master_key.dart';
import '../../core/privacy/hibp.dart';
import '../../core/theme.dart';
import '../health/exam_photo_section.dart' show discardAddedPhotos;
import '../items/attachment_field.dart' show AttachmentField;
import '../items/providers.dart' show photoServiceProvider;
import '../items/photo_service.dart' show PhotoService;
import '../items/photo_store.dart'
    show ItemPhotoMetaEntry, parsePhotoMeta, encodePhotoMeta;
import '../../core/ui.dart';
import 'totp.dart'
    show totpCode, totpRemainingSeconds, normalizeTotpSecret;
import 'vault_box.dart' show VaultBoxBody, vaultUnlockedProvider;
import '../../data/vault_dao.dart';
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;
import '../sync/sync_providers.dart'
    show masterKeyProvider, e2eeServiceProvider;

/// 「体检」按钮图标：检查中=小进度圈，否则盾牌图标（重复块门禁合并 2026-10-20）。
Widget _healthCheckIcon(bool busy) {
  if (!busy) {
    return Icon(Icons.health_and_safety_outlined, size: fontSizeTitle());
  }
  return SizedBox(
    width: progressSize(),
    height: progressSize(),
    child: const CircularProgressIndicator(strokeWidth: 2),
  );
}

/// 条目流（Riverpod 管理订阅生命周期——裸订阅在 widget 测试环境会挂死）
final vaultEntriesProvider = StreamProvider<List<VaultEntry>>(
  (ref) => ref.watch(dbProvider).vaultDao.watchEntries(),
);

/// TOTP 每秒心跳（审查 B5-014）：所有 TOTP 行共享同一个周期流——Riverpod 对
/// 同一 provider 的多个 watch 复用同一订阅，实际只跑一个 1s 定时器；旧实现
/// 每行各起 `Timer.periodic`（N 个 TOTP = N 个定时器 + N 份每秒重建）。
/// autoDispose：无 TOTP 行/离开页面即自动停止。
final totpTickProvider = StreamProvider.autoDispose<int>(
  (ref) => Stream.periodic(const Duration(seconds: 1), (i) => i),
);

/// TOTP 实时码卡（2026-10-26 挂表单批恢复：原列表 trailing 件随批B 退役，
/// 现挂编辑表单——secret 有效即显示当刻码+倒计时，点击复制（敏感复制：
/// 剪贴板限时自动清）。监听共享心跳 [totpTickProvider]（审查 B5-014：多
/// 实例共用一个 1s 定时器）+ controller 监听（编辑中随输随算）。
class TotpLiveCode extends ConsumerStatefulWidget {
  const TotpLiveCode({required this.controller, super.key});

  final TextEditingController controller;

  @override
  ConsumerState<TotpLiveCode> createState() => _TotpLiveCodeState();
}

class _TotpLiveCodeState extends ConsumerState<TotpLiveCode> {
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onSecret);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onSecret);
    super.dispose();
  }

  void _onSecret() => setState(() {}); // 输入变化重算有效性

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    ref.watch(totpTickProvider); // 每秒触发重建（值本身不用）
    final secret = normalizeTotpSecret(widget.controller.text);
    if (secret == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: Text(l10n.vltTotpWaitSecret, style: textCaption(context)),
      );
    }
    final code = totpCode(secret);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () async {
          await copyToClipboard(totpCode(secret), sensitive: true);
          if (!mounted) return;
          setState(() => _copied = true);
          Future.delayed(const Duration(milliseconds: 1200), () {
            if (mounted) setState(() => _copied = false);
          });
        },
        icon: const Icon(Icons.timer_outlined),
        label: _copied
            ? Text(l10n.vltTotpCopied)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    code,
                    style: TextStyle(
                      fontFeatures: const [FontFeature.tabularFigures()],
                      fontWeight: FontWeight.w600,
                      fontSize: fontSizeTitle(),
                    ),
                  ),
                  SizedBox(width: fineGap()),
                  Text('${totpRemainingSeconds()}s',
                      style: textCaption(context)),
                ],
              ),
      ),
    );
  }
}

/// 保险库门判定（审查 B5-011）：E2EE 开启时，session 未解锁**或**密钥不在手
/// （会话中被动锁/事件链重置）都回锁门；E2EE 关闭不锁（与全库明文边界一致）。
@visibleForTesting
bool vaultGateLocked({
  required bool e2eeOn,
  required bool keyReady,
  required bool unlockedThisSession,
}) => e2eeOn && (!unlockedThisSession || !keyReady);

/// 保险库区块（2026-09-11 并入物品域，原独立 tab 退役）：
/// 锁语义原样保留——E2EE 启用且本 session 未解锁时只显示锁门
/// （输主口令解锁）；secret 密文列/HIBP/30s 剪贴板/生成器全部不变。
class VaultSection extends ConsumerStatefulWidget {
  const VaultSection({super.key});

  @override
  ConsumerState<VaultSection> createState() => _VaultSectionState();
}

/// session 级解锁标志（冷启动重置——App 进程结束=锁）。四轮验收移顶层：
/// FAB 置灰判定需跨文件读（私有 State 类不可 import）。
bool _vaultUnlockedThisSession = false;

/// 公开读（FAB 保险库格锁定态置灰）
bool vaultUnlockedThisSession() => _vaultUnlockedThisSession;

class _VaultSectionState extends ConsumerState<VaultSection> {
  /// 门状态只取一次（build 里新建 Future 会致 FutureBuilder 无限重绘挂死）
  late final Future<(bool, bool)> _gate = _gateState();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(bool e2eeOn, bool keyReady)>(
      future: _gate,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        final (e2eeOn, keyReady) = snap.data!;
        // 审查 B5-011：keyReady 不再是死参数——会话内密钥若被锁（自动锁/
        // 事件链重置），即使 _unlockedThisSession 仍为真也必须回锁门
        // （旧实现漏此兜底，无钥状态下明文行/密文 fallback 进入页面）。
        if (vaultGateLocked(
          e2eeOn: e2eeOn,
          keyReady: keyReady,
          unlockedThisSession: _vaultUnlockedThisSession,
        )) {
          return _LockGate(
            onUnlocked: () {
              _vaultUnlockedThisSession = true;
              // 批B2 双显修复：解锁通知在箱集合流重订阅（密文可读重建）
              ref.read(vaultUnlockedProvider.notifier).state = true;
              setState(() {});
            },
          );
        }
        // 批B 收纳化：解锁后=收纳列表（vault_members 登记的跨表条目）；
        // 原 vault_entries 列表撤（条目在资料格管理，编辑弹窗功能全保留）
        return const VaultBoxBody();
      },
    );
  }

  Future<(bool, bool)> _gateState() async {
    final e2ee = ref.read(e2eeServiceProvider);
    final on = await e2ee.isEnabled;
    final ready =
        await ref.read(masterKeyProvider).status() == MasterKeyStatus.unlocked;
    return (on, ready);
  }
}

/// 锁屏：主口令解锁（密钥事件复用）。
class _LockGate extends ConsumerWidget {
  const _LockGate({required this.onUnlocked});

  final VoidCallback onUnlocked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return PassphraseUnlockPanel(
      hint: l10n.vltLockedHint,
      submitLabel: l10n.confirm,
      onSubmit: (pass) async {
        final r = await ref
            .read(e2eeServiceProvider)
            .resumeWithPassphrase(pass);
        return r.ok ? null : (r.error ?? '解锁失败');
      },
      onSuccess: onUnlocked,
    );
  }
}

/// 保险库条目新增/编辑弹层公开入口（QuickCaptureFab 主钮=保险库形态时用；
/// 2026-09-26 统一右下 + 号——原头部「新增」按钮撤除，与其他域一致）。
/// [initialType]=新建时预选类型（批A4 一级菜单直选：资料+ 弹窗点「证件」
/// 直开 id_card 表单）。返回 true=已保存。
Future<bool?> showVaultEntryDialog(
  BuildContext context, {
  VaultEntry? existing,
  String? initialType,
}) {
  // 验收批 2026-10-19：AlertDialog→FormSheet（高表单键盘上推根治——同批）
  //（2026-11-12 全屏铺开批⑨：凭据表单全屏）
  final l10n = AppLocalizations.of(context)!;
  final guard = FormCloseGuard();
  return showFormSheetViewport<bool>(
    context: context,
    fullscreen: true,
    fullscreenTitle: existing == null ? l10n.vltAdd : l10n.vltEdit,
    onWillClose: guard.intercept,
    builder: (dctx) => _EntryDialog(
        existing: existing, initialType: initialType, closeGuard: guard),
  );
}

/// 条目编辑弹层：新增/修改 + 密码生成器 + 保存时 HIBP 密码级检查（k-anonymity）。
class _EntryDialog extends ConsumerStatefulWidget {
  const _EntryDialog({this.existing, this.initialType, this.closeGuard});

  final VaultEntry? existing;

  /// 新建预选类型（编辑态忽略）
  final String? initialType;

  /// 全屏壳返回守卫（2026-11-12 铺开批⑨）。
  final FormCloseGuard? closeGuard;

  @override
  ConsumerState<_EntryDialog> createState() => _EntryDialogState();
}

class _EntryDialogState extends ConsumerState<_EntryDialog> {
  late final _site = TextEditingController(text: widget.existing?.site ?? '');

  late final _user = TextEditingController(
    text: widget.existing?.username ?? '',
  );
  late final _pass = TextEditingController(
    text: widget.existing?.password ?? '',
  );
  late final _validUntil = TextEditingController(
    text: widget.existing?.validUntil ?? '',
  );
  late final _issuer = TextEditingController(
    text: widget.existing?.issuer ?? '',
  );
  late final _cardType = TextEditingController(
    text: widget.existing?.cardType ?? '',
  );
  late final _url = TextEditingController(text: widget.existing?.url ?? '');
  late final _note = TextEditingController(text: widget.existing?.note ?? '');
  // 批A4：类型 chips 撤（外层直派定死）——late final（widget 引用须构造体后）
  late final String _type = widget.existing?.entryType ??
      widget.initialType ?? 'password';

  /// passkey 保管：验证器代码（null=未填；再点已选 chip=取消选择）
  late String? _auth = widget.existing?.authenticator;

  /// 三轮 BugB：弹层内联校验错误（SnackBar 挂页面 Scaffold 会被本弹层
  /// 盖住——用户实锚「提示在最底层被挡看不到」）。
  /// 2026-09-26 统一批：逐字段内联（InlineFormErrors）+ 必填星号（reqMark）
  /// ——与其他六域表单同一套件，杜绝「改 A 忘 B」
  String? _formError;
  late final _errs = InlineFormErrors(setState);
  late List<ItemPhotoMetaEntry> _photos = parsePhotoMeta(
    widget.existing?.photoMeta,
  );

  /// 保存成功标记（审查 CR-B4-013 同源）：dispose 时未提交才回收本次新增照片
  bool _committed = false;

  /// 照片服务（dispose 时 ref 不可用——initState 先取引用）
  late final PhotoService _photoSvc;

  int _genLen = kVaultGenDefaultLen;
  int? _pwnedCount; // 保存前即时检查结果
  bool _busy = false;

  bool _touched = false; // 交互即脏（2026-11-12 铺开批⑨）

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

  @override
  void initState() {
    super.initState();
    widget.closeGuard?.bind(_confirmClose);
    bindTextChangeListeners(
        [_site, _user, _pass, _validUntil, _issuer, _cardType, _url, _note],
        () => _touched = true);
    _photoSvc = ref.read(photoServiceProvider); // dispose 回收用（ref 仅此处可用）
  }

  bool get _isPassword => _type == 'password';
  bool get _hasValidity => _type == 'id_card' || _type == 'bank_card';

  @override
  void dispose() {
    widget.closeGuard?.unbind();
    // 审查 CR-B4-013 同源：弹层取消时回收本次新增证件照（持久化基线不动）
    if (!_committed) {
      unawaited(
        discardAddedPhotos(
          _photoSvc,
          parsePhotoMeta(widget.existing?.photoMeta),
          _photos,
        ),
      );
    }
    _site.dispose();
    _user.dispose();
    _pass.dispose();
    _validUntil.dispose();
    _issuer.dispose();
    _cardType.dispose();
    _url.dispose();
    _note.dispose();
    super.dispose();
  }

  void _generate() {
    const pool =
        'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789!@#\$%^&*-_=+';
    setState(() {
      _pass.text = _uniformFromPool(pool, _genLen);
      _pwnedCount = null;
    });
  }

  /// 无偏抽样（拒绝采样；审查 CR-B5-008）：pool 69 字符，256 % 69 = 49——
  /// 直取模会让前 49 个字符多约 19% 概率。剔除 [limit,255] 字节后重抽。
  static String _uniformFromPool(String pool, int length) {
    final limit = 256 - (256 % pool.length);
    final out = StringBuffer();
    while (out.length < length) {
      for (final b in randomBytes(length * 2)) {
        if (b >= limit) continue;
        out.writeCharCode(pool.codeUnitAt(b % pool.length));
        if (out.length == length) break;
      }
    }
    return out.toString();
  }

  Future<void> _checkPwned() async {
    if (_pass.text.isEmpty) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    final client = HibpRangeClient();
    try {
      final n = await client.queryPassword(_pass.text);
      if (mounted) setState(() => _pwnedCount = n);
    } catch (_) {
      // 审查 CR-B5-009：单条网络失败不再静默（与批量 vltCheckNetFail 口径一致；
      // 弹层内走内联错误区，SnackBar 会被弹层盖住）
      if (mounted) {
        setState(() {
          _pwnedCount = null;
          _formError = l10n.vltCheckNetFail('1');
        });
      }
    } finally {
      client.close(); // CR-B5-005
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() async {
    final dao = ref.read(dbProvider).vaultDao;
    final e = widget.existing;
    try {
      final extra = (
        validUntil: _validUntil.text.trim().isEmpty
            ? null
            : _validUntil.text.trim(),
        issuer: _issuer.text.trim().isEmpty ? null : _issuer.text.trim(),
        cardType: _cardType.text.trim().isEmpty ? null : _cardType.text.trim(),
        // 照片：空列表显式存 '[]'（清空语义——encodePhotoMeta([])=null 是
        // "不改"，清空必须走 '[]'，同 items 域 item_form 契约）
        photoMeta: _photos.isEmpty ? '[]' : encodePhotoMeta(_photos),
      );
      if (e == null) {
        await dao.insertEntry(
          site: _site.text,
          username: _user.text,
          password: _pass.text,
          entryType: _type,
          authenticator: _type == 'passkey' ? _auth : null,
          validUntil: extra.validUntil,
          issuer: extra.issuer,
          cardType: extra.cardType,
          photoMeta: extra.photoMeta,
          url: _url.text.isEmpty ? null : _url.text,
          note: _note.text.isEmpty ? null : _note.text,
        );
      } else {
        await dao.updateEntry(
          e.uuid,
          site: _site.text,
          username: _user.text,
          entryType: _type,
          authenticator: _type == 'passkey' ? _auth : null,
          password: _pass.text == e.password ? null : _pass.text,
          validUntil: extra.validUntil,
          issuer: extra.issuer,
          cardType: extra.cardType,
          photoMeta: extra.photoMeta,
          url: _url.text.isEmpty ? null : _url.text,
          note: _note.text.isEmpty ? null : _note.text,
        );
      }
      if (mounted) {
        _committed = true; // 落库成功→dispose 不回收新增照片（审查 CR-B4-013 同源）
        Navigator.pop(context, true);
      }
    } on ArgumentError catch (err) {
      // 三轮 BugB：内联显示（SnackBar 会被弹层遮挡）；
      // 2026-09-26：按 dao 字段名映射到逐字段错误（InlineFormErrors）；
      // P4：文案经 errorMessageOf（AppException→l10n 码表）
      if (!mounted) return;
      final msg = errorMessageOf(AppLocalizations.of(context)!, err);
      final key = switch (err.name) {
        'site' => 'site',
        'username' => 'user',
        'password' => 'pass',
        _ => null,
      };
      if (mounted) {
        if (key != null) {
          _errs.set(key, msg);
        } else {
          setState(() => _formError = msg);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 验收批 2026-10-19：FormSheet 形态（键盘避让+内部滚动+动作区常驻）
    final fields = Padding(
      padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 条目类型（批A4 撤：一级菜单直派 initialType + 类型 chips 移除
          // ——统一「标题即类型名」风格（速记同款），选择在外层完成）
          // 必填星号（reqMark 统一件）：名称恒必填；账号在密码/两步/
          // 通行密钥类型必填（dao 校验同口径）
          TextField(
            controller: _site,
            onChanged: (_) => _errs.clear('site'),
            decoration: InputDecoration(
              labelText: reqMark(vaultSiteLabel(_type, l10n)),
              errorText: _errs.of('site'),
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          TextField(
            controller: _user,
            onChanged: (_) => _errs.clear('user'),
            decoration: InputDecoration(
              labelText:
                  (_type == 'password' || _type == 'totp' || _type == 'passkey')
                  ? reqMark(vaultUserLabel(_type, l10n))
                  : vaultUserLabel(_type, l10n),
              errorText: _errs.of('user'),
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          // passkey 保管（v1.3）：登记「密钥存在哪个验证器」——可选，
          // 再点已选 chip 取消
          if (_type == 'passkey') ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(l10n.vltAuthenticator, style: textCaption(context)),
            ),
            SizedBox(height: fineGap()),
            Wrap(
              spacing: formGap(),
              runSpacing: fineGap(),
              children: [
                for (final a in const [
                  'icloud',
                  'browser',
                  'hardware',
                  'manager',
                  'other',
                ])
                  ChoiceChip(
                    label: Text(vaultAuthLabel(a, l10n), maxLines: 1),
                    selected: _auth == a,
                    onSelected: (v) => setState(() => _auth = v ? a : null),
                  ),
              ],
            ),
            SizedBox(height: formGap()),
          ],
          // 恢复代码（passkey 登记型：可空——不少站点不发恢复代码）
          ObscureField(
            controller: _pass,
            label: _type == 'passkey'
                ? vaultSecretLabel(_type, l10n)
                : reqMark(vaultSecretLabel(_type, l10n)),
            errorText: _errs.of('pass'),
            onChanged: (_) => _errs.clear('pass'),
          ),
          // TOTP 实时码（2026-10-26 挂表单批：secret 有效即显示当刻码，
          // 点击复制——箱内行/资料行点击进此表单即达）
          if (_type == 'totp') ...[
            TotpLiveCode(controller: _pass),
            SizedBox(height: formGap()),
          ],
          SizedBox(height: formGap()),
          if (_hasValidity) ...[
            TextField(
              controller: _validUntil,
              decoration: InputDecoration(
                labelText: l10n.vltValidUntil,
                hintText: 'yyyy-MM-dd',
                border: const OutlineInputBorder(),
              ),
            ),
            SizedBox(height: formGap()),
          ],
          if (_type == 'id_card') ...[
            TextField(
              controller: _issuer,
              decoration: InputDecoration(
                labelText: l10n.vltIssuer,
                border: const OutlineInputBorder(),
              ),
            ),
            SizedBox(height: formGap()),
          ],
          if (_type == 'bank_card') ...[
            TextField(
              controller: _cardType,
              decoration: InputDecoration(
                labelText: l10n.vltCardType,
                border: const OutlineInputBorder(),
              ),
            ),
            SizedBox(height: formGap()),
          ],
          // 附件统一区（2026-10-16 附件统一模型批）：照片/文本/录音/视频
          // 单区管理（证件/银行卡照片复用 items 管线——FEK 加密+密文同步；
          // 删除=立即物理删，exam 同款默认语义）
          if (_type == 'id_card' || _type == 'bank_card') ...[
            AttachmentField(
              all: _photos,
              onAllChanged: (v) => setState(() => _photos = v),
            ),
            SizedBox(height: formGap()),
          ],
          if (_isPassword) ...[
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _genLen.toDouble(),
                    min: kVaultGenMinLen.toDouble(),
                    max: kVaultGenMaxLen.toDouble(),
                    divisions: kVaultGenMaxLen - kVaultGenMinLen,
                    label: '$_genLen',
                    onChanged: (v) => setState(() => _genLen = v.round()),
                  ),
                ),
                OutlinedButton(
                  onPressed: _generate,
                  child: Text(l10n.vltGenerate),
                ),
              ],
            ),
          ],
          SizedBox(height: formGap()),
          TextField(
            controller: _url,
            decoration: InputDecoration(
              labelText: l10n.vltUrl,
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: formGap()),
          TextField(
            controller: _note,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: l10n.vltNote,
              border: const OutlineInputBorder(),
            ),
          ),
          if (_isPassword) ...[
            Row(
              children: [
                TextButton.icon(
                  onPressed: _busy ? null : _checkPwned,
                  icon: _healthCheckIcon(_busy),
                  label: Text(l10n.vltCheckOne),
                ),
                if (_pwnedCount != null)
                  Expanded(
                    child: Text(
                      _pwnedCount! > 0
                          ? l10n.vltPwned(_pwnedCount.toString())
                          : l10n.vltSafe,
                      style: TextStyle(
                        fontSize: fontSizeXs(),
                        color: _pwnedCount! > 0
                            ? context.tokens.dangerBright
                            : context.tokens.successBright,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          // 三轮 BugB：校验错误内联显示（表单列尾红字，弹层内必可见——
          // SnackBar 挂页面 Scaffold 会被弹层盖住，用户实锚）
          if (_formError != null)
            Text(
              _formError!,
              style: TextStyle(
                fontSize: fontSizeXs(),
                color: context.tokens.dangerBright,
              ),
            ),
          SizedBox(height: blockGap()),
        ],
      ),
    );
    return FormSheetViewportLayout(
      // 批A4 统一新增风格（速记同款）：标题=条目类型名（新增/编辑通用）
      title: Text(vaultTypeName(_type, l10n)),
      actions: formDialogActions(
        context,
        onDelete: widget.existing == null
            ? null
            : () async {
                await ref
                    .read(dbProvider)
                    .vaultDao
                    .softDeleteEntry(widget.existing!.uuid);
                // 审查 B5-017：条目删除后回收证件照 blob（统一照片管线；
                // 取既有持久化照片 ∪ 本次新增照片并去重；store.delete 为
                // best-effort 不抛——条目已删，失败最多留孤儿文件，不反噬条目）。
                final toDelete = <String>{
                  ...parsePhotoMeta(widget.existing!.photoMeta)
                      .map((p) => p.file),
                  ..._photos.map((p) => p.file),
                };
                if (toDelete.isNotEmpty) {
                  final photoSvc = ref.read(photoServiceProvider);
                  for (final f in toDelete) {
                    await photoSvc.delete(
                      ItemPhotoMetaEntry(file: f),
                      groupId: widget.existing!.groupId,
                    );
                  }
                }
                if (context.mounted) Navigator.pop(context, true);
              },
        onCancel: () => Navigator.pop(context, false),
        onConfirm: _save,
      ),
      child: fields,
    );
  }
}

/// 条目类型图标
IconData vaultTypeIcon(String type) => switch (type) {
  'id_card' => Icons.badge_outlined,
  'totp' => Icons.timer_outlined,
  'bank_card' => Icons.credit_card_outlined,
  'ssh_key' => Icons.terminal_outlined,
  'passkey' => Icons.fingerprint,
  _ => Icons.key_outlined,
};

/// 条目类型显示名
String vaultTypeName(String type, AppLocalizations l10n) => switch (type) {
  'id_card' => l10n.vltTypeIdCard,
  'totp' => l10n.vltTypeTotp,
  'bank_card' => l10n.vltTypeBankCard,
  'ssh_key' => l10n.vltTypeSshKey,
  'passkey' => l10n.vltTypePasskey,
  _ => l10n.vltTypePassword,
};

/// 名称字段标签（语义随类型）
String vaultSiteLabel(String type, AppLocalizations l10n) => switch (type) {
  'id_card' => l10n.vltSiteIdCard,
  'totp' => l10n.vltSiteTotp,
  'bank_card' => l10n.vltSiteBankCard,
  'ssh_key' => l10n.vltSiteSshKey,
  'passkey' => l10n.vltSitePasskey,
  _ => l10n.vltSite,
};

String vaultUserLabel(String type, AppLocalizations l10n) => switch (type) {
  'id_card' => l10n.vltUserHolder,
  'bank_card' => l10n.vltUserHolder,
  'ssh_key' => l10n.vltUserSsh,
  _ => l10n.vltUsername,
};

String vaultSecretLabel(String type, AppLocalizations l10n) => switch (type) {
  'id_card' => l10n.vltFieldNumber,
  'totp' => l10n.vltFieldTotpSecret,
  'bank_card' => l10n.vltFieldCardNo,
  'ssh_key' => l10n.vltFieldPrivateKey,
  'passkey' => l10n.vltFieldRecovery,
  _ => l10n.vltPassword,
};

/// passkey 验证器显示名（存码不存文案——换语言显示跟随）
String vaultAuthLabel(String code, AppLocalizations l10n) => switch (code) {
  'icloud' => l10n.vltAuthIcloud,
  'browser' => l10n.vltAuthBrowser,
  'hardware' => l10n.vltAuthHardware,
  'manager' => l10n.vltAuthManager,
  _ => l10n.vltAuthOther,
};

/// 保险库批量体检（2026-10-26 恢复件：原列表头按钮随批B 退役，现挂物品域
/// 齿轮菜单·功能类）。全量 password 条目（含箱内）HIBP 检查，结果=弹层
/// 泄露清单（点击行→编辑弹窗改密）。审查锚沿用：CR-B5-002 仅密码类（证件
/// 号/卡号/TOTP secret 语义不同，不送第三方）/CR-B5-007 限并发 4 /
/// CR-B5-005 客户端释放。
Future<void> showVaultHealthSheet(BuildContext context, WidgetRef ref,
    {HibpRangeClient Function()? clientFactory}) async {
  final l10n = AppLocalizations.of(context)!;
  final entries = await ref.read(vaultEntriesProvider.future);
  final targets = [
    for (final e in entries)
      if (e.entryType == 'password') e, // CR-B5-002
  ];
  if (!context.mounted) return;
  if (targets.isEmpty) {
    showAppSnackBar(context, message: l10n.vltCheckNone);
    return;
  }
  //（2026-11-12 全屏铺开批⑦：体检结果全屏——展示型）
  await showDtSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: l10n.vltCheckAll,
    onWillClose: FormCloseGuard().intercept,
    builder: (_) => _VaultHealthSheet(targets: targets, clientFactory: clientFactory),
  );
}

class _VaultHealthSheet extends ConsumerStatefulWidget {
  const _VaultHealthSheet({required this.targets, this.clientFactory});

  final List<VaultEntry> targets;
  final HibpRangeClient Function()? clientFactory; // 测试注入位

  @override
  ConsumerState<_VaultHealthSheet> createState() => _VaultHealthSheetState();
}

class _VaultHealthSheetState extends ConsumerState<_VaultHealthSheet> {
  final _pwned = <String, int>{}; // uuid -> 泄露次数
  var _done = 0;
  var _fail = 0;
  var _running = true;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    final client =
        widget.clientFactory?.call() ?? HibpRangeClient();
    try {
      // CR-B5-007：分块并发 4；dispose 后停止派发
      for (var i = 0; i < widget.targets.length; i += 4) {
        if (!mounted) return;
        final chunk = widget.targets.skip(i).take(4);
        final results = await Future.wait([
          for (final e in chunk)
            client.queryPassword(e.password).then<MapEntry<String, int>?>(
                  (n) => MapEntry(e.uuid, n),
                  onError: (_) => null,
                ),
        ]);
        if (!mounted) return;
        setState(() {
          for (final r in results) {
            if (r == null) {
              _fail++;
            } else {
              _pwned[r.key] = r.value;
            }
          }
          _done += results.length;
        });
      }
    } finally {
      client.close(); // CR-B5-005
    }
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // 泄露清单（次数降序——最危险在最上）
    final leaked = [
      for (final e in widget.targets)
        if ((_pwned[e.uuid] ?? 0) > 0) e,
    ]..sort((a, b) => _pwned[b.uuid]!.compareTo(_pwned[a.uuid]!));
    final pwnedCount = leaked.length;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(sectionPadding(), sectionPadding(),
                sectionPadding(), fineGap()),
            child: Text(l10n.vltCheckAll, style: textTitle(context)),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
            child: _running
                ? Text(
                    l10n.vltHealthProgress(
                        _done.toString(), widget.targets.length.toString()),
                    style: textBodySecondary(context))
                : Row(children: [
                    Icon(
                      pwnedCount > 0
                          ? Icons.warning_amber_outlined
                          : Icons.verified_outlined,
                      size: fontSizeMd(),
                      color: pwnedCount > 0
                          ? context.tokens.dangerBright
                          : context.tokens.successBright,
                    ),
                    SizedBox(width: tightGap()),
                    Expanded(
                      child: Text(
                        pwnedCount > 0
                            ? l10n.vltPwnedCount(pwnedCount.toString())
                            : l10n.vltSafe,
                        style: textBodySecondary(context),
                      ),
                    ),
                  ]),
          ),
          SizedBox(height: rowGap()),
          if (leaked.isNotEmpty)
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
                itemCount: leaked.length,
                itemBuilder: (_, i) {
                  final e = leaked[i];
                  return Padding(
                    padding: EdgeInsets.only(bottom: tightGap() / 2),
                    child: RecordCard(
                      child: ListTile(
                        leading: Icon(Icons.password_outlined,
                            color: context.tokens.dangerBright),
                        title: Text(e.site,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: e.username.isEmpty
                            ? null
                            : Text(e.username,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                        trailing: Text(
                          l10n.vltPwned(_pwned[e.uuid].toString()),
                          style: textCaption(context).copyWith(
                              color: context.tokens.dangerBright),
                        ),
                        onTap: () {
                          // pop 本层再开编辑（showDomainMenuSheet 先例同款）
                          Navigator.pop(context);
                          showVaultEntryDialog(context, existing: e);
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          if (!_running && _fail > 0)
            Padding(
              padding: EdgeInsets.fromLTRB(sectionPadding(), fineGap(),
                  sectionPadding(), sectionPadding()),
              child: Text(
                l10n.vltCheckNetFail(_fail.toString()),
                style: textCaption(context)
                    .copyWith(color: context.tokens.dangerBright),
              ),
            ),
          SizedBox(height: blockGap()),
        ],
      ),
    );
  }
}
