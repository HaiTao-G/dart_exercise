// ============================================================================
// 06_async / async_await.dart
// 主题：`async` / `await` 非阻塞挂起机制 vs Java 阻塞 I/O 与线程切换
// ============================================================================
//
// 【1. 知识点说明】
// `async` 与 `await` 是 Dart 为 `Future` 提供的语法级非阻塞协程挂起机制：
//   - 给函数标记 `async` 后，函数返回值必然被包装为 `Future<T>`；
//   - 执行到 `await someFuture` 时，当前函数会**保存局部变量与执行点并立刻挂起（Suspend）**，
//     将 CPU 控制权交还给当前 Isolate 的 Event Loop，让其他事件/动画继续流畅运行；
//   - 当 `someFuture` 完成时，Event Loop 自动唤醒并从挂起点继续向下执行。
// 全程在**同一个单线程**上完成，零线程阻塞、零上下文切换开销！
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java                                   │ Dart                                 │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ 传统同步阻塞 I/O（`future.get()`）      │ 阻塞整个 OS 线程，高并发需大线程池    │
// │ `CompletableFuture.thenCompose` 回调链  │ `async` / `await` 像同步代码一样线性写│
// │ Java 21 Virtual Threads（虚拟线程）     │ 最接近 Dart `async/await` 的非阻塞体验│
// │ 需考虑线程切换后的可见性与锁            │ 同 Isolate 单线程恢复，天然无并发竞争 │
// └────────────────────────────────────────┴──────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) 串行等待（存在数据依赖）：
//    先 `await fetchToken()`，拿到 `token` 再 `await fetchProfile(token)`。
// 2) 避免“假并发 / 无谓串行”：
//    如果 `taskA()` 和 `taskB()` 互相独立，不要写成：
//    `final a = await taskA(); final b = await taskB();`（总耗时 = A + B），
//    而应先同时触发，再等待（详见 `future_wait.dart`）：
//    `final fA = taskA(); final fB = taskB(); final a = await fA; final b = await fB;`（总耗时 ≈ max(A, B)）。
// 3) `async` 函数的同步前置段：
//    从函数入口到**第一个 `await` 之前**的代码，都是**同步立即执行**的！

/// 模拟异步获取登录令牌（25ms）
Future<String> _fetchAuthToken(String username) async {
  await Future<void>.delayed(const Duration(milliseconds: 25));
  return 'jwt_token_for_$username';
}

/// 模拟携带令牌异步拉取用户资料（25ms）
Future<Map<String, Object?>> _fetchUserProfile(String token) async {
  await Future<void>.delayed(const Duration(milliseconds: 25));
  return <String, Object?>{
    'tokenPreview': token.substring(0, 12),
    'nickname': 'SeniorJavaDev',
    'level': 9,
  };
}

/// 模拟独立异步任务，用于演示挂起期间主线程并未阻塞
Future<void> _runBackgroundTicker(List<String> log) async {
  for (int i = 1; i <= 2; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 15));
    log.add('[Ticker] 第 $i 次心跳（说明主线程在 await 期间保持响应）');
  }
}

/// 【4. 完整运行示例】
Future<void> runAsyncAwaitDemo() async {
  print('=== 06_async / async_await.dart ===\n');

  final List<String> timeline = <String>[];
  final Stopwatch sw = Stopwatch()..start();

  // 启动一个并行的轻量心跳，验证 await 挂起时单线程 Event Loop 仍在自由响应其他任务
  final Future<void> tickerFuture = _runBackgroundTicker(timeline);

  // 1. 有依赖关系的串行 async/await 编排（代码像同步一样直观）
  timeline.add('[Main] 开始请求 Token');
  final String token = await _fetchAuthToken('alice');
  timeline.add('[Main] 拿到 Token=$token，继续拉取 Profile');

  final Map<String, Object?> profile = await _fetchUserProfile(token);
  timeline.add('[Main] 拿到 Profile=$profile');

  await tickerFuture;
  sw.stop();

  print('1. 交错执行时间线（证明 await 是非阻塞挂起而非线程阻塞）：');
  for (final String entry in timeline) {
    print('   $entry');
  }
  print('   总耗时：${sw.elapsedMilliseconds}ms\n');

  // 2. 对比“无谓串行” vs “同时发起再 await”
  final Stopwatch serialSw = Stopwatch()..start();
  await Future<void>.delayed(const Duration(milliseconds: 25));
  await Future<void>.delayed(const Duration(milliseconds: 25));
  serialSw.stop();

  final Stopwatch concurrentSw = Stopwatch()..start();
  final Future<void> f1 = Future<void>.delayed(
    const Duration(milliseconds: 25),
  );
  final Future<void> f2 = Future<void>.delayed(
    const Duration(milliseconds: 25),
  );
  await f1;
  await f2;
  concurrentSw.stop();

  print('2. 性能对比（两个独立 25ms 任务）：');
  print('   - 依次 await（串行）：约 ${serialSw.elapsedMilliseconds}ms');
  print('   - 先触发再 await（并发）：约 ${concurrentSw.elapsedMilliseconds}ms');
}

Future<void> main() async => await runAsyncAwaitDemo();

// 【5. 容易犯错的地方】
// 1) 在 `List.forEach` 回调里写 `async/await`：
//    `items.forEach((item) async { await save(item); });` **不会等待任何异步操作完成**！
//    因为 `forEach` 根本不接收返回的 `Future`。必须改用 `for (final item in items) { await save(item); }`
//    或 `await Future.wait(items.map(save))`。
// 2) 把无依赖的多个接口写成一连串 `await`，白白拉长页面首屏加载时间。
// 3) 给根本不含 `await` 且只做同步计算的函数滥加 `async`，增加不必要的 `Future` 包装开销。
//
// 【6. 动手练习（不含答案）】
// 1) 编写 3 个模拟异步函数：`fetchUserId()`（20ms）、`fetchOrders(int userId)`（30ms）、
//    `fetchCoupons(int userId)`（30ms）。用 `async/await` 实现：先获取 `userId`，
//    再**并发**拉取订单与优惠券，并打印总耗时（应接近 50ms 而非 80ms）。
// 2) 亲自验证 `List.forEach` 中写 `async` 导致的“提前结束”陷阱，并用标准 `for-in` 修复它。
// 3) 编写一个 `async` 函数，在第一个 `await` 之前和之后各打印一条日志，
//    验证第一个 `await` 之前的代码会在调用该函数时立刻同步执行。
//
// 【7. Flutter 应用场景】
// - 表单提交按钮 `onPressed: () async { ... }`：先禁用按钮 -> `await api.submit()` -> 根据结果跳转页面。
// - **重要陷阱（BuildContext 跨异步间隙）**：在 Flutter `State` 中，`await` 挂起期间用户可能已经关闭了当前页面！
//   因此在 `await` 之后使用 `context`（如 `Navigator.of(context)` 或 `ScaffoldMessenger`）前，
//   必须检查 `if (!mounted) return;`（或 `if (!context.mounted) return;`）。
