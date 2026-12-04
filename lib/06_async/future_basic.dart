// ============================================================================
// 06_async / future_basic.dart
// 主题：Future 基础、Event Loop 事件队列与 Microtask 微任务队列机制
// ============================================================================
//
// 【1. 知识点说明】
// `Future<T>` 表示一个将在未来某个时刻完成的计算结果（成功返回 `T` 或以异常结束）。
// 理解 Dart 异步最核心的模型是**单线程事件循环（Single-Threaded Event Loop）**，它内部维护两个 FIFO 队列：
//   1) **Microtask Queue（微任务队列，高优先级）**：用于极短的内部异步回调（如 `scheduleMicrotask`、`Future.microtask`、`Future.value` 的回调）。
//   2) **Event Queue（事件队列，普通优先级）**：用于 I/O、Timer、`Future(() => ...)`、`Future.delayed`、UI 手势事件等。
//
// 调度规则（每轮循环严格执行）：
//   同步主栈清空 -> **彻底清空整个 Microtask Queue** -> 从 Event Queue 取出 **1 个**事件执行 -> 再次彻底清空 Microtask Queue -> 如此循环。
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java `CompletableFuture<T>`            │ Dart `Future<T>`                     │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ 默认在 `ForkJoinPool.commonPool` 多线程│ 默认在当前 Isolate 的单线程 Event Loop│
// │ `CompletableFuture.completedFuture(v)` │ `Future<T>.value(v)`                 │
// │ `CompletableFuture.supplyAsync(...)`   │ `Future<T>(() => ...)`（入事件队列） │
// │ `ScheduledExecutorService` 延迟任务    │ `Future<T>.delayed(Duration, ...)`   │
// │ 无内置 Microtask 双队列优先级模型       │ 明确区分 Microtask > Event 两级队列   │
// └────────────────────────────────────────┴──────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) `Future<T>.value(val)`：创建一个已完成结果的 Future，其 `.then()` 回调会被安排在 Microtask 队列执行。
// 2) `Future<T>.microtask(fn)`：将计算本身直接排入高优先级的 Microtask 队列。
// 3) `Future<T>(fn)` / `Future<T>.delayed(duration, fn)`：将计算排入普通 Event 队列（延迟到期后入队）。
// 4) `scheduleMicrotask(fn)`：来自 `dart:async`，直接向微任务队列投递一个无返回值任务。

import 'dart:async';

/// 【4. 完整运行示例】
Future<void> runFutureBasicDemo() async {
  print('=== 06_async / future_basic.dart ===\n');

  final List<String> order = <String>[];
  final Completer<void> allScheduledDone = Completer<void>();

  order.add('1. 同步代码开始');

  // 投递到 Event Queue（即使延迟为 Duration.zero，也属于事件队列）
  final Future<void> eventTask = Future<void>(() {
    order.add('5. Event Queue：Future(() => ...) 执行');
  });

  // 投递到延迟 Event Queue（20ms）
  final Future<void> delayedTask = Future<void>.delayed(
    const Duration(milliseconds: 20),
    () {
      order.add('6. Event Queue：Future.delayed(20ms) 执行');
      allScheduledDone.complete();
    },
  );

  // 投递到 Microtask Queue（高优先级，必定早于所有 Event Queue 任务）
  scheduleMicrotask(() {
    order.add('3. Microtask Queue：scheduleMicrotask 执行');
  });

  final Future<String> microtaskFuture = Future<String>.microtask(() {
    order.add('4. Microtask Queue：Future.microtask 执行');
    return 'microtask-result';
  });

  // 已完成值的 Future（不会阻塞当前同步栈）
  final Future<int> immediateFuture = Future<int>.value(200);

  order.add('2. 同步代码结束（主调用栈清空，开始事件循环调度）');

  // 等待全部任务完成并打印完整调度顺序
  final int statusCode = await immediateFuture;
  final String microResult = await microtaskFuture;
  await eventTask;
  await delayedTask;
  await allScheduledDone.future;

  print('Event Loop 真实执行顺序：');
  for (final String step in order) {
    print('   $step');
  }
  print('\nFuture 返回值验证：statusCode=$statusCode, microResult=$microResult');
}

Future<void> main() async => await runFutureBasicDemo();

// 【5. 容易犯错的地方】
// 1) 在 Microtask 中无限递归投递新的 Microtask：
//    因为 Event Loop 必须**彻底清空 Microtask Queue** 才会去处理 Event Queue，
//    无限微任务会导致 UI 渲染、Timer 和 I/O 事件**彻底饿死（Starvation）**！
// 2) 误以为 `Future.delayed(Duration(milliseconds: 20))` 会精确在第 20ms 执行：
//    它只是在 20ms 后把回调放进 Event Queue 排队，如果主线程正被同步耗时计算阻塞，它会延后执行。
// 3) 忘记对返回 `Future` 的异步函数 `await`（俗称 Fire-and-forget）：
//    不仅会导致时序错乱，还可能引发未捕获异常导致程序崩溃。
//
// 【6. 动手练习（不含答案）】
// 1) 写一段代码同时包含同步 `print`、`Future(() => ...)`、`Future.microtask(() => ...)`
//    和 `Future.value('x').then(...)`，先在脑中预测输出顺序，再运行验证。
// 2) 使用 `Completer<String>` 封装一个基于 `Timer(const Duration(milliseconds: 30), ...)` 的函数，
//    在定时器触发后完成该 `Future<String>` 并返回结果。
// 3) 演示在主线程执行一个耗时 30ms 的同步 `for` 循环，观察它如何推迟一个 `Future.delayed(10ms)` 的真实触发时间。
//
// 【7. Flutter 应用场景】
// - `WidgetsBinding.instance.addPostFrameCallback` 与 `scheduleMicrotask`：
//   在 `initState()` 中无法直接弹窗或读取布局尺寸时，常借微任务或帧后回调推迟到当前构建栈结束后执行。
// - 理解 Event Loop 是排查 Flutter 页面卡顿、理解 `setState()` 为何不会立刻重绘（而是标记脏节点等待下一帧事件）的基石。
