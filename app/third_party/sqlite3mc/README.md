# sqlite3mc 预编译二进制（vendored）

本目录为 [SQLite3MultipleCiphers](https://github.com/utelle/SQLite3MultipleCiphers)
的官方预编译产物（vendor 入仓，免构建期网络依赖）。

- **许可**：MIT（SQLite3MultipleCiphers 补丁层）；SQLite 基体为公有领域。
  随包分发时保留本说明即满足 MIT 要求（无其他义务）。
- **来源**：sqlite3.dart 官方 release 预编译件（`ops/vendor_sqlite3mc.py`
  下载并校验哈希后入仓——哈希表见该脚本，升级同路）。
- **平台**：android(arm/arm64/x64/ia32)、ios(arm64)、ios_sim(arm64/x64)、
  macos(arm64/x64)。
