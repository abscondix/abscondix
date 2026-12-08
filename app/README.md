# Abscondix App

Abscondix 的 Flutter 客户端（Android / iOS / Web 同一代码库）。**离线优先**：一切读写走
本地 SQLite（drift），同步是独立层，断网时功能完整；启用 E2EE 后同步与云备份全程密文。

产品简介与仓库说明见 [README](../README.md)。

## 开发环境

- Flutter 3.47+（stable）
- Web 为开发期主调试目标；Android / iOS 同库构建

```bash
flutter pub get
flutter gen-l10n                                           # 文案生成（改 lib/l10n/*.arb 后必跑）
dart run build_runner build --delete-conflicting-outputs  # drift 代码生成（改 lib/data/ 表后必跑）
flutter run -d chrome                                      # Web 主调试路径
flutter test
```

> `*.g.dart` / `*.g.sqlite` 为生成物，不入库、勿手改；新环境必先跑上面的代码生成。

## 测试

```bash
flutter test                            # 全量
flutter test test/<name>_test.dart      # 单文件
```

关键不变量（迁移数据不丢、E2EE 加解密、隐私红线）都有对应测试；改数据层请对照
`test/migration_test.dart` 的迁移测试约定。

## 目录速览

| 路径 | 内容 |
|---|---|
| `lib/core/` | 跨域基础件：加密、时间、配置、照片选取、导出、通知等 |
| `lib/data/` | 本地库：drift 表 / DAO / 行存 / 同步 DAO / 迁移链 |
| `lib/features/` | 功能域：账本、物品、健康、日程、保险库、家庭共享、应急包… |
| `lib/l10n/` | 文案资源（`.arb`）+ gen-l10n 产物 |
| `test/` | 测试（迁移、加密、同步、红线架构测试与 UI 回归） |

## 许可

AGPL-3.0，见 [LICENSE](../LICENSE)。
