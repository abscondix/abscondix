/// 记账域页（方向稿 v3 的忠实 Flutter 版——概览卡/月份 chips/日卡流水/FAB）。
library;

import 'package:flutter/material.dart';

import 'proto_data.dart';
import 'proto_theme.dart';

class ProtoLedgerPage extends StatefulWidget {
  const ProtoLedgerPage({super.key});
  @override
  State<ProtoLedgerPage> createState() => _ProtoLedgerPageState();
}

class _ProtoLedgerPageState extends State<ProtoLedgerPage> {
  int _month = 0;
  static const _months = ['9 月', '8 月', '7 月', '本年'];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
      children: [
        // hero
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('记账', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 3),
            Text('9 月 · 家庭账本 · 3 个账本',
                style: const TextStyle(
                    fontSize: 14, color: ProtoTokens.onSurfaceVariant)),
          ]),
        ),
        const _SummaryCard(),
        // 月份 chips（选中=深珊瑚实底白字）
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Wrap(
            spacing: 8,
            children: [
              for (final (i, m) in _months.indexed)
                ChoiceChip(
                  label: Text(m,
                      style: TextStyle(
                        fontSize: 13,
                        color: _month == i
                            ? ProtoTokens.onTertiary
                            : ProtoTokens.onSurfaceVariant,
                        fontWeight:
                            _month == i ? FontWeight.w600 : FontWeight.w400,
                      )),
                  selected: _month == i,
                  onSelected: (_) => setState(() => _month = i),
                ),
            ],
          ),
        ),
        for (final g in txns) ...[
          const SizedBox(height: 14),
          _DayCard(group: g),
        ],
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: ProtoTokens.secondaryContainer,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(children: [
        _cell('¥12,300', '收入', null),
        _cell('¥3,486', '支出', null),
        _cell('+¥8,814', '结余', ProtoTokens.primary, big: true),
      ]),
    );
  }

  Widget _cell(String num, String lab, Color? color, {bool big = false}) {
    return Expanded(
      child: Column(children: [
        Text(num,
            style: TextStyle(
              fontSize: big ? 23 : 21,
              fontWeight: big ? FontWeight.w600 : FontWeight.w500,
              color: color ?? ProtoTokens.onSecondaryContainer,
              fontFeatures: const [FontFeature.tabularFigures()],
            )),
        const SizedBox(height: 4),
        Text(lab,
            style: TextStyle(
                fontSize: 12,
                color: color ??
                    ProtoTokens.onSecondaryContainer.withValues(alpha: .72))),
      ]),
    );
  }
}

class _DayCard extends StatelessWidget {
  final DayGroup group;
  const _DayCard({required this.group});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.only(top: 8, bottom: 8),
      decoration: BoxDecoration(
        color: ProtoTokens.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 6),
          child: Row(children: [
            Text(group.head,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: ProtoTokens.onSurfaceVariant)),
            const Spacer(),
            Text(group.sum,
                style: TextStyle(
                    fontSize: 13,
                    color: group.sumColor ?? ProtoTokens.onSurfaceVariant)),
          ]),
        ),
        for (final t in group.rows)
          ListTile(
            onTap: () {},
            leading: Container(
              width: 46, height: 46,
              decoration:
                  BoxDecoration(color: t.bg, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text(t.emoji, style: const TextStyle(fontSize: 21)),
            ),
            title: Text(t.title, style: const TextStyle(fontSize: 16)),
            subtitle: Text(t.sub, style: const TextStyle(fontSize: 13.5)),
            trailing: Text(t.amt,
                style: TextStyle(
                    fontSize: 16.5,
                    fontWeight:
                        t.positive ? FontWeight.w600 : FontWeight.w400,
                    color: t.positive
                        ? ProtoTokens.primary
                        : ProtoTokens.onSurface)),
          ),
      ]),
    );
  }
}
