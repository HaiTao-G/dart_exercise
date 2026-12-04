// ============================================================================
// 06_async / stream_basic.dart
// 主题：Stream 基础：单订阅 vs 广播流、`async*`/`yield` 与 `await for`
// ============================================================================
//
// 【1. 知识点说明】
// 如果说 `Future<T>` 是“异步返回**单个**值”，那么 `Stream<T>` 就是“异步返回**一连串**值（异步事件流）”。
// 理解 Dart Stream 的两大核心分类：
//   1) **单订阅流（Single-Subscription Stream，默认）**：
//      - 只能被监听（`listen` / `await for`）**一次**；第二次监听会直接抛出 `StateError: Stream has already been listened to`；
//      - 在有订阅者开始监听之前不会产生事件（懒启动），适合文件读取、HTTP 响应体、一次性异步序列。
//   2) **广播流（Broadcast Stream）**：
//      - 允许多个监听者同时订阅，且允许中途加入或退出；
//      - 属于“热流（Hot Stream）”，新加入的订阅者**不会收到订阅之前已经发出的历史事件**，
//        适合 UI 点击事件、全局事件总线、WebSocket 实时行情推送。
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java                                   │ Dart                                 │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ `java.util.stream.Stream<T>`           │ 同步拉取式集合管道（对应 Dart `Iterable`）│
// │ Project Reactor `Flux<T>` / RxJava     │ Dart `Stream<T>`（异步推送式事件流）  │
// │ `Flux.create` / `Flux.interval`        │ `async*` + `yield` / `Stream.periodic`│
// │ 订阅消费 `flux.subscribe(...)`          │ `await for (final x in stream)` / `.listen`│
// │ Cold Flux vs Hot Flux (`share()`)      │ Single-Subscription vs `asBroadcastStream()`│
// └────────────────────────────────────────┴──────────────────────────────────────┘
// 切记：Java 的 `java.util.stream.Stream` 是**同步的**，对应 Dart 的 `Iterable`；
// Dart 的 `Stream` 真正对应的是 Java 响应式编程中的 `Reactor Flux` / `RxJava Observable`！
//
// 【3. 重点语法讲解】
// 1) 异步生成器（`async*` + `yield` / `yield*`）：
//    - 标记 `async*` 的函数返回 `Stream<T>`；
//    - 每次执行 `yield value;` 就向下游推送一个事件并暂停等待；
//    - `yield* anotherStream;` 用于把另一个子流的所有事件直接转发到当前流。
// 2) 消费流：
//    - `await for (final T item in stream) { ... }`：像同步 `for-in` 一样顺序消费异步事件，直到流关闭；
//    - `stream.listen(onData, onError: ..., onDone: ...)`：回调式监听，适合需要随时取消订阅的场景。

/// 使用 async* + yield 编写异步事件生成器（单订阅流）
Stream<int> _countdownStream(int from) async* {
  for (int i = from; i >= 1; i--) {
    await Future<void>.delayed(const Duration(milliseconds: 15));
    yield i;
  }
}

/// 使用 yield* 拼接两个异步流
Stream<String> _combinedSteps() async* {
  yield '阶段1：准备发射';
  yield* _countdownStream(3).map<String>((int n) => '倒计时：$n');
  yield '阶段2：点火升空！';
}

/// 【4. 完整运行示例】
Future<void> runStreamBasicDemo() async {
  print('=== 06_async / stream_basic.dart ===\n');

  // 1. 使用 await for 消费 async* / yield* 生成的单订阅流
  print('1. 单订阅流 + async* / yield* + await for：');
  await for (final String step in _combinedSteps()) {
    print('   收到事件 -> $step');
  }

  // 2. 验证单订阅流不能被重复监听
  print('\n2. 单订阅流二次监听陷阱验证：');
  final Stream<int> singleStream = Stream<int>.fromIterable(<int>[1, 2]);
  await singleStream.drain<void>(); // 第一次消费完毕
  try {
    await singleStream.first; // 尝试第二次监听
  } on StateError catch (e) {
    print('   二次监听抛出 StateError：$e');
  }

  // 3. 广播流（Broadcast Stream）：支持多个监听者同时接收事件
  print('\n3. 广播流（asBroadcastStream）多订阅者同时监听：');
  final Stream<int> broadcastStream = _countdownStream(3).asBroadcastStream();

  final List<int> listenerAResults = <int>[];
  final List<int> listenerBResults = <int>[];

  final Future<void> doneA = broadcastStream.forEach((int v) {
    listenerAResults.add(v);
  });
  final Future<void> doneB = broadcastStream.forEach((int v) {
    listenerBResults.add(v * 10);
  });

  await Future.wait<void>(<Future<void>>[doneA, doneB]);
  print('   订阅者 A 收到：$listenerAResults');
  print('   订阅者 B 收到：$listenerBResults');
}

Future<void> main() async => await runStreamBasicDemo();

// 【5. 容易犯错的地方】
// 1) 混淆 Dart `Stream` 与 Java `java.util.stream.Stream`：
//    在内存中对一个 `List` 做同步过滤/映射时，用 `list.where(...).map(...)`（`Iterable`）即可，
//    完全不需要转成 `Stream`！只有数据是随时间异步到达的才使用 `Stream`。
// 2) 把单订阅流直接传给 Flutter 的多个 `StreamBuilder`：
//    第二个 `StreamBuilder` 构建时会立刻抛出 `Bad state: Stream has already been listened to`。
//    多处监听同一数据源时必须使用广播流（或 `StreamController.broadcast`）。
// 3) 在无限流（如 `Stream.periodic`）上直接使用 `await for` 且没有 `break` 或 `.take(n)`：
//    会导致当前 `async` 函数永远挂起无法结束。
//
// 【6. 动手练习（不含答案）】
// 1) 编写一个 `Stream<String> mockChatStream()`（使用 `async*`），每隔 20ms 推送一条聊天消息，共 4 条，
//    使用 `await for` 消费并在收到特定关键词时提前 `break`。
// 2) 使用 `Stream.periodic(const Duration(milliseconds: 15), (int count) => count).take(5)`
//    创建一个有限定时流，并计算所有事件的总和（提示：`fold` 或 `reduce`）。
// 3) 使用 `yield*` 编写一个 `Stream<int> flattenStreams(List<Stream<int>> streams)` 函数，
//    按顺序把多个子流合并输出。
//
// 【7. Flutter 应用场景】
// - `StreamBuilder<T>`：直接绑定 `Stream`，每当新数据到达时自动局部刷新 UI（如倒计时、聊天消息列表、实时股价）。
// - **BLoC 状态流**：每个 `Bloc` 本质上就是一个接收 `Event` 并对外暴露 `Stream<State>` 的响应式组件。
// - **系统事件监听**：网络连接状态变化（`connectivity_plus`）、定位更新（`geolocator`）、传感器数据流均以 `Stream` 暴露。
