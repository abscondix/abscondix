import 'package:drift/drift.dart';
import '../core/errors.dart';

import '../core/config.dart';
import '../core/time.dart';
import '../core/uuid.dart';
import 'app_db.dart';
import 'entities.dart';
import 'row_store.dart';
import 'tables.dart';

part 'account_dao.g.dart';

/// 账户域 DAO（H2 单表化重写：余额推导由 SQL 聚合改为内存重放——业务字段
/// 密文化后 SQL 不可见。方法签名与 v8 一致。
/// 余额不存表——由流水推导（含期初/对账调整流水 adjust_in/out）。
@DriftAccessor(tables: [Records])
class AccountDao extends DatabaseAccessor<AppDb> with _$AccountDaoMixin {
  AccountDao(super.attachedDatabase);

  RowStore get _rs => attachedDatabase.rs;

  /// 期初/调整流水的分类哨兵（不在分类树，UI 不作为分类显示）
  static const kAdjustCategory = '__system__';
  /// 期初余额流水的 note 标记（重设期初时定位旧流水）
  static const kInitialNote = '__initial__';

  static const kinds = {'savings', 'credit', 'virtual', 'counterparty'};
  static const currencies = {'CNY', 'USD', 'EUR', 'GBP', 'JPY', 'HKD'};

  // ---------- CRUD ----------

  Future<String> insertAccount({
    required String name,
    required String kind,
    String currency = 'CNY',
    String? institution,
    int sortOrder = 0,
    int? initialBalanceCents,
    String? bookUuid,
    String status = 'on',
  }) async {
    if (name.trim().isEmpty) throw AppException('acc_name_empty', field: 'name');
    if (!kinds.contains(kind)) throw AppException('acc_kind_unknown', field: 'kind');
    if (!currencies.contains(currency)) {
      throw AppException('acc_currency_unknown', field: 'currency');
    }
    final now = nowUtcIso();
    final uuid = newUuid();
    await _rs.put('accounts', AccountEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          name: name,
          kind: kind,
          currency: currency,
          institution: institution,
          sortOrder: sortOrder,
          status: status,
        ).toWire());
    if (initialBalanceCents != null && initialBalanceCents != 0) {
      await _writeInitial(uuid, initialBalanceCents, bookUuid: bookUuid);
    }
    return uuid;
  }

  /// 部分更新（null=不修改，语义同 ItemDao.updateItem）
  Future<void> updateAccount(String uuid,
      {String? name, String? kind, String? currency, String? institution,
      int? sortOrder, String? status}) async {
    if (name != null && name.trim().isEmpty) throw AppException('acc_name_empty', field: 'name');
    // 审查 CR-A3-012：与 insertAccount 同口径校验币种——非法串会拼进汇率请求路径
    if (currency != null && !currencies.contains(currency)) {
      throw AppException('acc_currency_unknown', field: 'currency');
    }
    final j = await _rs.byUuid('accounts', uuid);
    if (j == null) return;
    await _rs.put('accounts', {
      ...j,
      'name': ?name,
      'kind': ?kind,
      'currency': ?currency,
      'institution': ?institution,
      'sort_order': ?sortOrder,
      'status': ?status,
      'updated_at': nowUtcIso(),
    });
  }

  Future<void> softDeleteAccount(String uuid) =>
      _rs.touchDeleted('accounts', uuid, true, nowUtcIso());

  Stream<List<AccountEntry>> watchAccounts() {
    return _rs.watch('accounts').map((rows) {
      final list = rows.map(AccountEntry.fromWire).toList()
        ..sort((a, b) {
          final c = a.sortOrder.compareTo(b.sortOrder);
          return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
        });
      return list;
    });
  }

  Future<AccountEntry?> accountByUuid(String uuid) async {
    final j = await _rs.byUuid('accounts', uuid);
    return j == null ? null : AccountEntry.fromWire(j);
  }

  /// 账户逐笔流水（待办池 #2b）：该账户相关全部可见流水——自身侧
  /// （account_uuid = 本账户，含收支/期初/调整/转出）+ 转入侧（transfer_to_account_uuid
  /// = 本账户），软删不计，按发生时间新→旧。余额=这些行的和（会计准则）。
  Stream<List<TransactionEntry>> watchAccountTransactions(String accountUuid) {
    return _rs.watch('transactions').map((rows) {
      final list = [
        for (final j in rows)
          if (j['account_uuid'] == accountUuid || j['transfer_to_account_uuid'] == accountUuid)
            TransactionEntry.fromWire(j),
      ]..sort((a, b) {
          final c = b.occurredAt.compareTo(a.occurredAt);
          return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
        });
      return list;
    });
  }

  // ---------- 余额推导（内存重放，语义与 v8 SQL 完全一致） ----------

  static int _selfDelta(TransactionEntry t) => switch (t.kind) {
        'income' || 'adjust_in' => t.amount,
        'expense' || 'adjust_out' || 'transfer_out' => -t.amount,
        _ => 0,
      };

  Future<List<TransactionEntry>> _liveTxns() async {
    final rows = await _rs.scan('transactions');
    return [
      for (final j in rows)
        if (j['deleted'] != true) TransactionEntry.fromWire(j),
    ];
  }

  /// 单行对本账户的余额贡献（M1-3 去重：双侧口径合一）——
  /// 自身流水：income/adjust_in 加、expense/adjust_out/transfer_out 减；
  /// 转入侧：他人转账到本账户的 transfer_to_amount 加；无关=0。
  static int _balanceDeltaFor(TransactionEntry t, String accountUuid) {
    var d = 0;
    if (t.accountUuid == accountUuid) d += _selfDelta(t);
    if (t.transferToAccountUuid == accountUuid) {
      d += t.transferToAmount ?? 0;
    }
    return d;
  }

  /// 全账户余额一次聚合（审查 CR-B8-004）：单次 watch 遍历算全部账户，
  /// 替代逐账户 watchBalance（N 次订阅 + N 次全表遍历）；口径同 watchBalance。
  Stream<Map<String, int>> watchBalances() {
    return _rs.watch('transactions').map((rows) {
      final out = <String, int>{};
      for (final j in rows) {
        final t = TransactionEntry.fromWire(j);
        final a = t.accountUuid;
        if (a != null) out[a] = (out[a] ?? 0) + _selfDelta(t);
        final to = t.transferToAccountUuid;
        if (to != null) out[to] = (out[to] ?? 0) + (t.transferToAmount ?? 0);
      }
      return out;
    });
  }

  /// 账户余额（最小单位整数，正=资产 负=负债），双侧口径；软删不计。
  Stream<int> watchBalance(String accountUuid) {
    return _rs.watch('transactions').map((rows) {
      var balance = 0;
      for (final j in rows) {
        balance += _balanceDeltaFor(TransactionEntry.fromWire(j), accountUuid);
      }
      return balance;
    });
  }

  // ---------- 期初 / 余额调整（会计追加语义） ----------

  /// 余额调整到目标值：计算 目标-当前 的差值，差值≠0 时追加一笔 adjust 流水
  /// （正=adjust_in 增额，负=adjust_out 减额），**绝不改写既有流水**；
  /// 返回实际调整的差值（0=无变化未记）。
  /// [bookUuid]：流水账本归属——**传入优先，缺省回落默认账本**（拍板
  /// 2026-10-05：与导入/手工记账同口径「当前选中账本优先」，调用方传
  /// currentBookProvider；DAO 层不感知 UI 状态）。
  Future<int> adjustBalanceTo(String accountUuid, int targetCents,
      {String? bookUuid}) async {
    final account = await accountByUuid(accountUuid);
    if (account == null || account.deleted) {
      throw AppException('acc_not_found', field: 'accountUuid');
    }
    final current = await watchBalance(accountUuid).first;
    final delta = targetCents - current;
    if (delta == 0) return 0;
    final now = nowUtcIso();
    final bk = bookUuid ?? await _defaultBookUuidForAdjust();
    await _rs.put('transactions', TransactionEntry(
          uuid: newUuid(),
          createdAt: now,
          updatedAt: now,
          bookUuid: bk,
          categoryUuid: kAdjustCategory,
          kind: delta > 0 ? 'adjust_in' : 'adjust_out',
          amount: delta.abs(),
          currency: account.currency,
          accountUuid: accountUuid,
          occurredAt: now,
        ).toWire());
    return delta;
  }

  Future<void> _writeInitial(String accountUuid, int cents,
      {String? at, String? bookUuid}) async {
    final now = at ?? nowUtcIso();
    final bk = bookUuid ?? await _defaultBookUuidForAdjust();
    final currency = await _currencyOf(accountUuid);
    await _rs.put('transactions', TransactionEntry(
          uuid: newUuid(),
          createdAt: now,
          updatedAt: now,
          bookUuid: bk,
          categoryUuid: kAdjustCategory,
          kind: cents > 0 ? 'adjust_in' : 'adjust_out',
          amount: cents.abs(),
          currency: currency,
          note: kInitialNote,
          accountUuid: accountUuid,
          occurredAt: now,
        ).toWire());
  }

  // 期初流水的账本挂最早账本（bookUuid NOT NULL；统计排除 adjust，挂哪本不影响）
  /// 默认账本回落（拍板 2026-10-05：转账/期初/调整与导入同口径——调用方
  /// 应传「当前选中账本」，DAO 此为缺省兜底，非固定语义）。
  Future<String> _defaultBookUuidForAdjust() async {
    final book = await attachedDatabase.ledgerDao.defaultBook();
    return book?.uuid ?? 'seed-book-daily-0001';
  }

  Future<String> _currencyOf(String accountUuid) async =>
      (await accountByUuid(accountUuid))?.currency ?? 'CNY';

  /// 时点余额：截至（含）某笔交易发生时刻的账户余额。
  /// 排序键 (occurred_at, created_at, uuid) 与 [watchBalancesAtAll] 完全一致
  /// （审查 CR-A3-011：同刻同 created_at 按 uuid 决胜，两口径不再分歧）；
  /// [uuid] 缺省旧语义=同刻同 created_at 全部计入（保守含本笔）。
  Stream<int> watchBalanceAt(String accountUuid, String occurredAt, String createdAt,
      {String? uuid}) {
    return _rs.watch('transactions').map((rows) {
      var balance = 0;
      for (final j in rows) {
        final t = TransactionEntry.fromWire(j);
        final within = t.occurredAt.compareTo(occurredAt) < 0 ||
            (t.occurredAt == occurredAt &&
                (t.createdAt.compareTo(createdAt) < 0 ||
                    (t.createdAt == createdAt &&
                        (uuid == null || t.uuid.compareTo(uuid) <= 0))));
        if (!within) continue;
        balance += _balanceDeltaFor(t, accountUuid); // M1-3：同一推导件
      }
      return balance;
    });
  }

  /// 批量时点余额（一条内存重放算**全表每行**各自账户侧的"含本笔余额"，
  /// 替代 SQL 窗口函数；语义对齐 watchBalanceAt）。
  /// 键 = (流水 uuid, 账户 uuid)——转账行天然出现两侧（转出侧/转入侧各一条）。
  Stream<Map<({String uuid, String accountUuid}), int>> watchBalancesAtAll() {
    return _rs.watch('transactions').map((rows) {
      final entries = [
        for (final j in rows) TransactionEntry.fromWire(j),
      ]..sort((a, b) {
          final c = a.occurredAt.compareTo(b.occurredAt);
          if (c != 0) return c;
          final d = a.createdAt.compareTo(b.createdAt);
          return d != 0 ? d : a.uuid.compareTo(b.uuid);
        });
      final running = <String, int>{}; // accountUuid -> 累计余额
      final out = <({String uuid, String accountUuid}), int>{};
      for (final t in entries) {
        if (t.accountUuid != null) {
          running[t.accountUuid!] = (running[t.accountUuid] ?? 0) + _selfDelta(t);
          out[(uuid: t.uuid, accountUuid: t.accountUuid!)] = running[t.accountUuid]!;
        }
        if (t.transferToAccountUuid != null) {
          final to = t.transferToAccountUuid!;
          running[to] = (running[to] ?? 0) + (t.transferToAmount ?? 0);
          out[(uuid: t.uuid, accountUuid: to)] = running[to]!;
        }
      }
      return out;
    });
  }

  // ---------- 转账 / 换汇（单条流水） ----------

  /// 账户间转账（同币种）或换汇（跨币种）：**单条流水**（kind=transfer_out，
  /// 转出视角；转入账户/到账金额/汇率快照存同行）。
  /// - 同币种：toAmountCents 可空（=fromAmount），rate=10000
  /// - 跨币种：toAmountCents 可空时按最近同币种对汇率快照推算（无历史则 1:1 兜底）
  /// 收支统计天然排除；明细页默认不显示（UI 过滤）。
  Future<String> transferBetweenAccounts({
    required String fromAccountUuid,
    required String toAccountUuid,
    required int fromAmountCents,
    int? toAmountCents,
    int? rateX10000,
    String? note,
    DateTime? occurredAt,
    String? bookUuid,
  }) async {
    if (fromAccountUuid == toAccountUuid) {
      throw AppException('acc_transfer_same', field: 'toAccountUuid');
    }
    if (fromAmountCents <= 0) {
      throw AppException('acc_amount_positive', field: 'fromAmountCents');
    }
    final from = await accountByUuid(fromAccountUuid);
    final to = await accountByUuid(toAccountUuid);
    if (from == null || from.deleted || to == null || to.deleted) {
      throw AppException('acc_not_found');
    }
    final sameCurrency = from.currency == to.currency;
    final recentRate = sameCurrency ? null : await lastRateFor(from.currency, to.currency);
    final toAmount = toAmountCents ??
        (sameCurrency
            ? fromAmountCents
            : (fromAmountCents * (rateX10000 ?? recentRate ?? fxRateScale())) ~/ fxRateScale());
    if (toAmount <= 0) {
      throw AppException('acc_to_amount_positive', field: 'toAmountCents');
    }
    final rate =
        rateX10000 ?? (sameCurrency ? fxRateScale() : (toAmount * fxRateScale()) ~/ fromAmountCents);

    final now = nowUtcIso();
    final bk = bookUuid ?? await _defaultBookUuidForAdjust();
    final uuid = newUuid();
    await _rs.put('transactions', TransactionEntry(
          uuid: uuid,
          createdAt: now,
          updatedAt: now,
          bookUuid: bk,
          categoryUuid: kAdjustCategory,
          kind: 'transfer_out',
          amount: fromAmountCents,
          currency: from.currency,
          note: note,
          accountUuid: fromAccountUuid,
          transferToAccountUuid: toAccountUuid,
          transferToAmount: toAmount,
          transferRateX10000: rate,
          occurredAt: toUtcIso(occurredAt ?? DateTime.now()),
        ).toWire());
    return uuid;
  }

  /// 折算 CNY 汇率：1 单位 currency = 返回值/10000 CNY。
  /// 双向查：先查 currency→CNY 快照；无则取 CNY→currency 快照反向；
  /// 均无返回 null（展示层按 1:1 标注）。CNY 恒返回 10000。
  Future<int?> rateToCny(String currency) async {
    if (currency == 'CNY') return 10000;
    final direct = await lastRateFor(currency, 'CNY');
    if (direct != null && direct > 0) return direct;
    final reverse = await lastRateFor('CNY', currency);
    if (reverse != null && reverse > 0) {
      return (10000 * 10000) ~/ reverse;
    }
    return null;
  }

  /// 最近一次该币种对的汇率快照（万分精度；无历史返回 null）。
  /// 注意：必须**双向匹配**——转出行币种=from 且转入账户币种=to。
  Future<int?> lastRateFor(String fromCurrency, String toCurrency) async {
    final txns = await _liveTxns();
    final accounts = {
      for (final j in await _rs.scan('accounts')) j['uuid'] as String: j['currency'] as String? ?? 'CNY',
    };
    TransactionEntry? best;
    for (final t in txns) {
      if (t.kind != 'transfer_out' || t.transferRateX10000 == null) continue;
      if (t.currency != fromCurrency) continue;
      final toCur = accounts[t.transferToAccountUuid];
      if (toCur != toCurrency) continue;
      if (best == null ||
          t.occurredAt.compareTo(best.occurredAt) > 0 ||
          (t.occurredAt == best.occurredAt && t.createdAt.compareTo(best.createdAt) > 0)) {
        best = t;
      }
    }
    return best?.transferRateX10000;
  }
}
