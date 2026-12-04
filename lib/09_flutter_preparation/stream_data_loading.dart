/// Flutter 迁移准备：Stream 实时数据流、订阅管理与模拟 `StreamBuilder` 渲染
/// （覆盖 Flutter 迁移场景 6）
library;

import 'dart:async';

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 【场景 6】如果说 `Future<T>` 代表「未来到达的单个结果」，那么 `Stream<T>` 就代表
// 「随时间陆续到达的一连串异步事件」（如聊天消息、实时股价行情、下载进度、位置定位、传感器流）。
//
// 核心概念：
// - `StreamController<T>`：流的生产者控制器，通过 `.add(event)` 推送数据、`.addError(e)` 推送错误、
//   `.close()` 关闭流。
// - `StreamController<T>.broadcast()`：广播流，允许多个监听者同时订阅（如多个页面共享同一消息总线）。
// - `StreamSubscription<T>`：调用 `stream.listen(...)` 返回的订阅句柄，页面销毁时必须调用
//   `await subscription.cancel()` 释放资源，防止内存泄漏！

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java (RxJava / Project Reactor / WebFlux)    | Dart / Flutter (`dart:async` 原生 Stream)     |
// |------------|----------------------------------------------|-----------------------------------------------|
// | 响应式流   | `Flux<T>` / `Observable<T>`                  | 语言原生 `Stream<T>`（无需引入第三方库）      |
// | 发射器     | `Sinks.Many<T>` / `PublishSubject<T>`        | `StreamController<T>.broadcast()`             |
// | 订阅释放   | `Disposable.dispose()`                       | `StreamSubscription.cancel()`                 |
// | 变换操作符 | `.filter()` / `.map()` / `.distinct()`       | `.where()` / `.map()` / `.distinct()` / `async*`|

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) 单订阅流（Single-Subscription Stream）vs 广播流（Broadcast Stream）：
//    - 单订阅流（默认 `StreamController()`、`async*` 生成器）只能被 `listen` 一次，适合文件读取、HTTP 响应体。
//    - 广播流（`StreamController.broadcast()`）可被多个组件同时监听，适合 WebSocket 推送、全局事件流。
// 2) `StreamBuilder<T>` 的工作原理：
//    - 组件挂载时自动订阅 `stream`，每次收到新事件触发 `builder(context, snapshot)` 重绘。
//    - 组件卸载（`dispose`）时自动调用 `subscription.cancel()`，避免手动管理漏取消。

/// 实时股价行情事件模型。
class StockTick {
  const StockTick({
    required this.symbol,
    required this.price,
    required this.changePercent,
  });

  final String symbol;
  final double price;
  final double changePercent;

  @override
  String toString() {
    final sign = changePercent >= 0 ? '+' : '';
    return '$symbol: \$${price.toStringAsFixed(2)} ($sign${changePercent.toStringAsFixed(2)}%)';
  }
}

/// 模拟 WebSocket 实时行情推送服务（使用广播流，允许多个组件订阅）。
class MockStockQuoteFeed {
  final StreamController<StockTick> _controller =
      StreamController<StockTick>.broadcast();

  Stream<StockTick> get stream => _controller.stream;

  Future<void> startPushingDemoTicks() async {
    const ticks = <StockTick>[
      StockTick(symbol: 'GOOG', price: 185.20, changePercent: 0.45),
      StockTick(symbol: 'GOOG', price: 186.10, changePercent: 0.94),
      StockTick(symbol: 'GOOG', price: 185.80, changePercent: 0.78),
      StockTick(symbol: 'GOOG', price: 187.50, changePercent: 1.70),
    ];

    for (final tick in ticks) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (!_controller.isClosed) {
        _controller.add(tick);
      }
    }
  }

  Future<void> dispose() async {
    await _controller.close();
  }
}

/// 模拟 Flutter 的 `StreamBuilder<T>` 生命周期：自动订阅、每次事件重绘、销毁时取消订阅。
class SimulatedStreamBuilder<T> {
  SimulatedStreamBuilder({required this.stream, required this.builder});

  final Stream<T> stream;
  final String Function(T? data, String connectionState) builder;
  StreamSubscription<T>? _subscription;

  void mount() {
    print(builder(null, 'waiting'));
    _subscription = stream.listen(
      (T event) {
        print(builder(event, 'active'));
      },
      onError: (Object error) {
        print('[StreamBuilder ERROR] $error');
      },
      onDone: () {
        print('[StreamBuilder DONE] 数据流已关闭');
      },
    );
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    print('[StreamBuilder DISPOSE] 已取消订阅，释放资源');
  }
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

Future<void> runStreamDataLoadingDemo() async {
  print('=== 09_flutter_preparation / stream_data_loading.dart ===');

  final feed = MockStockQuoteFeed();

  // 利用 Stream 操作符过滤出涨幅 > 0.5% 的行情，模拟 StreamBuilder 挂载监听
  final filteredStream = feed.stream.where(
    (StockTick tick) => tick.changePercent > 0.5,
  );

  final tickerWidget = SimulatedStreamBuilder<StockTick>(
    stream: filteredStream,
    builder: (StockTick? tick, String state) {
      if (state == 'waiting') {
        return '[UI 行情卡片] 正在连接实时行情流...';
      }
      return '[UI 行情卡片] 实时更新 -> $tick';
    },
  );

  // 1. 组件挂载并开始订阅
  tickerWidget.mount();

  // 2. 服务端推送实时事件（等待事件队列刷新以确保最后一条广播事件渲染完成）
  await feed.startPushingDemoTicks();
  await Future<void>.delayed(Duration.zero);

  // 3. 模拟用户离开页面：取消订阅 + 关闭底层 Controller
  await tickerWidget.dispose();
  await feed.dispose();
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 忘记取消 `StreamSubscription` 或忘记 `controller.close()`：
//    这是 Flutter 中最常见的内存泄漏来源，还会导致页面已退出但回调仍在执行并报错。
// 2) 对单订阅流重复调用 `.listen()`：
//    会直接抛出 `StateError: Bad state: Stream has already been listened to.`；
//    若需多处监听，必须使用 `StreamController.broadcast()` 或 `.asBroadcastStream()`。
// 3) 在 `build()` 中每次都新建 `stream.where(...)` 或新开 `StreamController`：
//    每次重绘都会断流重连并丢失状态，流对象应在 `initState()` 或 ViewModel 中稳定持有。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：使用 `async*` 和 `yield` 编写一个倒计时流 `Stream<int> countdown(int from)`，
//         每隔 100ms 发射 `from, from - 1, ..., 0`，并用 `await for` 消费打印。
// 练习 2：给 `MockStockQuoteFeed` 挂载两个不同的 `SimulatedStreamBuilder`（一个展示价格，
//         一个只在价格 > 187 时触发「价格突破预警」），验证广播流的多播能力。
// 练习 3：在 `MockStockQuoteFeed` 中主动调用 `_controller.addError('断线重连中')`，
//         观察 `onError` 回调如何捕获错误而不中断流。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `StreamBuilder<T>`：实时聊天室（WebSocket）、倒计时、下载进度条、蓝牙/GPS 实时定位。
// - BLoC / Cubit 的底层状态通道就是一个 `Stream<State>`；Riverpod 的 `StreamProvider`
//   则自动帮你处理了 `StreamSubscription` 的订阅与销毁生命周期。

Future<void> main() async {
  await runStreamDataLoadingDemo();
}
