/// 组墓碑队列共享串行锁（审查 CR-B1-006）：
/// 写侧 `GroupSharingService._appendTombstones` 与读侧
/// `E2eeService._flushGroupTombstones` 共用同一把锁——否则 flush 推送期间
/// 用户取消共享 append 的新墓碑会被「推送成功即清空整队列」吞掉，
/// 家庭成员永收不到该行取消墓碑（旧数据残留可见）。
library;

import '../../core/async_lock.dart';

/// 组墓碑 meta 队列（kMetaGroupTombstones）读写共用锁。
final groupTombstoneLock = AsyncLock();
