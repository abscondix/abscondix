/// UI/UX 重构原型入口（Define 阶段沙盒——不动任何现有页面）。
///
/// 运行：cd app && flutter run -d chrome -t lib/prototype/proto_main.dart
/// 画布恒 412 宽居中（390-420dp 基线形态，IA 定稿断点）。
/// 文案暂硬编码中文（设计验证件豁免；定稿迁移正式页面时走 l10n）。
library;

import 'package:flutter/material.dart';

import 'proto_shell.dart';
import 'proto_theme.dart';

void main() {
  runApp(const ProtoApp());
}

class ProtoApp extends StatelessWidget {
  const ProtoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'abscondix · 重构原型',
      debugShowCheckedModeBanner: false,
      theme: ProtoTokens.theme(),
      home: const ProtoShell(),
    );
  }
}
