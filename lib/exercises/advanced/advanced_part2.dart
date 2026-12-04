/// 高级练习 Part 2（A11 ~ A20）：JSON 反序列化、Model 转换、模拟 HTTP 拦截器、缓存仓储模式与复杂状态机。
///
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

import '../exercise_models.dart';

/// 题目编号：A11
/// 知识点：`dart:convert` JSON 解析与强类型防御性反序列化
/// 题目描述：将 JSON 字符串反序列化为 `UserDto`：
/// - 必填字段：`id`（int）、`name`（String）、`email`（String）
/// - 可选字段：`age`（`int?`）、`roles`（`List<String>`，缺失时默认空列表）
/// - 若 JSON 非法或必填字段缺失/类型不匹配，抛出 `FormatException`。
/// 输入输出要求：
/// - 输入：`String jsonStr`
/// - 输出：`UserDto`
/// 参考测试用例：
/// - `exA11ParseUserDto('{"id":1,"name":"Ada","email":"a@b.com","roles":["admin"]}')`
UserDto exA11ParseUserDto(String jsonStr) {
  throw UnimplementedError('A11 尚未作答');
}

/// 题目编号：A12
/// 知识点：Model 序列化与过滤空值字段
/// 题目描述：将 `UserDto` 转换为 JSON Map（`Map<String, Object?>`），若 `age == null` 则省略 `'age'` 键；若 `roles` 为空则保留 `'roles': <String>[]`。
/// 输入输出要求：
/// - 输入：`UserDto user`
/// - 输出：`Map<String, Object?>`
/// 参考测试用例：
/// - `age == null` 时返回的 Map 中 `containsKey('age') == false`。
Map<String, Object?> exA12UserDtoToJson(UserDto user) {
  throw UnimplementedError('A12 尚未作答');
}

/// 题目编号：A13
/// 知识点：嵌套 JSON 解析与领域模型转换（DTO -> Domain Model）
/// 题目描述：解析订单 JSON 字符串为 `OrderModel`（包含 `orderId`、`userId`、`status` 及 `items` 列表，每项含 `sku`、`quantity`、`unitPrice`（支持 int/double 自动转 double））。非法格式抛出 `FormatException`。
/// 输入输出要求：
/// - 输入：`String jsonStr`
/// - 输出：`OrderModel`
/// 参考测试用例：
/// - 解析嵌套 `items` 后 `order.totalAmount` 计算正确。
OrderModel exA13ParseOrderModel(String jsonStr) {
  throw UnimplementedError('A13 尚未作答');
}

/// 题目编号：A14
/// 知识点：模拟 HTTP 拦截器链（对标 Dio Interceptor / OkHttp Interceptor）
/// 题目描述：实现洋葱模型拦截器执行器：依次应用请求拦截器列表 `interceptors`（按注册顺序），最后调用底层 `sender(req)` 返回 `MockHttpResponse`。
/// 输入输出要求：
/// - 输入：`MockHttpRequest request`, `List<Future<MockHttpResponse> Function(MockHttpRequest req, Future<MockHttpResponse> Function(MockHttpRequest) next)> interceptors`, `Future<MockHttpResponse> Function(MockHttpRequest) sender`
/// - 输出：`Future<MockHttpResponse>`
/// 参考测试用例：
/// - 拦截器 1 注入 Auth Header -> 拦截器 2 记录/修改 Header -> sender 返回响应。
Future<MockHttpResponse> exA14ExecuteWithInterceptors(
  MockHttpRequest request,
  List<
    Future<MockHttpResponse> Function(
      MockHttpRequest req,
      Future<MockHttpResponse> Function(MockHttpRequest) next,
    )
  >
  interceptors,
  Future<MockHttpResponse> Function(MockHttpRequest) sender,
) async {
  throw UnimplementedError('A14 尚未作答');
}

/// 题目编号：A15
/// 知识点：仓储模式 + TTL 内存缓存（Repository Pattern）
/// 题目描述：创建一个带 TTL 过期策略的异步缓存读取器函数 `Future<V> Function(K key)`：
/// - 命中缓存且未超过 `ttl`（使用 `clock()` 获取当前时间）时直接返回缓存值，不调用 `loader`
/// - 未命中或已过期时调用 `loader(key)` 并更新缓存
/// 输入输出要求：
/// - 输入：`{required Future<V> Function(K key) loader, required Duration ttl, required DateTime Function() clock}`
/// - 输出：`Future<V> Function(K key)`
/// 参考测试用例：
/// - 在 `ttl` 内重复查询相同 key 时 `loader` 只被调用一次；超过 `ttl` 后重新加载。
Future<V> Function(K key) exA15CreateTtlCacheLoader<K, V>({
  required Future<V> Function(K key) loader,
  required Duration ttl,
  required DateTime Function() clock,
}) {
  throw UnimplementedError('A15 尚未作答');
}

/// 题目编号：A16
/// 知识点：请求去重合并（In-Flight Request Deduplication）
/// 题目描述：包装异步加载函数 `loader`，当同一个 `key` 在前一次请求尚未完成时再次被并发调用，复用同一个 `Future` 而不是重复触发 `loader`；请求完成（无论成功或失败）后清理在途记录，下次调用重新触发。
/// 输入输出要求：
/// - 输入：`Future<V> Function(K key) loader`
/// - 输出：`Future<V> Function(K key)`
/// 参考测试用例：
/// - 并发两次请求同一 key 时底层 `loader` 仅执行一次。
Future<V> Function(K key) exA16DeduplicateInFlight<K, V>(
  Future<V> Function(K key) loader,
) {
  throw UnimplementedError('A16 尚未作答');
}

/// 题目编号：A17
/// 知识点：批量订单报表聚合（多维度 Group + Reduce）
/// 题目描述：统计订单列表中每个 `userId` 的**已支付或已完成**（`status == 'paid'` 或 `status == 'delivered'`）订单总金额，保留两位小数四舍五入为 `double`。
/// 输入输出要求：
/// - 输入：`List<OrderModel> orders`
/// - 输出：`Map<String, double>`
/// 参考测试用例：
/// - 忽略 `'cancelled'` 与 `'pending'` 状态的订单，按 `userId` 聚合总金额。
Map<String, double> exA17AggregateUserSpend(List<OrderModel> orders) {
  throw UnimplementedError('A17 尚未作答');
}

/// 题目编号：A18
/// 知识点：简易 LRU 缓存（利用 Dart `LinkedHashMap` 有序特性）
/// 题目描述：模拟容量为 `capacity` 的 LRU 缓存，依次执行操作列表 `operations`：
/// - `'PUT:key:value'`：写入或更新键值（并刷新为最近使用；超出容量时淘汰最久未使用的键）
/// - `'GET:key'`：读取键（命中则刷新为最近使用并记录对应值；未命中记录 `'MISS'`）
/// 返回所有 `GET` 操作的结果列表。
/// 输入输出要求：
/// - 输入：`int capacity`, `List<String> operations`
/// - 输出：`List<String>`
/// 参考测试用例：
/// - `exA18SimulateLruCache(2, ['PUT:a:1', 'PUT:b:2', 'GET:a', 'PUT:c:3', 'GET:b', 'GET:c']) == ['1', 'MISS', '3']`
List<String> exA18SimulateLruCache(int capacity, List<String> operations) {
  throw UnimplementedError('A18 尚未作答');
}

/// 题目编号：A19
/// 知识点：密封类状态机单步转移（Sealed State Machine）
/// 题目描述：实现订单状态机转移函数 `transition(state, event)`：
/// - `OrderPending(id)` + `PayOrderEvent(tx)` -> `OrderPaid(id, tx)`
/// - `OrderPending(id)` + `CancelOrderEvent(reason)` -> `OrderCancelled(id, reason)`
/// - `OrderPaid(id, _)` + `ShipOrderEvent(track)` -> `OrderShipped(id, track)`
/// - `OrderPaid(id, _)` + `CancelOrderEvent(reason)` -> `OrderCancelled(id, reason)`
/// - `OrderShipped(id, _)` + `DeliverOrderEvent()` -> `OrderDelivered(id)`
/// - 其他非法状态转移均抛出 `StateError`。
/// 输入输出要求：
/// - 输入：`OrderState state`, `OrderEvent event`
/// - 输出：`OrderState`
/// 参考测试用例：
/// - `exA19OrderTransition(const OrderPending('O1'), const PayOrderEvent('TX1')) == const OrderPaid('O1', 'TX1')`
OrderState exA19OrderTransition(OrderState state, OrderEvent event) {
  throw UnimplementedError('A19 尚未作答');
}

/// 题目编号：A20
/// 知识点：状态机事件流回放（Event Sourcing / Fold）
/// 题目描述：从 `initialState` 出发，依次应用 `events` 列表中的每个事件（复用 A19 转移规则），返回最终状态；若中途遇到非法事件，捕获并保持当前状态继续处理后续事件，还是直接停止？
/// 本题规定：采用**严格模式**，若某个事件非法则立即抛出 `StateError`；若全部合法，返回包含初始状态与每步新状态的完整轨迹列表 `List<OrderState>`（长度为 `events.length + 1`）。
/// 输入输出要求：
/// - 输入：`OrderState initialState`, `List<OrderEvent> events`
/// - 输出：`List<OrderState>`
/// 参考测试用例：
/// - `[Pending] -> Pay -> Ship -> Deliver` 返回长度为 4 的状态轨迹列表。
List<OrderState> exA20ReplayOrderEvents(
  OrderState initialState,
  List<OrderEvent> events,
) {
  throw UnimplementedError('A20 尚未作答');
}
