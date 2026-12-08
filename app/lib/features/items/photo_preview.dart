/// 照片预览弹层（M2 UI 公共件）：大图缩放 + 可选「转文字」+ 取消 + 删除
/// （内置二次确认）——health 检查照片区与物品照片区同款弹层合一。
/// 删除成功后由 [onDelete] 负责列表状态刷新，弹层自行关闭。
library;

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/config.dart';
import '../../core/theme.dart';
import '../../core/ui.dart' show confirmDangerous;
import '../../l10n/app_localizations.dart';

Future<void> showPhotoPreviewDialog(
  BuildContext context, {
  required Uint8List bytes,
  required String? note,
  required Future<void> Function() onDelete,

  /// 非空显示「转文字」按钮：busy 只包 [recognize]（识别）；返回非空文本时
  /// 调 [onOcrText]（确认层）。busy 先复位再弹确认——否则 spinner 动画
  /// 让 pumpAndSettle 永不收敛（ocr_widget_test 实锚）。
  Future<String?> Function()? recognize,
  Future<void> Function(String text)? onOcrText,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final tokens = context.tokens;
  var ocrBusy = false; // 跨 StatefulBuilder 重建存续
  await showDialog<void>(
    context: context,
    builder: (dctx) => AlertDialog(
      title: Text(note == null || note.isEmpty ? l10n.photoPreviewTitle : note),
      content: InteractiveViewer(
        maxScale: photoMaxScale(),
        child: Image.memory(bytes, gaplessPlayback: true),
      ),
      actions: [
        if (recognize != null)
          StatefulBuilder(builder: (bctx, setBusy) {
            return TextButton(
              onPressed: ocrBusy
                  ? null
                  : () async {
                      setBusy(() => ocrBusy = true);
                      final text = await recognize();
                      if (bctx.mounted) setBusy(() => ocrBusy = false);
                      if (text == null) return; // 已轻提示
                      await onOcrText?.call(text);
                    },
              child: ocrBusy
                  ? SizedBox(
                      width: progressSize(),
                      height: progressSize(),
                      child: const CircularProgressIndicator(strokeWidth: 2))
                  : Text(l10n.ocrTurnToText),
            );
          }),
        TextButton(onPressed: () => Navigator.pop(dctx), child: Text(l10n.cancel)),
        FilledButton(
          style:
              FilledButton.styleFrom(backgroundColor: tokens.dangerBright),
          onPressed: () async {
            // 防手滑确认（2026-08-31 负责人要求，与删除物品同级防护）
            final ok = await confirmDangerous(dctx,
                title: l10n.photoDeleteTitle,
                message: l10n.photoDeleteConfirm,
                confirmLabel: l10n.photoDelete,
                confirmColor: tokens.dangerBright);
            if (!ok) return;
            await onDelete();
            if (dctx.mounted) Navigator.pop(dctx);
          },
          child: Text(l10n.photoDelete),
        ),
      ],
    ),
  );
}
