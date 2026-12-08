/// 应急包文案出口（审查 CR-B6-007）：领取材料模板与保存错误码 → l10n。
/// service 层保持零 UI 依赖；本出口供 UI/测试共用。
library;

import '../../core/errors.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import 'kit_service.dart';

/// 领取材料文本（文本复制/转发正文；QR 内容仍走 [KitClaimMaterial.claimUrlWithCode]）。
/// 领取人视角只有链接+领取码——槽位/包 ID 是主人侧概念，不进材料。
String kitMaterialText(AppLocalizations l10n, KitClaimMaterial m) =>
    l10n.kitMaterialBody(m.claimUrl, m.claimCode);

/// 保存/重装失败文案：静态校验错误码走统一 l10n 出口；
/// 动态异常（含底层详情）按原文兜底。
String kitSaveErrorText(AppLocalizations l10n, KitSaveResult r) =>
    r.errorCode != null
        ? errorMessageOf(l10n, AppException(r.errorCode!, params: r.errorParams))
        : (r.error ?? '');
