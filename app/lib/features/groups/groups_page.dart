/// 家庭共享组管理页（组列表 / 成员 / 邀请）：
/// 组列表（创建/加入）→ 组详情（成员/邀请/角色/移除/退出解散）。
/// 邀请码即一次性口令（GDEK 随码下发），带外传给家人；server 零解密。
library;

import '../../core/clipboard.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/config.dart';
import '../../core/avatar.dart' show AvatarBadge;
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../sync/profile_service.dart' show UserProfile, openGroupProfile;
import 'group_service.dart';
import 'providers.dart';
import 'share_tree.dart';

class GroupsPage extends ConsumerStatefulWidget {
  const GroupsPage({super.key});

  @override
  ConsumerState<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends ConsumerState<GroupsPage> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() op) async {
    setState(() => _busy = true);
    try {
      await op();
    } catch (e) {
      if (mounted) {
        showAppSnackBar(
          context,
          message: errorMessageOf(AppLocalizations.of(context)!, e),
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = ref.watch(groupsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.groupPageTitle)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(groupsProvider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AppListTile(
              icon: Icons.group_add_outlined,
              title: l10n.groupCreate,
              enabled: !_busy,
              onTap: () => _run(_create),
            ),
            AppListTile(
              icon: Icons.login_outlined,
              title: l10n.groupJoin,
              enabled: !_busy,
              onTap: () => _run(_join),
            ),
            groupDivider(),
            groups.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: EdgeInsets.all(sectionPadding()),
                child: Text(
                  errorMessageOf(l10n, e),
                  style: TextStyle(color: context.tokens.textTertiary),
                ),
              ),
              data: (list) => list.isEmpty
                  ? Padding(
                      padding: EdgeInsets.all(sectionPadding() * 2),
                      child: Center(
                        child: Text(
                          l10n.groupEmpty,
                          style: TextStyle(color: context.tokens.textTertiary),
                        ),
                      ),
                    )
                  : Column(
                      children: [
                        for (final g in list)
                          AppListTile(
                            icon: Icons.family_restroom_outlined,
                            title: g.name,
                            subtitle: Text(
                              g.canWrite
                                  ? l10n.groupRoleReadwrite
                                  : l10n.groupRoleReadonly,
                              style: textCaption(context),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            // unify U3 P5：每次进组详情拉最新成员/组数据（缓存不刷根因）
                            onTap: () {
                              ref
                                ..invalidate(groupMembersProvider(g.groupId))
                                ..invalidate(groupsProvider);
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => GroupDetailPage(group: g),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context)!;
    final name = await promptNewName(
      context,
      title: l10n.groupCreate,
      label: l10n.groupCreateHint,
    );
    if (name == null) return;
    if (!mounted) return; // 弹层期间页面已释放（ref 于 dispose 后禁用）
    await ref.read(groupServiceProvider).createGroup(name);
    // 建组含身份密钥+信封加密（秒级）——期间页面可能被退出（2026-11-24
    // e2e 实锚：CI 负载下慢于测试停留，dispose 后 ref.invalidate 抛
    // "Cannot use ref after the widget was disposed"）
    if (!mounted) return;
    ref.invalidate(groupsProvider);
    showAppSnackBar(context, message: l10n.groupCreated);
  }

  Future<void> _join() async {
    final l10n = AppLocalizations.of(context)!;
    var code = '';
    // unify U2 P3：App 端支持扫码加入（web 无相机场景只手输——拍板⑥）
    if (!kIsWeb) {
      final scanned = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const _InviteScannerPage()),
      );
      if (scanned != null && scanned.isNotEmpty) {
        code = scanned.trim().toUpperCase();
      }
    }
    if (code.isEmpty) {
      if (!mounted) return;
      // 2026-09-29 治理批：改走 showPromptForm 统一件（controller 由弹层
      // State 持有，根治 await 后 dispose 撞退出动画——坑档 §二.12）
      final v = await showPromptForm(
        context,
        title: l10n.groupJoin,
        fields: [
          PromptField(
            reqMark(l10n.groupJoinHint),
            autofocus: true,
            capitalization: TextCapitalization.characters,
          ),
        ],
      );
      final typed = v is List && v.isNotEmpty ? v.first.trim() : '';
      if (typed.isEmpty) return;
      code = typed;
    }
    if (!mounted) return; // 前面多处 await（扫码/表单）后页面可能已释放
    await ref.read(groupServiceProvider).joinGroup(code);
    if (!mounted) return;
    ref.invalidate(groupsProvider);
    showAppSnackBar(context, message: l10n.groupJoined);
  }
}

/// 邀请码扫码页（unify U2 P3）：识别 8-32 位防混淆大写字母数字即返回。
class _InviteScannerPage extends StatefulWidget {
  const _InviteScannerPage();

  @override
  State<_InviteScannerPage> createState() => _InviteScannerPageState();
}

class _InviteScannerPageState extends State<_InviteScannerPage> {
  final MobileScannerController _controller = MobileScannerController();
  bool _done = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static final _codeRe = RegExp(r'^[2-9A-HJKMNP-Z]{8,32}$');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.groupScanJoin)),
      body: Stack(
        children: [
          MobileScanner(
            controller: _controller,
            errorBuilder: (ctx, err) => Center(
              child: Padding(
                padding: EdgeInsets.all(sectionPadding()),
                child: Text(
                  l10n.scanCameraFailed(err.errorCode.name),
                  style: TextStyle(
                    fontSize: fontSizeSm(),
                    color: Theme.of(ctx).colorScheme.error,
                  ),
                ),
              ),
            ),
            onDetect: (capture) {
              if (_done) return;
              for (final bar in capture.barcodes) {
                final raw = bar.rawValue?.trim().toUpperCase() ?? '';
                if (_codeRe.hasMatch(raw)) {
                  _done = true;
                  Navigator.of(context).pop(raw);
                  return;
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class GroupDetailPage extends ConsumerWidget {
  const GroupDetailPage({super.key, required this.group});

  /// 入口快照（初值）；build 内优先取 groupsProvider 最新值——
  /// 开关/改名等变更即时反映（反馈实锚：join_open 曾需退出重进才见）
  final GroupInfo group;

  GroupInfo _liveGroup(WidgetRef ref) {
    final list = ref.watch(groupsProvider).valueOrNull;
    final hit = list?.where((g) => g.groupId == group.groupId).firstOrNull;
    return hit ?? group;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final group = _liveGroup(ref);
    final members = ref.watch(groupMembersProvider(group.groupId));
    return Scaffold(
      appBar: AppBar(title: Text(group.name)),
      body: members.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: EdgeInsets.all(sectionPadding()),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.groupMembersLoadError,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: context.tokens.textTertiary,
                ),
              ),
              SizedBox(height: fineGap()),
              Text('$e', style: textCaption(context)),
            ],
          ),
        ),
        data: (list) {
          final me = list.where((m) => m.isMe).isEmpty
              ? null
              : list.firstWhere((m) => m.isMe).userId;
          final isOwner = me != null && me == group.createdBy;
          return ListView(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  sectionPadding(),
                  blockGap(),
                  sectionPadding(),
                  fineGap(),
                ),
                child: Text(
                  l10n.groupMembersTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: context.tokens.textTertiary,
                  ),
                ),
              ),
              // 账号体系批（2026-10-16）：成员昵称头像走组内密文 profile
              // （enc_profile GDEK 解密；无 profile/解密失败回落 user_id）
              for (final m in list)
                FutureBuilder<UserProfile?>(
                  future: _memberProfile(ref, m),
                  builder: (_, snap) {
                    final p = snap.data;
                    final name = (p?.name.isNotEmpty ?? false)
                        ? p!.name
                        : _shortId(m.userId);
                    return ListTile(
                      leading: AvatarBadge(
                        avatarId: p?.avatar,
                        size: 40,
                        fallbackShield: false,
                      ),
                      title: Text(
                        '$name${m.isMe ? l10n.groupMeSuffix : ''}'
                        '${m.userId == group.createdBy ? ' · ${l10n.groupOwnerBadge}' : ''}',
                      ),
                      subtitle: Text(
                        m.canWrite
                            ? l10n.groupRoleReadwrite
                            : l10n.groupRoleReadonly,
                        style: textCaption(context),
                      ),
                      // 成员管理（角色/移除→GDEK 轮换）限组主（审查 CR-A5-006：
                      // 轮换服务端已限创建者；非组主移除成员会留「撤销不轮换」缺口，
                      // UI 与服务端授权边界对齐——组主=家庭组治理者）
                      trailing: (isOwner && !m.isMe)
                          ? IconButton(
                              icon: const Icon(Icons.more_vert),
                              onPressed: () => _memberMenu(context, ref, m),
                            )
                          : null,
                    );
                  },
                ),
              // 共享范围目录树（unify U1b：五域树形勾选，scope=唯一事实源）；
              // 审查 B1 P3 余项：只读成员同样展示整树（可查看谁共享了什么），
              // readOnly 令所有勾选/操作禁用——旧实现整块隐藏，成员无从了解
              // 共享范围。
              groupDivider(),
              ShareTreeSection(group: group, readOnly: !group.canWrite),
              groupDivider(),
              // 加入管控（unify U2 拍板③：组主开关，关闭=码兑换全拒）
              if (isOwner)
                SwitchListTile(
                  secondary: Icon(
                    group.joinOpen
                        ? Icons.lock_open_outlined
                        : Icons.lock_outline,
                    color: context.tokens.textTertiary,
                  ),
                  title: Text(l10n.groupJoinOpenTitle),
                  subtitle: Text(
                    l10n.groupJoinOpenSub,
                    style: textCaption(context),
                  ),
                  value: group.joinOpen,
                  onChanged: (v) => _setJoinOpen(context, ref, v),
                ),
              if (group.canWrite)
                AppListTile(
                  icon: Icons.person_add_alt_outlined,
                  title: l10n.groupInvite,
                  onTap: () => _invite(context, ref),
                ),
              if (group.canWrite)
                AppListTile(
                  icon: Icons.link_outlined,
                  title: l10n.groupInvitesManage,
                  subtitle: Text(
                    l10n.groupInviteHint,
                    style: textCaption(context),
                  ),
                  onTap: () => _manageInvites(context, ref),
                ),
              groupDivider(),
              if (isOwner)
                AppListTile(
                  icon: Icons.delete_forever,
                  title: l10n.groupDissolve,
                  iconColor: context.tokens.dangerBright,
                  titleStyle: TextStyle(color: context.tokens.dangerBright),
                  onTap: () => _dissolve(context, ref),
                )
              else
                AppListTile(
                  icon: Icons.logout,
                  title: l10n.groupLeave,
                  onTap: () => _leave(context, ref, me),
                ),
            ],
          );
        },
      ),
    );
  }

  /// 成员密文 profile 解析（gdek 缓存于 keyStore——gdekFor 复用信封链）；
  /// 进程级缓存防列表滚动重复解密
  static final _memberProfileCache = <String, Future<UserProfile?>>{};
  Future<UserProfile?> _memberProfile(WidgetRef ref, GroupMemberInfo m) async {
    final g = group;
    // encProfile 参与 key：资料从无到有/更新后必须重算；旧 key 只有
    // group:user，首次 null 会被永久缓存（成员头像昵称不出现实锚）。
    final key = '${g.groupId}:${m.userId}:${m.encProfile?.hashCode ?? 0}';
    return _memberProfileCache.putIfAbsent(key, () async {
      try {
        final gdek = await ref.read(groupServiceProvider).gdekFor(g.groupId);
        return await openGroupProfile(m.encProfile, gdek);
      } catch (_) {
        return null; // 无信封/锁定态——回落 id 短显
      }
    });
  }

  /// user_id 短显（u_ab12cd34 → ab12cd…；前缀 u_ 去除）
  static String _shortId(String uid) =>
      uid.length <= 8 ? uid : '${uid.substring(0, 8)}…';

  /// 组页统一错误提示（重复块治理 2026-10-22）：catch 后只做一件事——
  /// errorMessageOf + 错误 SnackBar。调用方负责 mounted 守卫（异步缝隙
  /// 后的 context 使用必须在调用点判，助手内判不消 analyzer 告警）。
  static void _showError(
    BuildContext context,
    AppLocalizations l10n,
    Object e,
  ) {
    showAppSnackBar(context, message: errorMessageOf(l10n, e), isError: true);
  }

  Future<void> _memberMenu(
    BuildContext context,
    WidgetRef ref,
    GroupMemberInfo m,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final action = await showActionSheet<String>(
      context,
      actions: [
        if (m.canWrite)
          (
            l10n.groupMakeReadonly,
            Icons.visibility_outlined,
            l10n.groupMakeReadonly,
            danger: false,
          )
        else
          (
            l10n.groupMakeReadwrite,
            Icons.edit_outlined,
            l10n.groupMakeReadwrite,
            danger: false,
          ),
        (
          l10n.groupRemoveMember,
          Icons.person_remove_outlined,
          l10n.groupRemoveMember,
          danger: true,
        ),
      ],
    );
    if (action == null || !context.mounted) return;
    try {
      if (action == l10n.groupRemoveMember) {
        final ok = await confirmDangerous(
          context,
          title: l10n.groupRemoveMember,
          message: l10n.groupRemoveConfirm,
          confirmLabel: l10n.groupRemoveMember,
        );
        if (!ok) return;
        await ref
            .read(groupServiceProvider)
            .removeMember(group.groupId, m.userId);
        // V2a：移除成员 → GDEK 轮换（其缓存旧密钥无法解新数据）
        if (context.mounted) {
          showAppSnackBar(context, message: l10n.groupRotating);
        }
        try {
          await ref.read(groupServiceProvider).rotateGroup(group.groupId);
          if (context.mounted) {
            showAppSnackBar(context, message: l10n.groupRotatedDone);
          }
        } catch (e) {
          if (context.mounted) {
            showAppSnackBar(
              context,
              message: l10n.groupRotateFailed(errorMessageOf(l10n, e)),
              isError: true,
            );
          }
        }
      } else {
        final role = m.canWrite ? 'readonly' : 'readwrite';
        await ref
            .read(groupServiceProvider)
            .updateMemberRole(group.groupId, m.userId, role);
      }
      ref.invalidate(groupMembersProvider(group.groupId));
    } catch (e) {
      if (context.mounted) _showError(context, l10n, e);
    }
  }

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    // 角色选择（unify U2 P1：带图标+副标题的选项行）。
    // ListTile 结构：leading/title/subtitle 语义分离导出（Checkbox/Icon 与 Text
    // 同 Row 时文本不进语义树——e2e-family 实锚，无障碍同理不可读）
    final role = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.groupInviteRoleLabel),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'readwrite'),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.edit_outlined),
              title: Text(
                l10n.groupRoleReadwrite,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                l10n.groupRoleReadwriteSub,
                style: TextStyle(
                  fontSize: fontSizeXs(),
                  color: ctx.tokens.textTertiary,
                ),
              ),
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, 'readonly'),
            child: ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.visibility_outlined),
              title: Text(
                l10n.groupRoleReadonly,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                l10n.groupRoleReadonlySub,
                style: TextStyle(
                  fontSize: fontSizeXs(),
                  color: ctx.tokens.textTertiary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (role == null || !context.mounted) return;
    try {
      final invite = await ref
          .read(groupServiceProvider)
          .createInvite(group.groupId, role: role);
      if (!context.mounted) return;
      await _showInviteCode(context, l10n, invite);
    } catch (e) {
      if (context.mounted) _showError(context, l10n, e);
    }
  }

  /// 组主切换加入开关（unify U2 拍板③）
  Future<void> _setJoinOpen(
    BuildContext context,
    WidgetRef ref,
    bool open,
  ) async {
    try {
      await ref.read(groupServiceProvider).setJoinOpen(group.groupId, open);
      ref.invalidate(groupsProvider);
    } catch (e) {
      if (context.mounted) {
        showAppSnackBar(
          context,
          message: errorMessageOf(AppLocalizations.of(context)!, e),
          isError: true,
        );
        ref.invalidate(groupsProvider);
      }
    }
  }

  String _inviteStatusLabel(AppLocalizations l10n, String status) =>
      switch (status) {
        'used' => l10n.inviteStatusUsed,
        'expired' => l10n.inviteStatusExpired,
        'revoked' => l10n.inviteStatusRevoked,
        _ => l10n.inviteStatusActive,
      };

  /// 邀请管理（unify U2 P2/P4）：全生命周期列表（有效/已用完/过期/已吊销
  /// + 兑换日志谁何时用）+ 未用码二维码常显 + 吊销。
  Future<void> _manageInvites(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    List<GroupInviteInfo> invites;
    try {
      invites = await ref.read(groupServiceProvider).listInvites(group.groupId);
    } catch (e) {
      if (context.mounted) _showError(context, l10n, e);
      return;
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.groupInvitesManage),
        content: SizedBox(
          width: dialogWidthNarrow(),
          child: invites.isEmpty
              ? Text(l10n.groupInviteNone)
              : SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final inv in invites)
                        ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            inv.code,
                            style: TextStyle(
                              letterSpacing: inviteCodeLetterSpacing(),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${_inviteStatusLabel(l10n, inv.status)}'
                            ' · ${inv.role == 'readwrite' ? l10n.groupRoleReadwrite : l10n.groupRoleReadonly}'
                            ' · ${l10n.groupInviteUsed('${inv.usedCount}', '${inv.maxUses}')}'
                            '${_usedLogLine(inv)}',
                            style: TextStyle(
                              fontSize: fontSizeXs(),
                              color: ctx.tokens.textTertiary,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (inv.status == 'active')
                                IconButton(
                                  tooltip: l10n.inviteShowQr,
                                  icon: const Icon(Icons.qr_code_2_outlined),
                                  onPressed: () => _showInviteCode(
                                    ctx,
                                    l10n,
                                    GroupInvite(
                                      code: inv.code,
                                      groupId: group.groupId,
                                      role: inv.role,
                                    ),
                                  ),
                                ),
                              if (inv.status == 'active')
                                TextButton(
                                  onPressed: () async {
                                    final ok = await confirmDangerous(
                                      ctx,
                                      title: l10n.groupInviteRevoke,
                                      message: l10n.groupInviteRevokeConfirm,
                                      confirmLabel: l10n.groupInviteRevoke,
                                    );
                                    if (!ok) return;
                                    try {
                                      await ref
                                          .read(groupServiceProvider)
                                          .revokeInvite(
                                            group.groupId,
                                            inv.code,
                                          );
                                    } catch (e) {
                                      if (ctx.mounted) _showError(ctx, l10n, e);
                                    }
                                    if (ctx.mounted) Navigator.pop(ctx);
                                  },
                                  child: Text(
                                    l10n.groupInviteRevoke,
                                    style: TextStyle(
                                      color: ctx.tokens.dangerBright,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }

  static String _shortUid(String uid) =>
      uid.length <= 10 ? uid : uid.substring(0, 10);

  /// 先出示 SnackBar 再 pop 的统一件（审查 B1 P3）——pop 后用已弹出 route
  /// 的 context 取 messenger 依赖时序巧合，真机可能取错；退出/解散共用。
  static void _popWithSnackBar(BuildContext context, String message) {
    showAppSnackBar(context, message: message);
    Navigator.of(context).pop();
  }

  /// 兑换日志行（谁用了——短 uid 并排）；无记录返回空串
  static String _usedLogLine(GroupInviteInfo inv) => inv.usedLog.isEmpty
      ? ''
      : '\n${inv.usedLog.map((u) => _shortUid(u.userId)).join(' · ')}';

  Future<void> _showInviteCode(
    BuildContext context,
    AppLocalizations l10n,
    GroupInvite invite,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.groupInviteTitle),
        content: SizedBox(
          width: dialogWidthNarrow(),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.groupInviteHint,
                  style: TextStyle(
                    fontSize: fontSizeXs(),
                    color: ctx.tokens.textTertiary,
                  ),
                ),
                SizedBox(height: formGap()),
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.all(formGap()),
                  child: QrImageView(data: invite.code, size: inviteQrSize()),
                ),
                SizedBox(height: formGap()),
                SelectableText(
                  invite.code,
                  style: TextStyle(
                    fontSize: fontSizeLg(),
                    fontWeight: FontWeight.w700,
                    letterSpacing: inviteCodeDigestSpacing(),
                  ),
                ),
                SizedBox(height: formGap()),
                OutlinedButton.icon(
                  icon: Icon(Icons.copy_outlined, size: fontSizeTitle()),
                  label: Text(l10n.groupCopyCode),
                  onPressed: () async {
                    await copyToClipboard(invite.code,
                        sensitive: true,
                        toastMessage: l10n.groupCopied,
                        context: ctx);
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.done),
          ),
        ],
      ),
    );
  }

  Future<void> _leave(BuildContext context, WidgetRef ref, String? me) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirmDangerous(
      context,
      title: l10n.groupLeave,
      message: l10n.groupLeaveConfirm,
      confirmLabel: l10n.groupLeave,
    );
    if (!ok || me == null || !context.mounted) return;
    try {
      await ref.read(groupServiceProvider).removeMember(group.groupId, me);
      ref.invalidate(groupsProvider);
      if (context.mounted) {
        _popWithSnackBar(context, l10n.groupLeave);
      }
    } catch (e) {
      if (context.mounted) _showError(context, l10n, e);
    }
  }

  Future<void> _dissolve(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirmDangerous(
      context,
      title: l10n.groupDissolve,
      message: l10n.groupDissolveConfirm,
      confirmLabel: l10n.groupDissolve,
    );
    if (!ok || !context.mounted) return;
    try {
      await ref.read(groupServiceProvider).deleteGroup(group.groupId);
      ref.invalidate(groupsProvider);
      if (context.mounted) {
        _popWithSnackBar(context, l10n.groupDissolve);
      }
    } catch (e) {
      if (context.mounted) _showError(context, l10n, e);
    }
  }
}
