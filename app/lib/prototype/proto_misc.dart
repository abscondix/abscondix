/// 占位域页：物品（含保险库一级 segmented 演示）/ 健康。
///
/// segmented 为自绘件（v4：TabBar 默认 hover=矩形高亮，尖锐刺眼被否——
/// 全库形状语言=圆形/圆角，hover 也必须圆角）。
library;

import 'package:flutter/material.dart';

import '../core/segmented.dart' show DtSegmented;
import 'proto_theme.dart';

/// 沙盒薄壳：core 统一件别名（律 10——原型吃 core，不再留副本）
typedef ProtoSegmented = DtSegmented;

class ProtoItemsPage extends StatefulWidget {
  const ProtoItemsPage({super.key});
  @override
  State<ProtoItemsPage> createState() => _ProtoItemsPageState();
}

class _ProtoItemsPageState extends State<ProtoItemsPage> {
  int _seg = 0;
  int _cat = 0;
  static const _cats = ['全部', '衣物', '数码', '家具', '厨房', '其他'];

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      // 物品 | 保险库 一级 segmented（IA 定稿：保险库不再藏二级）
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ProtoSegmented(
          index: _seg,
          onChanged: (i) => setState(() => _seg = i),
          labels: const ['📦 物品 128', '🔐 保险库 12'],
        ),
      ),
      Expanded(
        child: _seg == 0 ? _itemsList() : _vaultList(),
      ),
    ]);
  }

  Widget _itemsList() {
    return CustomScrollView(slivers: [
      // 分类 chips
      SliverToBoxAdapter(
        child: SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            children: [
              for (final (i, c) in _cats.indexed)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(c,
                        style: TextStyle(
                            fontSize: 13,
                            color: _cat == i
                                ? ProtoTokens.onTertiary
                                : ProtoTokens.onSurfaceVariant,
                            fontWeight: _cat == i ? FontWeight.w600 : FontWeight.w400)),
                    selected: _cat == i,
                    onSelected: (_) => setState(() => _cat = i),
                  ),
                ),
            ],
          ),
        ),
      ),
      // 物品卡列表（照片块/名称/分类位置/保修徽章）
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        sliver: SliverList.builder(
          itemCount: _demoItems.length,
          itemBuilder: (_, i) {
            final it = _demoItems[i];
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: ProtoTokens.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListTile(
                onTap: () {},
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                leading: Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: ProtoTokens.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Text(it.emoji, style: const TextStyle(fontSize: 26)),
                ),
                title: Text(it.name,
                    style: const TextStyle(fontSize: 15.5)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Text('${it.cat} · ${it.loc}',
                      style: const TextStyle(fontSize: 13)),
                ),
                trailing: it.warranty != null
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: ProtoTokens.tertiaryContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('保修 ${it.warranty}',
                            style: const TextStyle(
                                fontSize: 11.5,
                                color: ProtoTokens.onTertiaryContainer)),
                      )
                    : Text(it.value,
                        style: const TextStyle(
                            fontSize: 13,
                            color: ProtoTokens.onSurfaceVariant)),
              ),
            );
          },
        ),
      ),
    ]);
  }

  Widget _vaultList() => ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: ProtoTokens.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              const Text('🔐', style: TextStyle(fontSize: 22)),
              const SizedBox(width: 12),
              const Expanded(
                child: Text('独立锁定 · 30 秒无操作自动上锁',
                    style: TextStyle(
                        fontSize: 13.5,
                        color: ProtoTokens.onSecondaryContainer)),
              ),
              FilledButton.tonal(
                style: FilledButton.styleFrom(
                    backgroundColor: ProtoTokens.primary,
                    foregroundColor: ProtoTokens.onPrimary,
                    minimumSize: const Size(64, 36)),
                onPressed: () {},
                child: const Text('解锁', style: TextStyle(fontSize: 13)),
              ),
            ]),
          ),
          const SizedBox(height: 12),
          const _DomainStub(
              emoji: '🔐', title: '保险库', sub: '证件 · 密码 · 凭据\n（解锁后展示，原型占位）'),
        ],
      );
}

class _DemoItem {
  final String name, cat, loc, emoji, value;
  final String? warranty;
  const _DemoItem(this.name, this.cat, this.loc, this.emoji, this.value,
      [this.warranty]);
}

const _demoItems = [
  _DemoItem('MacBook Pro 14', '数码', '书房 · 桌面', '💻', '¥16,999', '至 2028-03'),
  _DemoItem('羽绒服', '衣物', '卧室衣柜 A2', '🧥', '¥1,299', '至 2027-11'),
  _DemoItem('电饭煲', '厨房', '厨房台面', '🍚', '¥599'),
  _DemoItem('人体工学椅', '家具', '书房', '🪑', '¥2,199', '至 2029-01'),
  _DemoItem('登山包 40L', '其他', '储物间', '🎒', '¥680'),
];

class ProtoHealthPage extends StatefulWidget {
  const ProtoHealthPage({super.key});
  @override
  State<ProtoHealthPage> createState() => _ProtoHealthPageState();
}

class _ProtoHealthPageState extends State<ProtoHealthPage> {
  int _seg = 0;
  static const _segs = ['💊 用药', '📈 指标', '🗂 档案'];

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ProtoSegmented(
          index: _seg,
          onChanged: (i) => setState(() => _seg = i),
          labels: _segs,
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: _seg == 0
              ? _meds()
              : _seg == 1
                  ? _metrics()
                  : _profiles(),
        ),
      ),
    ]);
  }

  // 用药：今日时间线（早中晚）
  List<Widget> _meds() {
    return [
      _remindCard('今晚 21:00 · 降压药 1 片', '已连续 7 天按时服药', ProtoTokens.primary),
      const SizedBox(height: 12),
      _daySection('早上', [
        ('07:30', '降压药', '1 片 · 餐前', true),
        ('08:00', '维生素 D', '1 粒', true),
      ]),
      _daySection('晚上', [
        ('21:00', '降压药', '1 片', false),
      ]),
    ];
  }

  Widget _remindCard(String title, String sub, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: ProtoTokens.secondaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(children: [
        Text('💊', style: const TextStyle(fontSize: 22)),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: ProtoTokens.onSecondaryContainer)),
            const SizedBox(height: 2),
            Text(sub,
                style: TextStyle(
                    fontSize: 12.5,
                    color: ProtoTokens.onSecondaryContainer
                        .withValues(alpha: .75))),
          ]),
        ),
        FilledButton.tonal(
          style: FilledButton.styleFrom(
              backgroundColor: ProtoTokens.primary,
              foregroundColor: ProtoTokens.onPrimary,
              minimumSize: const Size(64, 36)),
          onPressed: () {},
          child: const Text('已服', style: TextStyle(fontSize: 13)),
        ),
      ]),
    );
  }

  Widget _daySection(String head, List<(String, String, String, bool)> rows) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: ProtoTokens.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(head,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: ProtoTokens.onSurfaceVariant)),
            ),
          ),
          for (final (time, name, dose, done) in rows)
            ListTile(
              onTap: () {},
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: done
                      ? ProtoTokens.primaryContainer
                      : ProtoTokens.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                child: Icon(done ? Icons.check : Icons.schedule,
                    size: 22,
                    color: done
                        ? ProtoTokens.primary
                        : ProtoTokens.onSurfaceVariant),
              ),
              title: Text('$time · $name',
                  style: const TextStyle(fontSize: 15.5)),
              subtitle: Text(dose, style: const TextStyle(fontSize: 13)),
              trailing: done
                  ? Text('已服',
                      style: TextStyle(
                          fontSize: 12.5,
                          color: ProtoTokens.primary))
                  : const Text('待服',
                      style: TextStyle(
                          fontSize: 12.5,
                          color: ProtoTokens.onSurfaceVariant)),
            ),
        ]),
      ),
    );
  }

  // 指标：最近值 mini 卡
  List<Widget> _metrics() {
    const metrics = [
      ('血压', '128/82', 'mmHg', '较上周 ↓6', '🩺'),
      ('体重', '72.4', 'kg', '较上周 ↓0.6', '⚖️'),
      ('心率', '68', 'bpm', '正常范围', '❤️'),
      ('睡眠', '7.2', '小时', '昨晚', '😴'),
    ];
    return [
      for (final (name, val, unit, trend, emoji) in metrics)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: ProtoTokens.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(children: [
            Text(emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            Text(name,
                style: const TextStyle(fontSize: 15, color: ProtoTokens.onSurfaceVariant)),
            const Spacer(),
            Text(val,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()])),
            const SizedBox(width: 4),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(unit,
                  style: TextStyle(
                      fontSize: 11,
                      color: ProtoTokens.onSurfaceVariant)),
            ),
            const SizedBox(width: 12),
            Text(trend,
                style: const TextStyle(
                    fontSize: 12, color: ProtoTokens.primary)),
          ]),
        ),
    ];
  }

  // 档案：家人档案
  List<Widget> _profiles() {
    const profiles = [
      ('我', '1990-03 · 血型 A', '👤'),
      ('母亲', '1962-11 · 高血压史', '👩'),
      ('父亲', '1960-07 · 糖尿病史', '👨'),
    ];
    return [
      for (final (name, meta, emoji) in profiles)
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: ProtoTokens.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(20),
          ),
          child: ListTile(
            onTap: () {},
            leading: Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                  color: ProtoTokens.surfaceContainerLow, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            title: Text(name, style: const TextStyle(fontSize: 15.5)),
            subtitle: Text(meta, style: const TextStyle(fontSize: 13)),
            trailing: const Icon(Icons.chevron_right, size: 20),
          ),
        ),
    ];
  }
}

class _DomainStub extends StatelessWidget {
  final String emoji, title, sub;
  const _DomainStub(
      {required this.emoji, required this.title, required this.sub});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(emoji, style: const TextStyle(fontSize: 44)),
        const SizedBox(height: 10),
        Text(title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Text(sub,
            textAlign: TextAlign.center,
            style: const TextStyle(
                fontSize: 13.5,
                height: 1.7,
                color: ProtoTokens.onSurfaceVariant)),
      ]),
    );
  }
}
