/// 速记弹窗（2026-10-25 资料域批A1；批A3 加可选标题——备忘录惯例：
/// 标题可空，空=默认标题取正文首行截断（见 NoteEntry.displayTitle））。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ui.dart' show PromptField, showPromptForm;
import '../../data/note_dao.dart' show NoteEntry;
import '../../l10n/app_localizations.dart';
import '../ledger/providers.dart' show dbProvider;

/// 新增/编辑速记。entry 传=编辑态（预填）；空内容=静默取消。
Future<void> showNoteFormDialog(BuildContext context, WidgetRef ref,
    {NoteEntry? entry}) async {
  final l10n = AppLocalizations.of(context)!;
  final result = await showPromptForm(
    context,
    title: l10n.noteTitle,
    fields: [
      PromptField(l10n.noteFieldTitle, initial: entry?.title ?? ''),
      PromptField(l10n.noteFieldContent,
          initial: entry?.text ?? '', multiline: true, autofocus: entry == null),
    ],
    okLabel: l10n.confirm,
  );
  if (result is! List<String> || result.length < 2) return;
  final text = result[1].trim();
  if (text.isEmpty) return; // 正文必填（标题可选）
  final db = ref.read(dbProvider);
  if (entry == null) {
    await db.noteDao.insert(text: text, title: result[0]);
  } else {
    await db.noteDao.updateText(entry.uuid, text: text, title: result[0]);
  }
}
