/// KDF 参数区间校验（恶意信封/传输包 DoS 防护——审查 CR-A1a-004/A1b-002）。
///
/// 信封解包与传输包解包共用本函数；越界返回 false，由各层按其异常语义
/// fail-closed（不回退、不进入 Argon2 派生、不分配内存）。
library;

import '../config.dart';

bool kdfBoundsOk(int m, int t, int p) =>
    m >= kKdfMemoryMinKiB &&
    m <= kKdfMemoryMaxKiB &&
    t >= 1 &&
    t <= kKdfItersMax &&
    p >= 1 &&
    p <= kKdfParMax;
