// ============================================================================
// 06_async / future_wait.dart
// 主题：并发聚合：`Future.wait`（含 `eagerError`）、`Future.any` 与 Record `.wait`
// ============================================================================
//
// 【1. 知识点说明】
// 当业务需要同时发起多个互不依赖的异步任务（例如首页同时拉取 Banner、用户信息、推荐列表）时，
// 应该并发聚合而不是串行等待。Dart 提供三大核心并发聚合手段：
//   1) `Future.wait<T>(Iterable<Future<T>>)`：等待所有同类型 Future 完成，返回按**入参顺序**排列的 `List<T>`；
//   2) `(futureA, futureB).wait`（Dart 3.0+ Record 扩展）：等待多个**不同类型**的 Future 完成，
//      直接返回强类型元组 `(A, B)`，零强制类型转换！
//   3) `Future.any<T>(Iterable<Future<T>>)`：竞速模式，返回**最先完成**的那个结果（类似多节点容灾竞速）。
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java `CompletableFuture`               │ Dart `Future`                        │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ `CompletableFuture.allOf(f1, f2)`      │ `Future.wait<T>([f1, f2])`           │
// │ （返回 `Void`，需再逐个 `.join()` 取值）│ 直接返回 `List<T>`，或 `(f1, f2).wait`│
// │ `CompletableFuture.anyOf(f1, f2)`      │ `Future.any<T>([f1, f2])`            │
// │ （返回 `Object`，需强转）               │ 直接返回强类型 `T`                    │
// └────────────────────────────────────────┴──────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) `Future.wait(futures, eagerError: false)`（默认）：
//    即使某个 Future 提前报错，也会等**所有 Future 都结束**后才抛出第一个异常。
// 2) `Future.wait(futures, eagerError: true)`：
//    只要有任意一个 Future 报错，**立刻**向外抛出异常，不等待其他慢任务（快速失败 Fail-Fast）；
//    同时可配合 `cleanUp: (T successValue) { ... }` 清理已成功任务占用的资源。
// 3) Dart 3.0+ 异构聚合 `(f1, f2, f3).wait`：
//    支持最多 9 个不同类型 Future 并发等待，若其中存在失败，会抛出 `ParallelWaitError` 聚合所有成功值与异常。

Future<String> _fetchFromNode(
  String nodeName,
  int delayMs, {
  bool fail = false,
}) async {
  await Future<void>.delayed(Duration(milliseconds: delayMs));
  if (fail) {
    throw StateError('节点 $nodeName 异常');
  }
  return '$nodeName 数据（耗时 ${delayMs}ms）';
}

Future<int> _fetchUnreadCount() async {
  await Future<void>.delayed(const Duration(milliseconds: 25));
  return 7;
}

/// 【4. 完整运行示例】
Future<void> runFutureWaitDemo() async {
  print('=== 06_async / future_wait.dart ===\n');

  // 1. Future.wait：并发拉取同构任务，结果严格保持入参顺序（与完成先后无关）
  final Stopwatch sw = Stopwatch()..start();
  final List<String> allResults = await Future.wait<String>(<Future<String>>[
    _fetchFromNode('Node-A', 35),
    _fetchFromNode('Node-B', 15),
    _fetchFromNode('Node-C', 25),
  ]);
  sw.stop();
  print('1. Future.wait 并发结果（按入参顺序，总耗时约 ${sw.elapsedMilliseconds}ms）：');
  for (final String r in allResults) {
    print('   - $r');
  }

  // 2. Dart 3.0+ Record `.wait`：并发聚合不同返回类型的 Future（强类型零强转）
  final (String profile, int unreadCount) = await (
    _fetchFromNode('Profile-API', 20),
    _fetchUnreadCount(),
  ).wait;
  print('\n2. Record .wait 异构并发聚合：profile=$profile, unreadCount=$unreadCount');

  // 3. Future.wait 的 eagerError: true（快速失败）
  print('\n3. Future.wait(eagerError: true) 快速失败演示：');
  final Stopwatch failSw = Stopwatch()..start();
  try {
    await Future.wait<String>(<Future<String>>[
      _fetchFromNode('Fast-Fail', 10, fail: true),
      _fetchFromNode('Slow-OK', 50),
    ], eagerError: true);
  } on StateError catch (e) {
    failSw.stop();
    print('   快速捕获异常：$e（耗时仅 ${failSw.elapsedMilliseconds}ms，未等待 50ms 慢任务）');
  }

  // 4. Future.any：多节点竞速（谁先完成用谁）
  print('\n4. Future.any 竞速模式：');
  final String winner = await Future.any<String>(<Future<String>>[
    _fetchFromNode('CDN-华北', 45),
    _fetchFromNode('CDN-华东', 15),
    _fetchFromNode('CDN-华南', 30),
  ]);
  print('   最快响应节点：$winner');
}

Future<void> main() async => await runFutureWaitDemo();

// 【5. 容易犯错的地方】
// 1) 误以为 `Future.wait` 的结果顺序等于完成先后顺序：
//    结果列表的索引始终与你传入 `futures` 列表的索引一一对应，即使第 2 个任务先完成，它依然在 `result[1]`。
// 2) 在 `Future.wait` 中传入多个可能失败的 Future 却忘记处理部分失败场景：
//    如果希望“某个接口失败不影响其他接口展示”，应先给每个子任务挂 `.catchError(...)` 转为降级值，
//    或使用 Dart 3 的 `(f1, f2).wait` 捕获 `ParallelWaitError` 读取已成功的部分结果。
// 3) 误以为 `Future.any` 只要有一个成功就会忽略更早抛出的异常：
//    `Future.any` 返回的是“**最先完成**”的 Future（无论是成功还是失败）！
//    如果最快的那个先抛错了，`Future.any` 会直接以该异常结束！
//
// 【6. 动手练习（不含答案）】
// 1) 使用 Dart 3 的 `(f1, f2, f3).wait` 并发拉取 `String` 用户名、`int` 积分、`List<String>` 权限列表，
//    并用解构赋值一次性接收 3 个不同类型的值。
// 2) 对比 `eagerError: false` 与 `eagerError: true` 在 `[10ms 失败, 50ms 成功]` 两个任务下的总耗时差异。
// 3) 实现一个“忽略单点失败、只取最先成功结果”的容灾函数（提示：当所有节点都失败时才抛异常）。
//
// 【7. Flutter 应用场景】
// - **App 启动初始化**：在 `main()` 或 Splash 页用 `Future.wait` 并行初始化本地存储（SharedPreferences）、
//   数据库、远程配置与用户信息，显著缩短冷启动白屏时间。
// - **复杂详情页首屏加载**：使用 `(api.getDetail(id), api.getComments(id), api.getRelated(id)).wait`
//   一次并发请求组装整页状态模型。
