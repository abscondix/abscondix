/// 业务数据加载（2026-09-03 负责人参数化要求：业务种子/词表等数据与代码分离）。
///
/// 数据文件：`assets/config/*.json`（随应用分发）。
/// 修改数据文件**不需要改代码/编译**——仅资源重打包（flutter build web 拷贝资源，
/// 不触发 Dart 编译/analyze/测试），部署即生效。
/// 测试环境：rootBundle 在纯 test() 中不可用，各消费方提供数据注入参数（见
/// LocationDict/seedIfEmpty 的 catalog 参数），测试传内存构造的数据。
library;

/// 资产路径前缀（assets/config/）
/// 注：原 `loadBusinessJson` 单点加载函数零调用已删除（审查 CR-D1-016 守卫
/// 增强后抓出）——各消费方按需 `rootBundle.loadString` + 自身缓存策略。
const kBusinessDataDir = 'assets/config';

/// 位置词典种子文件（zh/en 两套房间与收纳）
const kLocationSeedsAsset = 'location_seeds.json';

/// 账本/分类树种子文件（默认账本 + 两级分类 + 物品分类，zh/en 双名同 uuid）
const kSeedCatalogAsset = 'seed_catalog.json';
