import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prefs_dao.dart';
import '../ledger/providers.dart' show daoProvider;
import '../settings/layout_prefs.dart' show prefsDaoProvider, prefsChangesProvider;
import 'subscription_engine.dart';

/// 忽略列表存 user_prefs（可同步——一端忽略他端一致）
const kPrefSubDismissed = 'sub_dismissed';

final subDismissedProvider = FutureProvider<Set<String>>((ref) async {
  ref.watch(prefsChangesProvider);
  final raw = await ref.watch(prefsDaoProvider).get(kPrefSubDismissed);
  if (raw == null || raw.trim().isEmpty) return const {};
  try {
    return (jsonDecode(raw) as List).whereType<String>().toSet();
  } catch (_) {
    return const {};
  }
});

/// 订阅候选（全部账本流水 → 引擎识别 → 剔除已忽略）
final subscriptionsProvider = StreamProvider<List<SubscriptionCandidate>>((ref) {
  final dismissed = ref.watch(subDismissedProvider).valueOrNull ?? const {};
  return ref
      .watch(daoProvider)
      .watchTransactions()
      .map((txns) => detectSubscriptions(txns, dismissed: dismissed));
});

Future<void> dismissSubscription(PrefsDao prefs, Set<String> current, String key) async {
  await prefs.set(kPrefSubDismissed, jsonEncode({...current, key}.toList()));
}
