/// 速记页（2026-10-25 批A3：速记独立格——从资料聚合页拆出，FAB 直派
/// 新增；列表=RecordCard 行（标题粗体+正文/日期副文），点击编辑）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config.dart';
import '../../../core/ui.dart' show EmptyState, RecordCard;
import '../../../l10n/app_localizations.dart';
import '../../../data/note_dao.dart' show NoteEntry;
import '../items/pages/data_page.dart' show notesProvider;
import '../vault/vault_box.dart' show inVaultProvider;
import 'note_form.dart' show showNoteFormDialog;

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final notes = ref.watch(notesProvider).valueOrNull;
    // 批B：在箱条目隐藏（挪入保险箱）
    final inVault =
        ref.watch(inVaultProvider).valueOrNull ?? const <(String, String)>{};
    final visible = [
      for (final n in notes ?? const <NoteEntry>[])
        if (!inVault.contains(('notes', n.uuid))) n,
    ];

    if (notes == null) {
      return const Center(child: CircularProgressIndicator(strokeWidth: 2));
    }
    if (visible.isEmpty) {
      return EmptyState(
          icon: Icons.sticky_note_2_outlined, message: l10n.noteEmpty);
    }
    return ListView.builder(
      padding: EdgeInsets.only(bottom: listBottomPadding()),
      itemCount: visible.length,
      itemBuilder: (_, i) {
        final n = visible[i];
        return Padding(
          padding: EdgeInsets.symmetric(
              horizontal: sectionPadding(), vertical: tightGap() / 2),
          child: RecordCard(
            child: ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: Text(n.displayTitle,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                  '${n.text.trim().split('\n').first} · ${n.createdAt.substring(0, 10)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              onTap: () => showNoteFormDialog(context, ref, entry: n),
            ),
          ),
        );
      },
    );
  }
}
