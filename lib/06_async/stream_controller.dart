// ============================================================================
// 06_async / stream_controller.dart
// 主题：`StreamController`、`StreamSubscription` 生命周期控制与防内存泄漏
// ============================================================================
//
// 【1. 知识点说明】
// `async*` 适合按固定逻辑顺序“生成”流，但实际工程中我们经常需要在**外部任意回调点**
// （如按钮点击、Socket 收到数据包、状态变更）主动向流中推入数据或错误——这就是 `StreamController<T>` 的职责。
// `StreamController<T>` 类似一个双向管道：
//   - 写入端（`sink` / `.add()` / `.addError()`）：供生产者推入数据与错误；
//   - 读取端（`.stream`）：供消费者订阅，永远只对外暴露 `Stream<T>` 而隐藏 `StreamController` 本身！
//   - 订阅句柄（`StreamSubscription<T>`）：由 `.listen()` 返回，支持 `pause()`、`resume()`、`cancel()` 精细控制。
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java / Reactive Streams / RxJava       │ Dart `dart:async`                    │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ `Sinks.Many<T>` / `PublishSubject<T>`  │ `StreamController<T>.broadcast()`    │
// │ `UnicastProcessor<T>`                  │ `StreamController<T>()`（单订阅）     │
// │ `Disposable` / `Subscription.cancel()` │ `StreamSubscription<T>.cancel()`     │
// │ 需手动 `dispose()` 防内存泄漏           │ 务必 `subscription.cancel()` + `controller.close()`│
// └────────────────────────────────────────┴──────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) 封装最佳实践（只暴露 `Stream`）：
//    ```dart
//    final _controller = StreamController<String>.broadcast();
//    Stream<String> get stream => _controller.stream;
//    ```
// 2) `StreamSubscription` 生命周期方法：
//    - `pause()`：暂停接收事件（对于单订阅流，事件会被缓存在内部缓冲区，不会丢失）；
//    - `resume()`：恢复接收，缓冲区积压的事件会立刻按序投递；
//    - `cancel()`：取消订阅并释放监听引用（返回 `Future<void>`）。
// 3) 防内存泄漏铁律：
//    - 所有创建的 `StreamController` 在不再使用时**必须调用 `await controller.close()`**；
//    - 在向 `controller` 推数据前检查 `if (!controller.isClosed)`，避免向已关闭流写入抛出 `StateError`。

import 'dart:async';

/// 封装一个极简事件总线（基于 StreamController.broadcast）
class _EventBus {
  final StreamController<String> _controller =
      StreamController<String>.broadcast();

  Stream<String> get events => _controller.stream;

  void publish(String event) {
    if (!_controller.isClosed) {
      _controller.add(event);
    }
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

/// 【4. 完整运行示例】
Future<void> runStreamControllerDemo() async {
  print('=== 06_async / stream_controller.dart ===\n');

  // 1. 单订阅 StreamController + StreamSubscription 的 pause / resume / cancel
  print('1. 单订阅 StreamController 与 pause/resume 控制：');
  final StreamController<int> controller = StreamController<int>();
  final Completer<void> done = Completer<void>();

  final StreamSubscription<int> subscription = controller.stream.listen(
    (int data) {
      print('   [Subscriber] 收到数据：$data');
    },
    onError: (Object error) {
      print('   [Subscriber] 捕获流内错误：$error');
    },
    onDone: () {
      print('   [Subscriber] 流已关闭（onDone 触发）');
      if (!done.isCompleted) done.complete();
    },
  );

  controller.add(1);
  await Future<void>.delayed(const Duration(milliseconds: 10));

  // 暂停订阅：期间推入的 2、3 会被单订阅流自动缓存，不会丢失
  print('   -> 暂停订阅（pause）');
  subscription.pause();
  controller.add(2);
  controller.add(3);
  controller.addError(const FormatException('模拟流内格式错误'));
  await Future<void>.delayed(const Duration(milliseconds: 15));

  // 恢复订阅：积压的 2、3 与错误会按原顺序依次投递
  print('   -> 恢复订阅（resume）');
  subscription.resume();
  await Future<void>.delayed(const Duration(milliseconds: 15));

  // 关闭控制器释放资源
  await controller.close();
  await done.future;
  await subscription.cancel();

  // 2. 广播 StreamController（多订阅者事件总线 + 主动 cancel）
  print('\n2. StreamController.broadcast 事件总线演示：');
  final _EventBus bus = _EventBus();
  final List<String> logA = <String>[];
  final List<String> logB = <String>[];

  final StreamSubscription<String> subA = bus.events.listen(logA.add);
  final StreamSubscription<String> subB = bus.events.listen(logB.add);

  bus.publish('USER_LOGIN');
  await Future<void>.delayed(const Duration(milliseconds: 10));

  // subB 提前取消订阅，不再接收后续事件
  await subB.cancel();
  bus.publish('CART_UPDATED');
  await Future<void>.delayed(const Duration(milliseconds: 10));

  print('   订阅者 A 收到：$logA');
  print('   订阅者 B 收到（提前 cancel）：$logB');

  await subA.cancel();
  await bus.dispose();
  print('   所有 StreamSubscription 与 StreamController 已安全关闭。');
}

Future<void> main() async => await runStreamControllerDemo();

// 【5. 容易犯错的地方】
// 1) 忘记调用 `controller.close()` 或 `subscription.cancel()`：
//    在 Flutter 页面销毁后，如果订阅未取消，回调闭包会继续持有 `State` 引用，
//    造成**严重的内存泄漏**甚至触发 `setState() called after dispose()` 崩溃！
// 2) 对广播流（Broadcast Stream）期望 `pause()` 会缓存消息：
//    广播流在暂停期间或无订阅者时推送的事件会被**直接丢弃**（不会缓存），
//    只有单订阅流才会在暂停时缓冲事件。
// 3) 直接把 `StreamController` 作为 public 字段暴露给外部：
//    任何调用方都能随意调用 `.add()` 或 `.close()`，破坏封装；始终只暴露 `Stream<T> get stream`。
// 4) 在 `controller.close()` 之后继续调用 `controller.add()`：
//    会抛出 `StateError: Cannot add event after closing`，写入前应检查 `!controller.isClosed`。
//
// 【6. 动手练习（不含答案）】
// 1) 实现一个 `CounterStore` 类，内部持有 `StreamController<int>.broadcast()` 和当前计数值，
//    提供 `void increment()`、`void decrement()`、`Stream<int> get stream` 和 `Future<void> dispose()`。
// 2) 使用 `StreamController(onListen: ..., onPause: ..., onResume: ..., onCancel: ...)` 的生命周期钩子，
//    实现一个“只有当有订阅者时才启动 `Timer.periodic`，无订阅者时自动停表”的节能计时器流。
// 3) 验证向已关闭的 `StreamController` 调用 `.add()` 会抛出什么异常，并用 `isClosed` 防护。
//
// 【7. Flutter 应用场景】
// - **State.dispose() 标准清理模板**：
//   ```dart
//   StreamSubscription<User>? _sub;
//   @override
//   void initState() {
//     super.initState();
//     _sub = userRepo.userStream.listen((u) => setState(() => _user = u));
//   }
//   @override
//   void dispose() {
//     _sub?.cancel();
//     super.dispose();
//   }
//   ```
// - **自定义 BLoC / ViewModel**：内部用 `StreamController<UiState>` 驱动页面，退出作用域时在 `close()` 中释放。
