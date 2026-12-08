/// 组密钥缓存（批4）：GDEK 明文缓存进平台安全存储（键 `gdek_<groupId>`），
/// 使共享行的本地读写/同步转封**离线可用**（不必每次访问服务器）。
///
/// - 缓存来源：建组（生成 GDEK）/ 加入（邀请码解出）/ 取自己组信封（gdekFor）。
/// - 内存 Map 加速：稳态同步零 KeyVault 读。
/// - 密钥轮换（V2）时覆盖写。
library;

import '../../core/config.dart';
import '../../core/crypto/field_cipher.dart';
import '../../core/crypto/group_key.dart';
import '../../core/crypto/key_vault.dart';

class GroupKeyStore {
  GroupKeyStore(this._vault);

  final KeyVault _vault;
  final Map<String, FieldCipher> _mem = {};

  String _key(String groupId) => 'gdek_$groupId';
  String _verKey(String groupId) => 'gdek_ver_$groupId';

  /// 写入缓存（建组/加入/取信封后调用）；version=GDEK 版本（V2a 轮换）
  Future<void> put(String groupId, String gdekHex, {int? version}) async {
    await _vault.save(_key(groupId), gdekHex);
    _mem[groupId] = await GroupKeyService.cipherForGdekHex(gdekHex);
    if (version != null) await _vault.save(_verKey(groupId), '$version');
  }

  /// 本地缓存版本（无缓存返回 null）
  Future<int?> versionOf(String groupId) async {
    final v = await _vault.read(_verKey(groupId));
    return v == null ? null : int.tryParse(v);
  }

  /// 取组加密器；未缓存返回 null（调用方决定是否拉信封）
  Future<FieldCipher?> cipherFor(String groupId) async {
    final cached = _mem[groupId];
    if (cached != null) return cached;
    final hex = await _vault.read(_key(groupId));
    if (hex == null || hex.length != kDekBytes * 2) return null;
    final cipher = await GroupKeyService.cipherForGdekHex(hex);
    _mem[groupId] = cipher;
    return cipher;
  }

  /// 是否已缓存
  Future<bool> has(String groupId) async =>
      _mem.containsKey(groupId) || (await _vault.read(_key(groupId))) != null;

  /// GDEK 原始 hex（L1 表名 token 化：组行 token 用 GDEK 派生——与组行
  /// payload 加密同源；未缓存=null=调用方跳过组行映射）
  Future<String?> gdekHexOf(String groupId) async {
    final hex = await _vault.read(_key(groupId));
    if (hex == null || hex.length != kDekBytes * 2) return null;
    return hex;
  }

  /// 清除（退出组/轮换）
  Future<void> remove(String groupId) async {
    _mem.remove(groupId);
    await _vault.delete(_key(groupId));
    await _vault.delete(_verKey(groupId));
  }
}
