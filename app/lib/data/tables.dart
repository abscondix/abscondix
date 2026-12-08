import 'package:drift/drift.dart';

/// 加密行存（H2 at-rest，schema v9）：业务域行统一单表，白名单明文列 +
/// payload 列。payload 与同步 v4 契约**同一密文形态**
/// ——push/pull 零二次加解密（AC⑥）；未启用 E2EE 时 payload 为明文 JSON
/// （边界不变），密钥事件后由 ensureAtRestEncrypted 全量转密文 + VACUUM。
@DataClassName('RecordRow')
@TableIndex(name: 'idx_records_sync', columns: {#table, #updatedAt})
@TableIndex(name: 'idx_records_group', columns: {#groupId})
class Records extends Table {
  /// 业务域路由名：books/categories/transactions/items/item_events/item_categories/accounts
  TextColumn get table => text()();
  TextColumn get uuid => text()();
  TextColumn get ownerId => text().withDefault(const Constant('me'))();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();

  /// 整行序列化：密文 envelope {v,alg,iv,ct}（DEK 可用）或明文 JSON（未启用 E2EE）
  TextColumn get payload => text()();

  /// 家庭共享组归属（2026-09-14 批4）：NULL=私有行；非空=组共享行（值=组 ID）。
  /// 本地 at-rest 仍用个人 DEK；共享行在**同步 wire**上用 GDEK 转封（push/pull 时）。
  TextColumn get groupId => text().nullable()();

  @override
  Set<Column> get primaryKey => {table, uuid};
}

/// 本地键值表（schema v2 新增）：同步配置与状态（服务器地址/token/同步点/上次结果）。
/// 非 业务数据，不参与同步，无同步四件套。
@DataClassName('MetaEntry')
class MetaEntries extends Table {
  TextColumn get key => text()();
  TextColumn get value => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

/// 数据出口审计日志（P2.5 S1.2 受控出口抽象）：一切"数据离开本地库"的行为留痕。
/// 本地存档、可查看、可清除——**不参与同步**（审计是端侧问责记录，非业务数据），
/// 清除=物理删除。未来新增出口实现同一 outlet 接口，同样写此表。
@DataClassName('ExportLogEntry')
class ExportLogs extends Table {
  TextColumn get uuid => text()();
  /// 出口标识：'file_export'（本地导出）；未来出口类型预留
  TextColumn get outletId => text()();
  /// 导出域集合，逗号分隔：'ledger,items,accounts'
  TextColumn get domains => text()();
  /// 范围（UTC ISO8601；null=不限）
  TextColumn get rangeFrom => text().nullable()();
  TextColumn get rangeTo => text().nullable()();
  /// 'json' | 'csv'（P4 预留脱敏档位 'l1'|'l2'|'l3'）
  TextColumn get format => text()();
  /// 导出行数（按域求和）
  IntColumn get itemCount => integer().withDefault(const Constant(0))();
  /// 去向：'browser_download' / 'file:&lt;文件名&gt;' / P4 'model:&lt;provider&gt;'
  TextColumn get destination => text()();
  /// 变换参数与结果说明（JSON 字符串，P4 脱敏档位/模型响应摘要等）
  TextColumn get detail => text().nullable()();
  TextColumn get createdAt => text()();

  @override
  Set<Column> get primaryKey => {uuid};
}

/// 冲突快照（Q1 质量债，schema v11，2026-10-02 设计拍板）：同步 LWW 覆盖
/// 发生前，败者（本地旧行）的完整留档。**仅本机不同步**——现行值全端
/// 一致性不受影响（快照不被任何业务逻辑读取）、规避复活闪烁（10-01 回填
/// 复活事故同模式）、避开元冲突递归。30 天自动清理；找回=以快照内容 +
/// 新 updated_at 作为正常新写回参与 LWW（非强制覆盖胜者）。
@DataClassName('ConflictSnapshotRow')
@TableIndex(name: 'idx_conflict_captured', columns: {#capturedAt})
@TableIndex(name: 'idx_conflict_row', columns: {#table, #uuid})
class ConflictSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()(); // 同一行多次冲突=多条快照

  /// 业务域路由名（同 records.table：books/transactions/items/...）
  TextColumn get table => text()();

  /// 败者行业务 uuid
  TextColumn get uuid => text()();

  /// 败者（本地旧行）的 updated_at——找回前的时间线索
  TextColumn get loserUpdatedAt => text()();

  /// 胜者（远端行）的 updated_at——展示用指纹
  TextColumn get winnerUpdatedAt => text()();

  /// 快照生成时刻（UTC ISO；30 天清理的依据列）
  TextColumn get capturedAt => text()();

  /// 旧行完整字段（找回写回用；密文态原样=at-rest 链不变）
  TextColumn get createdAt => text()();
  TextColumn get ownerId => text()();
  BoolColumn get deleted => boolean()();
  TextColumn get groupId => text().nullable()();
  TextColumn get payload => text()();

  /// 展示名（快照时刻解密一次缓存；DEK 不可用/无名字段时为 null → UI 兜底）
  TextColumn get displayName => text().nullable()();
}

/// 冲突快照豁免表注册（Q1 决策③）。'forget_notes'（N1 健忘事务，v13）已
/// 注册为**防御位**：该域实际走独立物理表（不入 records 路由），此处登记
/// 保证「若未来误经 records 路由写入该表名，LWW 覆盖仍不生成冲突快照」
/// （到期即焚的完整语义）。表级注册而非行级列：豁免是类型属性不是行数据。
/// final（非 const）：测试可临时注入表名验证豁免路径，运行时语义等同。
final kNoSnapshotTables = <String>{'forget_notes'};

/// 健忘事务（v1.3 N1，schema v13，2026-10-05 定稿：仅本机/仪表盘速记卡/
/// 文字+可选金额方向/默认 7 天）：速记域——到期物理删，不留任何痕迹。
///
/// **刻意不入 records 单表化路由**：同步/云备份/文件导出/应急包只认
/// records 路由名，独立物理表=结构性隔离（上云通道物理不可达，零过滤
/// 维护——比「在同步/备份处加排除过滤」强的保证）；静止保护由全库
/// at-rest 加密（sqlite3mc）覆盖，无需字段级 E2EE。
///
/// 软删四件套（deleted 列）不适用：无同步传播诉求，删除即物理删。
/// AGENTS 会计准则的「历史流水不可无痕篡改」约束**记账域**；本域的产品
/// 语义即「即焚不留痕」（明示豁免，见 src/oss/docs/spec-forget-notes.md）。
@DataClassName('ForgetNoteRow')
class ForgetNotes extends Table {
  TextColumn get uuid => text()();

  /// 一句话内容（必填；长度上限见 config kForgetContentMaxChars）
  TextColumn get content => text()();

  /// 可选金额（分；null=纯速记无金额）
  IntColumn get amount => integer().nullable()();

  /// 方向：'none'（无）| 'out'（借出）| 'in'（借入）
  TextColumn get direction => text().withDefault(const Constant('none'))();

  /// 到期焚毁时刻（UTC ISO8601，toUtcIso 同源生成——字典序=时间序）
  TextColumn get expiresAt => text()();
  TextColumn get createdAt => text()();
  TextColumn get updatedAt => text()();

  @override
  Set<Column> get primaryKey => {uuid};
}
