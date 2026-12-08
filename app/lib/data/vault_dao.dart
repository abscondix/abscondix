import 'package:drift/drift.dart';
import '../core/errors.dart';

import '../../core/time.dart';
import '../../features/vault/totp.dart' show normalizeTotpSecret;
import '../../core/uuid.dart';
import 'app_db.dart';
import 'row_store.dart';
import 'tables.dart';

part 'vault_dao.g.dart';

/// 保险库条目实体（v1.2 P3；records 路由 `vault_entries`——H2 单表红利零迁表）。
/// 红线：password 明文只存在于内存/payload 密文，永不独立落盘、永不走 v3 明文管道
/// （2026-09-08 多端同步落地：vault_entries ∈ E2EE 门控集——仅 v4 密文管道上行，
/// 未启用 E2EE 纯本地；见 sync_dao.dart RowStoreTables.e2eeOnly）。
///
/// 条目类型（2026-09-14 标配扩展，**payload 字段扩展=零迁移**）：
/// password(默认) / id_card 证件 / totp 两步验证 / bank_card 银行卡 / ssh_key SSH 密钥。
/// 字段语义随类型：site=名称、username=账号/持有人、password=密码/号码/密钥/卡号；
/// 类型专属：validUntil(证件/卡到期)、issuer(签发机关/发卡行)、cardType(卡类型)。
class VaultEntry {
  VaultEntry({
    required this.uuid,
    this.ownerId = 'me',
    required this.createdAt,
    required this.updatedAt,
    this.deleted = false,
    required this.site,
    required this.username,
    required this.password,
    this.entryType = 'password',
    this.authenticator,
    this.validUntil,
    this.issuer,
    this.cardType,
    this.photoMeta,
    this.url,
    this.note,
    this.tags,
    this.groupId,
    DateTime? passwordUpdatedAt,
  }) : passwordUpdatedAt = passwordUpdatedAt ?? DateTime.parse(createdAt);

  final String uuid;
  final String ownerId;
  final String createdAt;
  final String updatedAt;
  final bool deleted;
  final String site;
  final String username;
  final String password;

  /// 'password' | 'id_card' | 'totp' | 'bank_card' | 'ssh_key' | 'passkey'
  final String entryType;

  /// passkey 保管（v1.3）：通行密钥所在验证器代码
  /// （'icloud' | 'browser' | 'hardware' | 'manager' | 'other'；null=未填）。
  /// 登记型字段——passkey 本体不可导出，此处只记「存在哪」+恢复代码（password 槽）。
  final String? authenticator;
  final String? validUntil;
  final String? issuer;
  final String? cardType;

  /// 照片元数据 JSON（2026-09-14：复用 items 照片管线；证件/银行卡照片）
  final String? photoMeta;
  final String? url;
  final String? note;
  final String? tags;
  final DateTime passwordUpdatedAt;

  /// 家庭共享（unify U2）：非空=组共享行（组 id CSV）；null=私有
  final String? groupId;

  static const entryTypes = ['password', 'id_card', 'totp', 'bank_card', 'ssh_key', 'passkey'];

  static VaultEntry fromWire(Map<String, Object?> j) => VaultEntry(
        uuid: j['uuid'] as String,
        ownerId: j['owner_id'] as String? ?? 'me',
        createdAt: j['created_at'] as String,
        updatedAt: j['updated_at'] as String,
        deleted: j['deleted'] as bool? ?? false,
        site: j['site'] as String,
        username: j['username'] as String,
        password: j['password'] as String,
        entryType: j['entry_type'] as String? ?? 'password',
        authenticator: j['authenticator'] as String?,
        validUntil: j['valid_until'] as String?,
        issuer: j['issuer'] as String?,
        cardType: j['card_type'] as String?,
        photoMeta: j['photo_meta'] as String?,
        url: j['url'] as String?,
        note: j['note'] as String?,
        tags: j['tags'] as String?,
        groupId: j['group_id'] as String?,
        passwordUpdatedAt:
            DateTime.tryParse(j['password_updated_at'] as String? ?? ''),
      );

  Map<String, Object?> toWire() => {
        'uuid': uuid,
        'owner_id': ownerId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'deleted': deleted,
        'site': site,
        'username': username,
        'password': password,
        'entry_type': entryType,
        'authenticator': authenticator,
        'valid_until': validUntil,
        'issuer': issuer,
        'card_type': cardType,
        'photo_meta': photoMeta,
        'url': url,
        'note': note,
        'tags': tags,
        'password_updated_at': passwordUpdatedAt.toIso8601String(),
      };
}

/// 密码保险库 DAO（v1.2 P3）。
@DriftAccessor(tables: [Records])
class VaultDao extends DatabaseAccessor<AppDb> with _$VaultDaoMixin {
  VaultDao(super.attachedDatabase);

  static const table = 'vault_entries';

  RowStore get _rs => attachedDatabase.rs;

  Future<String> insertEntry({
    required String site,
    required String username,
    required String password,
    String entryType = 'password',
    String? authenticator,
    String? validUntil,
    String? issuer,
    String? cardType,
    String? photoMeta,
    String? url,
    String? note,
    String? tags,
  }) async {
    if (site.trim().isEmpty) throw AppException('vlt_site_empty', field: 'site');
    // 账号类条目（密码/两步验证/通行密钥）账号必填；证件/银行卡/SSH 允许空
    if ((entryType == 'password' || entryType == 'totp' || entryType == 'passkey') &&
        username.trim().isEmpty) {
      throw AppException('vlt_user_empty', field: 'username');
    }
    // 密钥槽必填——例外：passkey 是登记型条目，恢复代码可空（不少站点不发）
    if (entryType != 'passkey' && password.isEmpty) {
      throw AppException('vlt_secret_empty', field: 'password');
    }
    if (!VaultEntry.entryTypes.contains(entryType)) {
      throw AppException('vlt_type_unknown', field: 'entryType');
    }
    if (entryType == 'totp' && normalizeTotpSecret(password) == null) {
      throw AppException('vlt_totp_base32', field: 'password');
    }
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put(table, VaultEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          site: site.trim(),
          username: username.trim(),
          password: password,
          entryType: entryType,
          authenticator: authenticator,
          validUntil: validUntil,
          issuer: issuer,
          cardType: cardType,
          photoMeta: photoMeta,
          url: url,
          note: note,
          tags: tags,
        ).toWire());
    return uuid;
  }

  /// 部分更新（null=不改）；改密码刷新 password_updated_at。
  Future<void> updateEntry(String uuid,
      {String? site,
      String? username,
      String? password,
      String? entryType,
      String? authenticator,
      String? validUntil,
      String? issuer,
      String? cardType,
      String? photoMeta,
      String? url,
      String? note,
      String? tags}) async {
    final j = await _rs.byUuid(table, uuid);
    if (j == null) return;
    // CR-B5-006：校验以**条目既有类型**为准（旧实现只看参数 entryType——
    // 既有 totp 条目不传 entryType 即可写入非法密钥绕过校验）
    final effectiveType =
        entryType ?? (j['entry_type'] as String?) ?? 'password';
    if (entryType != null && !VaultEntry.entryTypes.contains(entryType)) {
      throw AppException('vlt_type_unknown', field: 'entryType');
    }
    if (password != null &&
        password.isNotEmpty &&
        effectiveType == 'totp' &&
        normalizeTotpSecret(password) == null) {
      throw AppException('vlt_totp_base32', field: 'password');
    }
    // 账号类条目改账号时不得改成空（insert 同口径；仅当本次传入 username）
    if (username != null &&
        (effectiveType == 'password' ||
            effectiveType == 'totp' ||
            effectiveType == 'passkey') &&
        username.trim().isEmpty) {
      throw AppException('vlt_user_empty', field: 'username');
    }
    final now = nowUtcIso();
    await _rs.put(table, {
      ...j,
      if (site != null && site.trim().isNotEmpty) 'site': site.trim(),
      if (username != null) 'username': username.trim(),
      'entry_type': ?entryType,
      'authenticator': ?authenticator,
      if (password != null &&
          // passkey 登记型：恢复代码允许清空（''=真清空）；其余类型空串=不改
          (password.isNotEmpty || effectiveType == 'passkey')) ...{
        'password': password,
        'password_updated_at': now,
      },
      'valid_until': ?validUntil,
      'issuer': ?issuer,
      'card_type': ?cardType,
      // 空串=显式清空（photo_meta 契约：'[]'=清空，null=不改——同 items 域）
      'photo_meta': ?photoMeta,
      'url': ?url,
      'note': ?note,
      'tags': ?tags,
      'updated_at': now,
    });
  }

  Future<void> softDeleteEntry(String uuid) =>
      _rs.touchDeleted(table, uuid, true, nowUtcIso());

  /// 全部条目（未删），site 字典序（本地排序——payload 密文不可 SQL 排序）
  Stream<List<VaultEntry>> watchEntries() {
    return _rs.watch(table).map((rows) {
      final list = rows.map(VaultEntry.fromWire).toList()
        ..sort((a, b) {
          final c = a.site.compareTo(b.site);
          return c != 0 ? c : a.username.compareTo(b.username);
        });
      return list;
    });
  }

  Future<VaultEntry?> entryByUuid(String uuid) async {
    final j = await _rs.byUuid(table, uuid);
    return j == null ? null : VaultEntry.fromWire(j);
  }
}
