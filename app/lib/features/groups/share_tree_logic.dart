/// 共享范围树·统一状态评估器（2026-10-01 真机验收批根治件 B）。
///
/// 三个表面缺陷同根（树的勾选态是「本级 scope 字面量」而非「有效状态」）：
/// - **#5 域级已共享、子行显示未勾**：行勾选态应为有效态
///   （行 stamp ∨ 行级 scope ∨ 祖先 scope 覆盖）。
/// - **#6 容器/域无「全选 vs 部分勾选」区分**：三态值
///   true=全选（本级 scope 或祖先覆盖）/ null=部分后代有效 / false=无。
/// - **#7 已共享节点沉底**：同层排序=有效共享在前、组内保持默认序
///   （稳定排序）；顶层五域固定顺序不参与。
///
/// 统一交互规则（防语义漏洞）：**祖先 scope 覆盖中的节点勾选框禁用**——
/// 行级/容器级「取消」无法越过域级（put 钩子会按上级 scope 重新入组），
/// 要缩小范围须先取消上级。视角口径与既有实现一致：组主=全部 scope 参与
/// 判定；成员=仅自己的 scope 参与继承与勾选态（他人 scope 走「已由组主
/// 共享」徽章展示，不走勾选态——2026-09-26 三犯治本口径不变）。
library;

import '../../data/share_scope.dart';
import '../../data/row_store.dart' show RowStore;

class ShareTreeLogic {
  ShareTreeLogic({
    required this.scopes,
    required this.isOwner,
    this.myUid,
  });

  final List<ShareScopeEntry> scopes;
  final bool isOwner;
  final String? myUid;

  /// 视角内可参与的 scope（组主=全部；成员=自己的）
  bool _viewAccepts(ShareScopeEntry s) => isOwner || s.ownTo(myUid);

  /// 本级 scope 是否存在（视角内）
  bool hasScope(String domain, String level,
      {String? table, String? ref, required String group}) {
    return scopes.any((s) =>
        s.domain == domain &&
        s.level == level &&
        s.group == group &&
        (table == null || s.table == table) &&
        (ref == null || s.ref == ref) &&
        _viewAccepts(s));
  }

  /// 任意人（含成员）在本节点创建的 scope——他人覆盖判定（徽章）用；
  /// 与 share_tree 旧 `_othersCovered` 口径一致。
  bool othersCovered(String domain, String level,
      {String? table, String? ref, required String group}) {
    if (isOwner) return false;
    return scopes.any((s) =>
        s.domain == domain &&
        s.level == level &&
        s.group == group &&
        (table == null || s.table == table) &&
        (ref == null || s.ref == ref) &&
        !s.ownTo(myUid));
  }

  bool domainScope(String domain, String group) =>
      hasScope(domain, kScopeLevelDomain, group: group);

  bool containerScope(String domain, String? table, String? ref, String group) =>
      hasScope(domain, kScopeLevelContainer,
          table: table, ref: ref, group: group);

  /// 祖先（域级或指定容器）是否覆盖——行/容器禁用判定用。
  /// [containerTable]/[containerRef]：行所属容器（ledger=账本；items=分类
  /// 子树根——调用侧给「该行展示所在容器」即可；health=表；平表域传 null）。
  bool ancestorCovered(String domain, String group,
      {String? containerTable, String? containerRef}) {
    if (domainScope(domain, group)) return true;
    if (containerTable == null && containerRef == null) return false;
    return containerScope(domain, containerTable, containerRef, group);
  }

  /// 行是否**有效共享**（#5 核心）：
  /// 行 stamp（group_id CSV 含本组）∨ 行级 scope（任意创建者——显式行级
  /// 决定即事实）∨ 祖先 scope 覆盖（视角内）。
  bool rowEffective({
    required String domain,
    required String table,
    required String rowUuid,
    String? stampCsv,
    required String group,
    required bool ancestorCovered,
  }) {
    if (RowStore.splitGroups(stampCsv).contains(group)) return true;
    if (scopes.any((s) =>
        s.domain == domain &&
        s.level == kScopeLevelRow &&
        s.table == table &&
        s.ref == rowUuid &&
        s.group == group)) {
      return true;
    }
    return ancestorCovered;
  }

  /// 容器/域节点的 Checkbox 三态值（#6 核心）
  /// true=全选（本级 scope 或祖先覆盖）｜null=部分后代有效｜false=无
  bool? nodeCheckValue({
    required bool scopeExists,
    required bool ancestorCovered,
    required bool anyDescendantEffective,
  }) {
    if (scopeExists || ancestorCovered) return true;
    return anyDescendantEffective ? null : false;
  }

  /// #7 排序：有效共享在前、组内保持传入默认序（稳定——Dart List.sort
  /// 不稳定，此实现带原序 tiebreak）。顶层五域固定顺序不参与（调用侧不排）。
  static List<T> sharedFirst<T>(
      List<T> items, bool Function(T) sharedEffective) {
    final indexed = [
      for (var i = 0; i < items.length; i++) (items[i], i)
    ];
    indexed.sort((a, b) {
      final sa = sharedEffective(a.$1) ? 0 : 1;
      final sb = sharedEffective(b.$1) ? 0 : 1;
      if (sa != sb) return sa - sb;
      return a.$2.compareTo(b.$2);
    });
    return [for (final e in indexed) e.$1];
  }
}

/// 分类（物品/记账通用）祖先链构造器（M1-2 去重：share_tree 两处 16 行
/// `chainOf` 缓存链合一）。返回 `chainOf(cat)`：cat 自身+全部祖先 uuid 集合；
/// 防环（seen 集）与缓存；null/未知 → 空集。
Set<String> Function(String?) buildCategoryChain(
    List<Map<String, Object?>> cats) {
  final rawById = {for (final c in cats) c['uuid'] as String: c};
  final cache = <String, Set<String>>{};
  return (String? cat) {
    if (cat == null) return const {};
    final hit = cache[cat];
    if (hit != null) return hit;
    final out = <String>{};
    String? cur = cat;
    while (cur != null && cur.isNotEmpty && !out.contains(cur)) {
      out.add(cur);
      final c = rawById[cur];
      if (c == null) break;
      cur = c['parent_uuid'] as String?;
    }
    return cache[cat] = out;
  };
}
