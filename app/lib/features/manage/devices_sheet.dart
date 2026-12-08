/// 我的设备弹层（设备会话管理 UI，2026-10-27）：
/// 管理→账户组「我的设备」行入口——本人配对设备列表（label/最后活跃/
/// 当前标记）+ 单台吊销。语义：吊销=该设备同步访问立即失效（设备本地
/// 数据不受影响）；当前设备亦可吊销（项目决策：数据完全归用户掌控，
/// 仅以强警告+二次确认防手滑）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../features/ledger/providers.dart' show dbProvider;
import '../../l10n/app_localizations.dart';
import '../sync/account_flows.dart'
    show SessionRevokedException, fetchSessions, invalidateAccountScoped,
        revokeSession, wipeToFresh;
import '../sync/wipe_progress_page.dart' show runWipeWithProgress;
import '../sync/meta_keys.dart' show kMetaBaseUrl;
import '../sync/sync_providers.dart' show tokenStoreProvider;

/// 打开「我的设备」弹层。[client] 测试注入（widget 测试零真网络）。
/// 无需外部 ref——弹层内部自取（Consumer）。
Future<void> showDevicesSheet(BuildContext context, {http.Client? client}) {
  //（2026-11-12 全屏铺开批⑦：展示型列表全屏——无输入，guard 空挂直关）
  final l10n = AppLocalizations.of(context)!;
  return showDtSheet<void>(
    context: context,
    fullscreen: true,
    fullscreenTitle: l10n.devicesTitle,
    onWillClose: FormCloseGuard().intercept,
    builder: (sctx) => DevicesSheet(client: client),
  );
}

class DevicesSheet extends ConsumerStatefulWidget {
  const DevicesSheet({super.key, this.client});

  final http.Client? client; // 测试注入位

  @override
  ConsumerState<DevicesSheet> createState() => _DevicesSheetState();
}

class _DevicesSheetState extends ConsumerState<DevicesSheet> {
  List<Map<String, dynamic>>? _items;
  String? _error;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _error = null;
      _items = null;
    });
    try {
      final db = ref.read(dbProvider);
      final base = await db.getMeta(kMetaBaseUrl) ?? '';
      final token = await ref.read(tokenStoreProvider).read() ?? '';
      if (base.isEmpty || token.isEmpty) {
        setState(() => _items = const []);
        return;
      }
      final list = await fetchSessions(base, token, client: widget.client);
      if (mounted) setState(() => _items = list);
    } on SessionRevokedException {
      // 本设备已被远程吊销（2026-10-28：打开设备页是用户在场时机）→
      // 全屏擦除进度页（完成回初始态；进度页自带失败重试）
      if (!mounted) return;
      await runWipeWithProgress(context, action: (c) async {
        await wipeToFresh(c, c.read(dbProvider));
        invalidateAccountScoped(c);
      });
      return;
    } catch (e) {
      if (!mounted) return;
      final msg = e.toString();
      setState(() => _error = msg.contains('404')
          ? AppLocalizations.of(context)!.devicesUnsupported
          : AppLocalizations.of(context)!.devicesLoadFail(
              msg.replaceFirst('Exception: ', '')));
    }
  }

  /// 生成配对码入口已撤（2026-10-31 项目决策：配对码唯一入口=账号页
  /// 「添加新设备」——设备弹层内旧入口冗余，删除减混淆）

  Future<void> _revoke(Map<String, dynamic> s) async {
    final l10n = AppLocalizations.of(context)!;
    final isCurrent = s['current'] == true;
    final ok = await confirmDangerous(
      context,
      title: l10n.deviceRevokeTitle,
      message: isCurrent ? l10n.deviceRevokeCurrentBody : l10n.deviceRevokeBody,
      confirmLabel: l10n.deviceRevoke,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      final db = ref.read(dbProvider);
      final base = await db.getMeta(kMetaBaseUrl) ?? '';
      final token = await ref.read(tokenStoreProvider).read() ?? '';
      await revokeSession(base, token, s['id'] as String,
          client: widget.client);
      if (!mounted) return;
      if (isCurrent) {
        // 当前设备已吊销：全屏擦除进度页（清除完毕前不可操作/不可返回，
        // 完成回初始未登录态——2026-10-28 项目决策，杜绝锁门窗口）
        await runWipeWithProgress(context, action: (c) async {
          await wipeToFresh(c, c.read(dbProvider));
          invalidateAccountScoped(c);
        });
        return;
      }
      showAppSnackBar(context, message: l10n.deviceRevoked);
      await _load();
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context,
            message: e.toString().replaceFirst('Exception: ', ''),
            isError: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _fmt(String? iso) => formatLastUsed(iso);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
                sectionPadding(), sectionPadding(), sectionPadding(), fineGap()),
            child: Text(l10n.devicesTitle, style: textTitle(context)),
          ),
          if (_error != null)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
              child: Row(children: [
                Icon(Icons.error_outline,
                    size: fontSizeMd(), color: context.tokens.dangerBright),
                SizedBox(width: tightGap()),
                Expanded(
                  child: Text(_error!,
                      style: textBodySecondary(context)
                          .copyWith(color: context.tokens.dangerBright)),
                ),
              ]),
            )
          else ...[
            if (_items == null)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
              )
            else if (_items!.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(
                    horizontal: sectionPadding(), vertical: rowGap()),
                child: Text(l10n.devicesEmpty,
                    style: textBodySecondary(context)),
              )
            else
              Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: sectionPadding()),
                itemCount: _items!.length,
                itemBuilder: (_, i) {
                  final s = _items![i];
                  final isCurrent = s['current'] == true;
                  return Padding(
                    padding: EdgeInsets.only(bottom: tightGap() / 2),
                    child: RecordCard(
                      child: ListTile(
                        leading: Icon(
                          isCurrent ? Icons.smartphone : Icons.devices_other,
                          color: isCurrent
                              ? context.tokens.successBright
                              : context.tokens.textTertiary,
                        ),
                        title: Row(children: [
                          Flexible(
                            child: Text(
                              (s['label'] as String?) ?? 'device',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isCurrent) ...[
                            SizedBox(width: tightGap()),
                            Text(l10n.deviceCurrent,
                                style: textCaption(context).copyWith(
                                    color: context.tokens.successBright)),
                          ],
                        ]),
                        subtitle: Text(
                          // 2026-10-31 隐私批：会话不留存/不展示 IP+UA（负责人
                          // 拍板）——label 即设备标识
                          l10n.deviceLastUsed(_fmt(s['last_used_at'] as String?)),
                          style: textCaption(context),
                        ),
                        // 吊销按钮只给其他设备——当前设备的退出=吊销本机
                        // （2026-10-29 拍板：退出登录已含清库+吊销，双入口冗余）
                        trailing: isCurrent
                            ? null
                            : IconButton(
                          tooltip: l10n.deviceRevoke,
                          icon: Icon(Icons.link_off,
                              color: context.tokens.dangerBright),
                          onPressed: _busy ? null : () => _revoke(s),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],  // else ...[ 闭合
          SizedBox(height: blockGap()),
        ],
      ),
    );
  }
}

/// ISO（UTC）→ 本地时间 'yyyy-MM-dd HH:mm'（2026-10-27 验收批：原实现
/// 直接截 UTC 显示，用户实锚「晚 8 小时」）。无值/解析失败 → '—'。
String formatLastUsed(String? iso) {
  if (iso == null || iso.isEmpty) return '—';
  final t = DateTime.tryParse(iso);
  if (t == null) return '—';
  final l = t.toLocal();
  String two(int v) => v.toString().padLeft(2, '0');
  return '${l.year}-${two(l.month)}-${two(l.day)} ${two(l.hour)}:${two(l.minute)}';
}
// uaSummary 已撤（2026-10-31 隐私批：会话不留存 UA/IP——项目决策）
