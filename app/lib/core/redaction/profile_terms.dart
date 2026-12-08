/// 隐私档案词条（审查 CR-B8-014：AI 出网与脱敏 L2 共用单点）。
///
/// records 路由 `privacy_profile`（E2EE 随行同步；字段：name/phone/address/
/// account/extra）。摊平为精确匹配词条——姓名/电话变体/住址/账号/敏感词。
library;

import '../../data/app_db.dart';

const kPrivacyProfileTable = 'privacy_profile';

/// 档案词条摊平（姓名/电话变体/住址/账号/其他敏感词 → 精确匹配层输入）
List<String> privacyProfileTermsOf(Map<String, dynamic> j) {
  final terms = <String>[];
  void add(String? v) {
    final s = (v ?? '').trim();
    if (s.isNotEmpty) terms.add(s);
  }

  add(j['name'] as String?);
  final phone = (j['phone'] as String?)?.trim() ?? '';
  if (phone.isNotEmpty) {
    terms.add(phone);
    final bare = phone.startsWith('+86')
        ? phone.substring(3)
        : phone.startsWith('86') && phone.length == 13
            ? phone.substring(2)
            : phone;
    final digits = bare.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 11) {
      terms
        ..add(digits)
        ..add('+86$digits')
        ..add('${digits.substring(0, 3)}-${digits.substring(3, 7)}-${digits.substring(7)}')
        ..add('${digits.substring(0, 3)} ${digits.substring(3, 7)} ${digits.substring(7)}');
    }
  }
  add(j['address'] as String?);
  add(j['account'] as String?);
  for (final w in ((j['extra'] as String?) ?? '').split(RegExp(r'[,，;；\s]+'))) {
    add(w);
  }
  return terms.toSet().toList();
}

/// 读取本机全部档案词条（空/损坏=空列表）。
Future<List<String>> loadPrivacyProfileTerms(AppDb db) async {
  final rows = [
    for (final j in await db.rs.scan(kPrivacyProfileTable))
      if (j['deleted'] != true) j,
  ];
  return [for (final j in rows) ...privacyProfileTermsOf(j)];
}
