// ============================================================================
// 06_async / future_error.dart
// 主题：异步异常处理、`Future.timeout` 超时控制与指数退避重试
// ============================================================================
//
// 【1. 知识点说明】
// 异步代码中的异常不会像同步代码那样沿当前调用栈向上冒泡，而是被封装在 `Future` 的错误状态中。
// 只有当你通过 `await`（配合 `try/on/catch`）或 `.catchError()` 消费该 `Future` 时，异常才会被正确捕获。
// 此外，网络与外部服务调用必须具备**超时保护（`Future.timeout`）**与**有界重试机制**，
// 避免单次挂起导致整个业务流程无限等待。
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java                                   │ Dart                                 │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ `future.get(3, TimeUnit.SECONDS)`      │ `await future.timeout(Duration(...))`│
// │ `CompletableFuture.orTimeout(...)`     │ `future.timeout(dur, onTimeout: ...)`│
// │ `try { future.get(); } catch (...)`    │ `try { await future; } on T catch(e)`│
// │ Resilience4j Retry / 手写循环重试       │ `async/await` + `for` 循环极简重试    │
// └────────────────────────────────────────┴──────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) `try { await task(); } on TimeoutException catch (e) { ... }`：
//    在 `async` 函数中，只要对 `Future` 使用了 `await`，就可以像同步代码一样精准使用 `on Type catch (e, st)`。
// 2) `future.timeout(duration, onTimeout: () => fallback)`：
//    - 不传 `onTimeout`：超时时抛出 `TimeoutException`；
//    - 传入 `onTimeout`：超时时返回降级值，不抛异常。
//    注意：`timeout` 只是让等待者提前放弃并得到超时结果，**不会强行取消底层已经发出的请求**（类似 Java `orTimeout`）。
// 3) 有界重试模式：
//    结合 `for` 循环、`try/on` 和 `Future.delayed`，十几行就能写出清晰的无阻塞重试工具。

import 'dart:async';

class _TransientNetworkException implements Exception {
  const _TransientNetworkException(this.attempt, this.detail);
  final int attempt;
  final String detail;

  @override
  String toString() => '_TransientNetworkException(第 $attempt 次：$detail)';
}

/// 模拟慢接口（耗时 55ms）
Future<String> _slowRemoteCall() async {
  await Future<void>.delayed(const Duration(milliseconds: 55));
  return '远端响应成功';
}

/// 通用异步重试高阶函数（仅对可重试异常生效，采用线性/退避延迟）
Future<T> _retryAsync<T>({
  required int maxAttempts,
  required Duration baseDelay,
  required Future<T> Function(int attempt) action,
}) async {
  for (int attempt = 1; attempt <= maxAttempts; attempt++) {
    try {
      return await action(attempt);
    } on _TransientNetworkException catch (e) {
      print('   [Retry] $e');
      if (attempt == maxAttempts) {
        rethrow; // 达到最大重试次数，原样向上抛出最后一次异常
      }
      await Future<void>.delayed(baseDelay * attempt);
    }
  }
  throw StateError('不可达分支');
}

/// 【4. 完整运行示例】
Future<void> runFutureErrorDemo() async {
  print('=== 06_async / future_error.dart ===\n');

  // 1. Future.timeout 抛出 TimeoutException 并用 try/on 捕获
  print('1. Future.timeout 超时异常捕获：');
  try {
    final String data = await _slowRemoteCall().timeout(
      const Duration(milliseconds: 20),
    );
    print('   收到数据：$data');
  } on TimeoutException catch (e) {
    print('   触发超时保护：$e');
  }

  // 2. Future.timeout 使用 onTimeout 返回降级默认值
  print('\n2. Future.timeout 使用 onTimeout 降级：');
  final String cached = await _slowRemoteCall().timeout(
    const Duration(milliseconds: 20),
    onTimeout: () => '本地缓存兜底数据',
  );
  print('   最终结果：$cached');

  // 3. 异步异常重试（前 2 次失败，第 3 次成功）
  print('\n3. 异步重试机制（最多 3 次）：');
  final String response = await _retryAsync<String>(
    maxAttempts: 3,
    baseDelay: const Duration(milliseconds: 10),
    action: (int attempt) async {
      await Future<void>.delayed(const Duration(milliseconds: 10));
      if (attempt < 3) {
        throw _TransientNetworkException(attempt, '网关 503 抖动');
      }
      return '第 $attempt 次请求成功：订单已创建';
    },
  );
  print('   重试结果：$response');
}

Future<void> main() async => await runFutureErrorDemo();

// 【5. 容易犯错的地方】
// 1) 在 `try` 块中返回 `Future` 却忘记写 `await`：
//    ```dart
//    Future<String> bad() async {
//      try {
//        return fetchUser(); // 错！没有 await，异常不会进 catch，而是直接逃出函数！
//      } catch (e) { return 'fallback'; }
//    }
//    ```
//    必须写 `return await fetchUser();` 才能让 `try/catch` 生效！
// 2) 在微任务延迟之后才给已出错的 `Future` 挂 `.catchError()`：
//    如果一个 `Future` 已经以错误完成，而在同一轮事件循环内没有注册错误监听器，
//    Dart 会立刻将其视为“未捕获异步异常（Unhandled Exception）”并中断程序。
// 3) 误以为 `Future.timeout` 会取消网络请求或停止后台计时器：
//    真正取消 HTTP 请求需要配合客户端的 `CancelToken`（如 Dio 的 `CancelToken`）。
//
// 【6. 动手练习（不含答案）】
// 1) 构造一个 `try { return failingFuture(); } catch (e) { ... }` 的反面例子，
//    观察为何异常逃逸，再改为 `return await failingFuture();` 验证捕获成功。
// 2) 为 `_retryAsync` 增加一个 `bool Function(Object error) retryIf` 参数，
//    实现：仅对 `TimeoutException` 和网络异常重试，对 `FormatException`（400 参数错误）立刻失败不重试。
// 3) 编写一个函数同时对接口施加 30ms 超时与最多 2 次重试，验证第 1 次超时、第 2 次在 15ms 内成功返回。
//
// 【7. Flutter 应用场景】
// - **弱网环境体验优化**：首页配置拉取加上 `.timeout(const Duration(seconds: 3), onTimeout: () => defaultConfig)`，
//   确保弱网下不白屏，立刻用本地默认配置渲染。
// - **Token 过期自动刷新重试**：在网络拦截器中捕获 401 异常 -> `await refreshToken()` -> 自动重放原请求。
