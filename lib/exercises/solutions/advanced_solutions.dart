/// 高级练习参考答案与解析（A01 ~ A25）。
///
/// 每道题均包含：完整可运行实现、中文核心解析、Java 对照说明。
library;

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import '../exercise_models.dart';

// ============================================================================
// Part 1：并发、重试超时、Stream 进阶、Isolate、Callable 与 Extension Type（A01 ~ A10）
// ============================================================================

/// A01 参考答案
///
/// 解析：`Future.wait` 并发启动所有任务并按传入顺序汇总结果，任何单个任务失败都会导致整体失败。
/// Java 对照：对标 `CompletableFuture.allOf(futures).thenApply(...)`，Dart 一步即可取回有序 `List<T>`。
Future<List<T>> solA01RunAllParallel<T>(List<Future<T> Function()> tasks) {
  return Future.wait<T>(tasks.map((Future<T> Function() fn) => fn()));
}

/// A02 参考答案
///
/// 解析：循环尝试 `maxRetries + 1` 次，捕获异常后在未耗尽次数前延迟重试，最后一次仍失败则 `rethrow` 保留原始堆栈。
/// Java 对照：Java 中常借助 Spring Retry 或手写循环重试，Dart `rethrow` 可完整保留异步堆栈。
Future<T> solA02RetryAsync<T>(
  Future<T> Function() task, {
  int maxRetries = 3,
  Duration delay = Duration.zero,
}) async {
  int attempt = 0;
  while (true) {
    try {
      return await task();
    } catch (_) {
      if (attempt >= maxRetries) {
        rethrow;
      }
      attempt++;
      if (delay > Duration.zero) {
        await Future<void>.delayed(delay);
      }
    }
  }
}

/// A03 参考答案
///
/// 解析：`Future.timeout(duration, onTimeout: () => fallbackValue)` 在超时时直接降级返回兜底值而不抛 `TimeoutException`。
/// Java 对照：对标 Java 9+ `CompletableFuture.completeOnTimeout(fallbackValue, timeout, unit)`。
Future<T> solA03WithTimeoutFallback<T>(
  Future<T> Function() task, {
  required Duration timeout,
  required T fallbackValue,
}) {
  return task().timeout(timeout, onTimeout: () => fallbackValue);
}

/// A04 参考答案
///
/// 解析：启动最多 `min(maxConcurrency, tasks.length)` 个并发 worker 协程，循环认领下一个索引并写入结果数组，保证峰值并发受控且顺序一致。
/// Java 对照：对标 Java `Executors.newFixedThreadPool(maxConcurrency)` 或 `Semaphore` 限流；Dart 在单事件循环内即可无锁实现并发限流。
Future<List<T>> solA04RunWithConcurrencyLimit<T>(
  List<Future<T> Function()> tasks, {
  required int maxConcurrency,
}) async {
  if (maxConcurrency <= 0) {
    throw ArgumentError.value(maxConcurrency, 'maxConcurrency', '最大并发数必须大于 0');
  }
  if (tasks.isEmpty) {
    return <T>[];
  }
  final List<T?> results = List<T?>.filled(tasks.length, null);
  int nextIndex = 0;

  Future<void> worker() async {
    while (nextIndex < tasks.length) {
      final int current = nextIndex++;
      results[current] = await tasks[current]();
    }
  }

  final int workerCount = maxConcurrency < tasks.length
      ? maxConcurrency
      : tasks.length;
  await Future.wait<void>(
    List<Future<void>>.generate(workerCount, (int _) => worker()),
  );
  return results.cast<T>();
}

/// A05 参考答案
///
/// 解析：`StreamController.broadcast()` 支持多订阅者同时监听同一事件源；等待两个订阅的 `asFuture` 结束后再返回结果确保所有事件已被消费。
/// Java 对照：对标 RxJava `PublishSubject` 或 EventBus 广播分发。
Future<({List<String> infos, List<String> errors})>
solA05DispatchBroadcastEvents(List<String> events) async {
  final StreamController<String> controller =
      StreamController<String>.broadcast();
  final List<String> infos = <String>[];
  final List<String> errors = <String>[];

  final StreamSubscription<String> infoSub = controller.stream.listen((
    String event,
  ) {
    if (event.contains('INFO')) {
      infos.add(event);
    }
  });
  final StreamSubscription<String> errorSub = controller.stream.listen((
    String event,
  ) {
    if (event.contains('ERROR')) {
      errors.add(event);
    }
  });

  for (final String event in events) {
    controller.add(event);
  }
  await controller.close();
  await Future.wait<void>(<Future<void>>[
    infoSub.asFuture<void>(),
    errorSub.asFuture<void>(),
  ]);
  return (infos: infos, errors: errors);
}

/// A06 参考答案
///
/// 解析：使用 `StreamTransformer.fromHandlers` 维护局部缓冲区，凑满 `batchSize` 立即发射，流结束时在 `handleDone` 刷出剩余元素。
/// Java 对照：对标 RxJava `Observable.buffer(batchSize)` 或 Reactor `Flux.buffer(batchSize)`。
Stream<List<int>> solA06BatchStream(Stream<int> source, int batchSize) {
  if (batchSize <= 0) {
    throw ArgumentError.value(batchSize, 'batchSize', '批大小必须大于 0');
  }
  List<int> buffer = <int>[];
  final StreamTransformer<int, List<int>> transformer =
      StreamTransformer<int, List<int>>.fromHandlers(
        handleData: (int data, EventSink<List<int>> sink) {
          buffer.add(data);
          if (buffer.length == batchSize) {
            sink.add(buffer);
            buffer = <int>[];
          }
        },
        handleDone: (EventSink<List<int>> sink) {
          if (buffer.isNotEmpty) {
            sink.add(buffer);
            buffer = <int>[];
          }
          sink.close();
        },
      );
  return source.transform<List<int>>(transformer);
}

/// A07 参考答案
///
/// 解析：通过 `async*` + `await for` 遍历上游流，维护 `hasPrevious` 标志位与上一个元素，仅在变化时 `yield`（标准库 `source.distinct()` 亦可，此处手写展示机制）。
/// Java 对照：对标 RxJava `distinctUntilChanged()`。
Stream<T> solA07DistinctConsecutive<T>(Stream<T> source) async* {
  bool hasPrevious = false;
  T? previous;
  await for (final T item in source) {
    if (!hasPrevious || item != previous) {
      hasPrevious = true;
      previous = item;
      yield item;
    }
  }
}

/// A08 顶层纯函数：供 `Isolate.run` 在独立隔离区执行，避免捕获外层闭包。
int _countPrimesSync(int limit) {
  if (limit < 2) {
    return 0;
  }
  int count = 0;
  for (int n = 2; n <= limit; n++) {
    bool isPrime = true;
    for (int d = 2; d * d <= n; d++) {
      if (n % d == 0) {
        isPrime = false;
        break;
      }
    }
    if (isPrime) {
      count++;
    }
  }
  return count;
}

/// A08 参考答案
///
/// 解析：Dart 单线程事件循环不适合直接跑 CPU 密集型计算，使用 `Isolate.run` 一行即可把计算卸載到独立内存空间的 Isolate，防止 Flutter UI 掉帧。
/// Java 对照：Java 多线程共享堆内存需加锁同步；Dart Isolate 之间完全内存隔离，只通过消息传递通信，天然避免数据竞争。
Future<int> solA08CountPrimesInIsolate(int limit) {
  return Isolate.run<int>(() => _countPrimesSync(limit));
}

/// A09 辅助可调用类：实现 `call` 方法。
class _TieredDiscountCalculator {
  const _TieredDiscountCalculator();

  double call(double amount) {
    final double factor = amount >= 500
        ? 0.8
        : amount >= 100
        ? 0.9
        : 1.0;
    return double.parse((amount * factor).toStringAsFixed(2));
  }
}

/// A09 参考答案
///
/// 解析：任何实现了 `call(...)` 方法的类实例都可以像函数一样直接调用（如 `calculator(amount)`），常用于 Clean Architecture 的 UseCase 类。
/// Java 对照：Java 无可调用对象语法，只能实现 `Function<Double, Double>` 并显式调用 `.apply(amount)`。
List<double> solA09ApplyTieredDiscounts(List<double> amounts) {
  const _TieredDiscountCalculator calculator = _TieredDiscountCalculator();
  return <double>[for (final double amount in amounts) calculator(amount)];
}

/// A10 参考答案
///
/// 解析：`extension type const Cents(int value)` 是 Dart 3.3+ 提供的零运行时开销值包装类型，编译后直接擦除为底层 `int`，兼具类型安全与极致性能。
/// Java 对照：类似 Kotlin `value class` 或未来 Java Project Valhalla 的值类型，目前标准 Java 只能用普通包装类并承受额外堆分配开销。
String solA10FormatTotalCents(
  List<Cents> items, {
  Cents discount = const Cents(0),
}) {
  Cents total = const Cents(0);
  for (final Cents item in items) {
    total = total + item;
  }
  final Cents afterDiscount = total - discount;
  final Cents clamped = afterDiscount.value < 0
      ? const Cents(0)
      : afterDiscount;
  return '¥${clamped.toYuan().toStringAsFixed(2)}';
}

// ============================================================================
// Part 2：JSON 编解码、拦截器、缓存仓储与复杂状态机（A11 ~ A20）
// ============================================================================

/// A11 参考答案
///
/// 解析：使用 `jsonDecode` 解析为动态结构后，通过严格类型模式检查（避免隐式 `dynamic` 强转）构造 `UserDto`，任何缺失或类型错误均抛出 `FormatException`。
/// Java 对照：Java 常靠 Jackson/Gson 反射反序列化；Flutter 禁用反射（`dart:mirrors`），通常手写 `fromJson` 或配合 `json_serializable` 代码生成。
UserDto solA11ParseUserDto(String jsonStr) {
  final Object? decoded;
  try {
    decoded = jsonDecode(jsonStr);
  } catch (e) {
    throw FormatException('JSON 格式非法: $e');
  }
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('根节点必须是 JSON 对象');
  }
  final Object? id = decoded['id'];
  final Object? name = decoded['name'];
  final Object? email = decoded['email'];
  final Object? age = decoded['age'];
  final Object? rawRoles = decoded['roles'];

  if (id is! int || name is! String || email is! String) {
    throw const FormatException('缺少必填字段或类型错误（id/name/email）');
  }
  if (age is! int?) {
    throw const FormatException('age 字段必须为整数或 null');
  }
  final List<String> roles = <String>[];
  if (rawRoles != null) {
    if (rawRoles is! List<Object?>) {
      throw const FormatException('roles 字段必须为数组');
    }
    for (final Object? item in rawRoles) {
      if (item is! String) {
        throw const FormatException('roles 元素必须为字符串');
      }
      roles.add(item);
    }
  }
  return UserDto(id: id, name: name, email: email, age: age, roles: roles);
}

/// A12 参考答案
///
/// 解析：Map 字面量同样支持 Collection-if（`if (user.age != null) 'age': user.age`），可简洁地省略空字段。
/// Java 对照：对标 Jackson 的 `@JsonInclude(Include.NON_NULL)` 注解效果。
Map<String, Object?> solA12UserDtoToJson(UserDto user) {
  return <String, Object?>{
    'id': user.id,
    'name': user.name,
    'email': user.email,
    if (user.age != null) 'age': user.age,
    'roles': List<String>.from(user.roles),
  };
}

/// A13 参考答案
///
/// 解析：注意 JSON 中的数字如 `100` 会被 `jsonDecode` 解析为 `int`，用 `num` 校验后再 `.toDouble()` 是 Dart JSON 解析的经典最佳实践。
/// Java 对照：Jackson 会按目标字段类型自动转换数值，而 Dart `jsonDecode` 返回原生 `int`/`double`，需要显式 `as num` 再 `.toDouble()`。
OrderModel solA13ParseOrderModel(String jsonStr) {
  final Object? decoded;
  try {
    decoded = jsonDecode(jsonStr);
  } catch (e) {
    throw FormatException('订单 JSON 解析失败: $e');
  }
  if (decoded is! Map<String, Object?>) {
    throw const FormatException('订单 JSON 根节点必须为对象');
  }
  final Object? orderId = decoded['orderId'];
  final Object? userId = decoded['userId'];
  final Object? status = decoded['status'];
  final Object? rawItems = decoded['items'];
  if (orderId is! String ||
      userId is! String ||
      status is! String ||
      rawItems is! List<Object?>) {
    throw const FormatException('订单必填字段缺失或类型错误');
  }

  final List<OrderItem> items = <OrderItem>[];
  for (final Object? rawItem in rawItems) {
    if (rawItem is! Map<String, Object?>) {
      throw const FormatException('订单明细项必须为对象');
    }
    final Object? sku = rawItem['sku'];
    final Object? quantity = rawItem['quantity'];
    final Object? unitPrice = rawItem['unitPrice'];
    if (sku is! String || quantity is! int || unitPrice is! num) {
      throw const FormatException('订单明细字段类型错误');
    }
    items.add(
      OrderItem(sku: sku, quantity: quantity, unitPrice: unitPrice.toDouble()),
    );
  }

  return OrderModel(
    orderId: orderId,
    userId: userId,
    items: items,
    status: status,
  );
}

/// A14 参考答案
///
/// 解析：从末尾拦截器向前逆序包裹 `next` 函数，最终形成外层到内层的洋葱调用链；这是 Dio / OkHttp / Express 中间件的核心原理。
/// Java 对照：对标 OkHttp `Interceptor.Chain.proceed(request)`。
Future<MockHttpResponse> solA14ExecuteWithInterceptors(
  MockHttpRequest request,
  List<
    Future<MockHttpResponse> Function(
      MockHttpRequest req,
      Future<MockHttpResponse> Function(MockHttpRequest) next,
    )
  >
  interceptors,
  Future<MockHttpResponse> Function(MockHttpRequest) sender,
) {
  Future<MockHttpResponse> Function(MockHttpRequest) pipeline = sender;
  for (int i = interceptors.length - 1; i >= 0; i--) {
    final Future<MockHttpResponse> Function(
      MockHttpRequest req,
      Future<MockHttpResponse> Function(MockHttpRequest) next,
    )
    interceptor = interceptors[i];
    final Future<MockHttpResponse> Function(MockHttpRequest) next = pipeline;
    pipeline = (MockHttpRequest req) => interceptor(req, next);
  }
  return pipeline(request);
}

/// A15 参考答案
///
/// 解析：在闭包中维护 `Map<K, ({V value, DateTime expiresAt})>`，通过注入的 `clock()` 判断是否过期（支持单元测试确定性时间控制）。
/// Java 对照：对标 Caffeine / Guava Cache 的 `expireAfterWrite`，以及 Java 测试中常用的 `java.time.Clock` 注入。
Future<V> Function(K key) solA15CreateTtlCacheLoader<K, V>({
  required Future<V> Function(K key) loader,
  required Duration ttl,
  required DateTime Function() clock,
}) {
  final Map<K, ({V value, DateTime expiresAt})> cache =
      <K, ({V value, DateTime expiresAt})>{};

  return (K key) async {
    final DateTime now = clock();
    final ({V value, DateTime expiresAt})? entry = cache[key];
    if (entry != null && now.isBefore(entry.expiresAt)) {
      return entry.value;
    }
    final V fresh = await loader(key);
    cache[key] = (value: fresh, expiresAt: clock().add(ttl));
    return fresh;
  };
}

/// A16 参考答案
///
/// 解析：用 `inFlight` Map 记录正在进行的 `Future<V>`，并发调用同一 key 直接返回同一 Future，并在 `whenComplete` 中移除记录（异常也不泄露）。
/// Java 对照：对标 Java `ConcurrentHashMap<K, CompletableFuture<V>>` + `whenComplete`，但 Dart 单线程无需并发锁。
Future<V> Function(K key) solA16DeduplicateInFlight<K, V>(
  Future<V> Function(K key) loader,
) {
  final Map<K, Future<V>> inFlight = <K, Future<V>>{};

  return (K key) {
    final Future<V>? existing = inFlight[key];
    if (existing != null) {
      return existing;
    }
    final Future<V> future = loader(key).whenComplete(() {
      inFlight.remove(key);
    });
    inFlight[key] = future;
    return future;
  };
}

/// A17 参考答案
///
/// 解析：先过滤出 `paid` / `delivered` 有效订单，再按 `userId` 累加 `totalAmount`，最后统一保留两位小数避免浮点尾差。
/// Java 对照：对标 `orders.stream().filter(...).collect(Collectors.groupingBy(OrderModel::getUserId, Collectors.summingDouble(OrderModel::getTotalAmount)))`。
Map<String, double> solA17AggregateUserSpend(List<OrderModel> orders) {
  final Map<String, double> totals = <String, double>{};
  for (final OrderModel order in orders) {
    if (order.status != 'paid' && order.status != 'delivered') {
      continue;
    }
    totals.update(
      order.userId,
      (double prev) => prev + order.totalAmount,
      ifAbsent: () => order.totalAmount,
    );
  }
  return <String, double>{
    for (final MapEntry<String, double> entry in totals.entries)
      entry.key: double.parse(entry.value.toStringAsFixed(2)),
  };
}

/// A18 参考答案
///
/// 解析：Dart 默认的 `Map` 字面量底层就是 `LinkedHashMap`（保持插入顺序）；每次命中或写入时先 `remove(key)` 再重新插入即可将 key 移至尾部，淘汰时直接 `remove(cache.keys.first)`。
/// Java 对照：Java 中实现 LRU 常需继承 `LinkedHashMap` 并重写 `removeEldestEntry`（带 `accessOrder = true`）。
List<String> solA18SimulateLruCache(int capacity, List<String> operations) {
  final Map<String, String> cache = <String, String>{};
  final List<String> outputs = <String>[];

  for (final String op in operations) {
    final List<String> parts = op.split(':');
    if (parts[0] == 'PUT' && parts.length == 3) {
      final String key = parts[1];
      final String value = parts[2];
      if (capacity <= 0) {
        continue;
      }
      if (cache.containsKey(key)) {
        cache.remove(key);
      } else if (cache.length >= capacity) {
        cache.remove(cache.keys.first);
      }
      cache[key] = value;
    } else if (parts[0] == 'GET' && parts.length == 2) {
      final String key = parts[1];
      final String? value = cache.remove(key);
      if (value == null) {
        outputs.add('MISS');
      } else {
        cache[key] = value;
        outputs.add(value);
      }
    }
  }
  return outputs;
}

/// A19 参考答案
///
/// 解析：将 `(state, event)` 打包为二元组 Record 进行 `switch` 模式匹配，把二维状态转移表写得清晰如文档。
/// Java 对照：Java 需要嵌套两层 `switch` 或手写状态模式类，远不如 Dart 3 Record + Sealed Pattern 紧凑。
OrderState solA19OrderTransition(OrderState state, OrderEvent event) {
  return switch ((state, event)) {
    (
      OrderPending(:final String orderId),
      PayOrderEvent(:final String transactionId),
    ) =>
      OrderPaid(orderId, transactionId),
    (
      OrderPending(:final String orderId),
      CancelOrderEvent(:final String reason),
    ) =>
      OrderCancelled(orderId, reason),
    (
      OrderPaid(:final String orderId),
      ShipOrderEvent(:final String trackingNo),
    ) =>
      OrderShipped(orderId, trackingNo),
    (
      OrderPaid(:final String orderId),
      CancelOrderEvent(:final String reason),
    ) =>
      OrderCancelled(orderId, reason),
    (OrderShipped(:final String orderId), DeliverOrderEvent()) =>
      OrderDelivered(orderId),
    _ => throw StateError('非法状态转移: $state + $event'),
  };
}

/// A20 参考答案
///
/// 解析：从 `initialState` 出发依次调用 `solA19OrderTransition`，把每步新状态追加到轨迹列表，遇到非法事件直接向外抛出 `StateError`。
/// Java 对照：类似事件溯源（Event Sourcing）的状态归约（Aggregate Replay）。
List<OrderState> solA20ReplayOrderEvents(
  OrderState initialState,
  List<OrderEvent> events,
) {
  final List<OrderState> history = <OrderState>[initialState];
  OrderState current = initialState;
  for (final OrderEvent event in events) {
    current = solA19OrderTransition(current, event);
    history.add(current);
  }
  return history;
}

// ============================================================================
// Part 3：Flutter 迁移综合实战（A21 ~ A25）
// ============================================================================

/// A21 参考答案
///
/// 解析：模拟 Flutter 声明式 UI 构建：命名参数 + Collection-if（条件渲染副标题）+ Collection-for（列表项渲染）。
/// Java 对照：类似 Android Jetpack Compose 的声明式思路，替代传统 Android XML + 命令式 `ViewGroup.addView()`。
WidgetSpec solA21BuildCardWidgetSpec({
  required String title,
  String? subtitle,
  required List<String> items,
}) {
  return WidgetSpec(
    type: 'Column',
    props: <String, Object?>{'title': title},
    children: <WidgetSpec>[
      WidgetSpec(type: 'Title', props: <String, Object?>{'text': title}),
      if (subtitle != null && subtitle.isNotEmpty)
        WidgetSpec(
          type: 'Subtitle',
          props: <String, Object?>{'text': subtitle},
        ),
      for (final String item in items)
        WidgetSpec(type: 'ListTile', props: <String, Object?>{'label': item}),
    ],
  );
}

/// A22 参考答案
///
/// 解析：Flutter 不可变状态更新的核心痛点是“区分不传 `bio`（保持原值）与显式置空 `bio`”，这里通过 `clearBio` 布尔标志显式表达置空意图并生成新实例。
/// Java 对照：Java 的 `record` 同样不可变，通常需手写 `withXxx` 或借助 MapStruct/Immutables/Freezed。
ProfileUiState solA22UpdateProfileState(
  ProfileUiState current, {
  bool toggleFollow = false,
  String? newBio,
  bool clearBio = false,
}) {
  final bool nextFollowing = toggleFollow
      ? !current.isFollowing
      : current.isFollowing;
  int nextFollowers = current.followers;
  if (toggleFollow) {
    nextFollowers = nextFollowing
        ? current.followers + 1
        : (current.followers > 0 ? current.followers - 1 : 0);
  }
  final String? nextBio = clearBio ? null : (newBio ?? current.bio);
  return ProfileUiState(
    username: current.username,
    followers: nextFollowers,
    isFollowing: nextFollowing,
    bio: nextBio,
  );
}

/// A23 参考答案
///
/// 解析：使用 Dart 3 穷举 `switch` + `when` 守卫同时处理加载、错误、空列表与非空列表四种 UI 状态，避免漏掉空态页面。
/// Java 对照：在 Android 开发中对标 Kotlin `sealed class UiState` + `when`，Dart 3 提供了同等强大的穷举安全保障。
String solA23RenderAsyncList(UiAsyncState<List<String>> state) {
  return switch (state) {
    UiLoading<List<String>>() => 'LOADING',
    UiError<List<String>>(:final String message) => 'ERROR:$message',
    UiData<List<String>>(:final List<String> value) when value.isEmpty =>
      'EMPTY',
    UiData<List<String>>(:final List<String> value) =>
      'DATA:${value.join(',')}',
  };
}

/// A24 参考答案
///
/// 解析：使用 `async*` 实现类似 Rx `scan` 的有状态流累加器，每次事件到达都更新总额并钳制下界 `0.0`，完美对应 Flutter `StreamBuilder` 数据源。
/// Java 对照：对标 RxJava `Observable.scan(initialTotal, ...)`。
Stream<double> solA24RunningCartTotal(
  Stream<double> deltaStream, {
  double initialTotal = 0.0,
}) async* {
  double running = initialTotal < 0.0 ? 0.0 : initialTotal;
  await for (final double delta in deltaStream) {
    running += delta;
    if (running < 0.0) {
      running = 0.0;
    }
    yield running;
  }
}

/// A25 参考答案
///
/// 解析：复制初始集合避免外部可变副作用，每次点击切换选中状态后生成升序快照列表并通过 `onChanged` 回调上报父组件，体现 Flutter 单向数据流（Unidirectional Data Flow）。
/// Java 对照：类似 Android `RecyclerView.Adapter` 向 `ViewModel` 回调 `OnItemClickListener`，但在 Flutter 中直接传递 `void Function(List<int>)` 回调即可，无需定义接口。
List<int> solA25SimulateStateLifting({
  required Set<int> initialSelected,
  required List<int> tappedIndices,
  required void Function(List<int> selected) onChanged,
}) {
  final Set<int> selected = Set<int>.from(initialSelected);
  for (final int index in tappedIndices) {
    if (!selected.remove(index)) {
      selected.add(index);
    }
    final List<int> snapshot = selected.toList()..sort();
    onChanged(snapshot);
  }
  return selected.toList()..sort();
}
