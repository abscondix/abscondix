import 'dart:async';

/// 进程内异步串行锁（单 isolate 应用足够）：把「读-改-写」型异步操作串成
/// 队列、消除交错窗口（审查 CR-B1-006 组墓碑队列实锚）。
///
/// 语义：`run` 按调用顺序 FIFO 执行；前一任务异常不阻塞后续（尾部照常放行，
/// 异常由各自 Future 抛出）。**不重入**：同一实例上嵌套调用会死锁——仅用于
/// 互不嵌套的临界区。
class AsyncLock {
  Future<void> _tail = Future<void>.value();

  Future<T> run<T>(Future<T> Function() action) {
    final completer = Completer<void>();
    final prev = _tail;
    _tail = completer.future;
    final result = prev.then((_) => action());
    return result.whenComplete(completer.complete);
  }
}
