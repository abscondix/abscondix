/// 单标签锁门面（2026-10-25 Web Locks 批）：Web 多标签并发防护——
/// 同浏览器同域只允许一个标签打开本地库（IndexedDB/OPFS 单库，双标签
/// 并发写=at-rest 密文库竞争损坏风险）。
/// - Web：localStorage 心跳锁（先开优先；bfcache 冻结页心跳陈旧可接管）
///   ——**无旁路**（2026-11-08 负责人定档：多开有库损坏风险，永不提供
///   multi-tab 旁路；e2e 多开用独立 browser context）
/// - 原生：App 单实例恒放行（io 条件导入）
library;

export 'single_tab_guard_stub.dart'
    if (dart.library.js_interop) 'single_tab_guard_web.dart';
