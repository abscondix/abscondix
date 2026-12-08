/// 设置中心（IA 定稿：头像 → 设置中心，六组纯化——管理大杂物间拆解终态）。
library;

import 'package:flutter/material.dart';

import 'proto_prefs.dart';
import 'proto_theme.dart';

class ProtoSettingsPage extends StatelessWidget {
  const ProtoSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProtoTokens.surface,
      appBar: AppBar(
        backgroundColor: ProtoTokens.surface,
        title: const Text('设置'),
        centerTitle: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 40),
        children: [
          _group('账号与数据', [
            ('👤', '账号 · 同步 · 家庭共享', 'me@family · 2 位成员'),
            ('☁️', '云备份', '昨日 03:15 · 端到端加密'),
            ('📤', '导出', ''),
            ('🗑️', '回收站', '3 条待清理'),
          ]),
          _group('应急与安全', [
            ('🛟', '应急包', '已配置 · 2 位联系人'),
            ('🔒', '隐私设置', ''),
            ('🔁', '转移', '数据迁出/迁入'),
          ]),
          _group('订阅', [
            ('⭐', '档位与权益', '免费版'),
          ]),
          _group('外观', [
            ('🎨', '主题', '浅色（暗色模式下轮）'),
            ('🌐', '语言', '跟随系统'),
            ('🧩', '布局偏好', '底部导航'),
          ]),
          _fabPosGroup(context),
          _group('关于', [
            ('❓', '帮助中心', ''),
            ('🛠', '管理台', '管理员'),
            ('ℹ️', '版本', '1.9.52+98 · 原型'),
          ]),
        ],
      ),
    );
  }

  /// 新增按钮位置（v13：默认右下·右利手；可切左下·左利手）
  Widget _fabPosGroup(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: Text('操作习惯',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ProtoTokens.onSurfaceVariant)),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: ProtoTokens.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(children: [
            const Text('👆', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 14),
            const Expanded(
                child: Text('新增按钮位置',
                    style: TextStyle(fontSize: 15))),
            ValueListenableBuilder<bool>(
              valueListenable: protoFabLeft,
              builder: (_, left, _) => SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('右下')),
                  ButtonSegment(value: true, label: Text('左下')),
                ],
                selected: {left},
                onSelectionChanged: (s) => protoFabLeft.value = s.first,
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _group(String title, List<(String, String, String)> rows) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
          child: Text(title,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ProtoTokens.onSurfaceVariant)),
        ),
        Container(
          decoration: BoxDecoration(
            color: ProtoTokens.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                Divider(
                    height: 1,
                    indent: 64,
                    color: ProtoTokens.outlineVariant.withValues(alpha: .4)),
              ListTile(
                onTap: () {},
                leading: Text(rows[i].$1, style: const TextStyle(fontSize: 22)),
                title: Text(rows[i].$2, style: const TextStyle(fontSize: 15)),
                trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                  if (rows[i].$3.isNotEmpty)
                    Text(rows[i].$3,
                        style: TextStyle(
                            fontSize: 12.5,
                            color: ProtoTokens.onSurfaceVariant)),
                  const SizedBox(width: 4),
                  Icon(Icons.chevron_right,
                      size: 20, color: ProtoTokens.onSurfaceVariant),
                ]),
              ),
            ],
          ]),
        ),
      ]),
    );
  }
}
