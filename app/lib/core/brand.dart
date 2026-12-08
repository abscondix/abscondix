/// 品牌形态单点（2026-11-05 P1 批；规则=`docs/brand/brand.md` §一·五）。
///
/// 三层形态：
/// - [BrandUse.display]：首字母大写 Abscondix——英文环境可见名称
///   （中文环境桌面名/l10n 用「妥匣」——arb/strings 资源单管，不经本函数）
/// - [BrandUse.identifier]：全小写——技术标识符（通道名/文件名/URL/storage key）
/// - [BrandUse.wordmark]：全大写——文档标题/宣传语态（代码内一般不用）
///
/// 规则不合意时**只改本文件**；品牌值字面量单源=[_kBrand]（与 repo 根
/// `brand.json` 同步，rebrand 全树替换自动覆盖本文件）。
///
/// 红线：密钥派生域前缀（`abscondix.*.v1`）与备份魔数**不取自本函数**——
/// 它们是永不漂移的兼容性常量，与品牌展示解耦（brand.md §四）。
library;

/// 用途参数——调用处告知取形目的，函数按规则返回形态。
enum BrandUse {
  /// 用户可见名称（桌面名/标题/通知文案/句中提及）
  display,

  /// 技术标识符（平台通道名/文件名/URL/storage key）
  identifier,

  /// 文档标题/宣传 wordmark——仅文档场景
  wordmark,
}

const String _kBrand = 'abscondix';

/// 取品牌名当前形态。例：`brandName(BrandUse.display)` → `Abscondix`。
String brandName(BrandUse use) {
  switch (use) {
    case BrandUse.display:
      return _kBrand[0].toUpperCase() + _kBrand.substring(1);
    case BrandUse.identifier:
      return _kBrand;
    case BrandUse.wordmark:
      return _kBrand.toUpperCase();
  }
}
