/// 事务域·今日视图（新落地页——IA 定稿：今日要务驱动）。
///
/// v11：域内四段 segmented（今日|日程|清单|健忘）——三源合流组织成型。
library;

import 'package:flutter/material.dart';

import 'proto_data.dart';
import 'proto_misc.dart' show ProtoSegmented;
import 'proto_theme.dart';
class ProtoTodayPage extends StatefulWidget {
  const ProtoTodayPage({super.key});
  @override
  State<ProtoTodayPage> createState() => _ProtoTodayPageState();
}

class _ProtoTodayPageState extends State<ProtoTodayPage> {
  int _seg = 0;

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ProtoSegmented(
          index: _seg,
          onChanged: (i) => setState(() => _seg = i),
          labels: const ['今日', '📅 日程', '📋 清单', '💤 健忘'],
        ),
      ),
      Expanded(child: _seg == 0 ? _today() : _sourceList()),
    ]);
  }

  Widget _today() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 120),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 6),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('今天', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: 3),
            Text('10月8日 周三 · 4 件要务 · 2 件待跟进',
                style: const TextStyle(
                    fontSize: 14, color: ProtoTokens.onSurfaceVariant)),
          ]),
        ),
        // v13：速记入口统一为右下 FAB（新增一律右下——原顶部速记条删除）
        const SizedBox(height: 10),
        // 要务列表（日程+清单+健忘 合流）
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: ProtoTokens.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(children: [
              for (final t in todos)
                ListTile(
                  onTap: () {},
                  leading: Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                        color: t.urgent
                            ? ProtoTokens.coralContainer
                            : ProtoTokens.surfaceContainerLow,
                        shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(t.emoji, style: const TextStyle(fontSize: 21)),
                  ),
                  title: Text(t.title, style: const TextStyle(fontSize: 16)),
                  subtitle: Text(t.sub, style: const TextStyle(fontSize: 13.5)),
                  trailing: _tag(t.tag),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        // 各域摘要卡（轻量，一眼全貌）
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(children: [
            for (final (emoji, main, sub) in domainDigests)
              Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(
                  color: ProtoTokens.secondaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(children: [
                  Text(emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 14),
                  Text(main,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: ProtoTokens.onSecondaryContainer)),
                  const Spacer(),
                  Text(sub,
                      style: TextStyle(
                          fontSize: 12.5,
                          color: ProtoTokens.onSecondaryContainer
                              .withValues(alpha: .75))),
                ]),
              ),
          ]),
        ),
      ],
    );
  }

  /// 三源列表（日程/清单/健忘——同构行式，source 徽章区分）
  Widget _sourceList() {
    final src = ['日程', '清单', '健忘'][_seg - 1];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: ProtoTokens.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(children: [
            for (final t in todos.where((e) => e.tag == src))
              ListTile(
                onTap: () {},
                leading: Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                      color: t.urgent
                          ? ProtoTokens.coralContainer
                          : ProtoTokens.surfaceContainerLow,
                      shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(t.emoji, style: const TextStyle(fontSize: 21)),
                ),
                title: Text(t.title, style: const TextStyle(fontSize: 16)),
                subtitle: Text(t.sub, style: const TextStyle(fontSize: 13.5)),
                trailing: t.urgent
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: ProtoTokens.coralContainer,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text('待跟进',
                            style: TextStyle(
                                fontSize: 11.5,
                                color: ProtoTokens.onTertiaryContainer)),
                      )
                    : _tag(t.tag),
              ),
          ]),
        ),
      ],
    );
  }

  static Widget _tag(String s) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: ProtoTokens.surfaceContainerLow,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(s,
            style: const TextStyle(
                fontSize: 11.5, color: ProtoTokens.onSurfaceVariant)),
      );
}
