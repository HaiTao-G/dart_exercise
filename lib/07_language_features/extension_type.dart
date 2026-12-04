/// Dart 语言特性：扩展类型（Extension Type，Dart 3.3+ 零开销静态包装）
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// Extension Type 是 Dart 3.3 引入的重量级类型系统特性：
// - 语法：`extension type const UserId(int value) { ... }`
// - 本质：在「编译期」为底层表示类型（Representation Type，如 `int`、`String`）披上一层
//   全新的强类型外衣，提供专属方法并隔离误用；但在「运行期」会被完全擦除（Zero-Cost），
//   内存中直接就是底层的 `int`，没有任何额外对象分配或包装拆箱开销！
//
// 适用版本与实际价值：
// - 适用版本：Dart 3.3+（本项目 SDK 3.13+/3.14.0 原生支持）。
// - 实际价值 1（强类型领域 ID / 单位安全）：彻底杜绝 `loadOrder(userId, orderId)` 传反参数
//   这种经典低级 Bug，且零内存开销。
// - 实际价值 2（JS 互操作 `dart:js_interop`）：Flutter Web / Dart JS 互操作全面基于
//   Extension Type 静态封装原生 JS 对象，零运行时代理开销。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java                                             | Dart 3.3+ Extension Type                       |
// |------------|--------------------------------------------------|------------------------------------------------|
// | 包装类型   | `record UserId(long value) {}`                   | `extension type const UserId(int value) {}`    |
// | 运行时开销 | 堆上分配真实 `UserId` 对象（直到 Project Valhalla）| 零开销！运行期完全擦除为底层 `int`             |
// | 互操作定位 | JNI / FFM 需显式包装类                           | `dart:js_interop` 的基石（零开销映射 JS 对象） |
// | 类比语言   | Kotlin `@JvmInline value class` / Rust Newtype   | Dart 原生 `extension type`                     |
//
// 资深 Java 开发者一定写过类似 `record UserId(Long value)` 来防止把 `orderId` 误传给 `userId`。
// 在 Java 中这会带来大量短生命周期包装对象和 GC 压力；而在 Dart 3.3+ 中，`extension type`
// 让你以零运行时成本获得同等甚至更强的编译期类型安全！

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) 基本声明：`extension type const UserId(int value) { ... }`
//    - 括号内的 `int value` 是底层表示字段（Representation Field），自动成为 `final` 字段。
//    - 默认情况下，`UserId` 与 `int` 互不兼容（不能直接把 `int` 当作 `UserId`，也不能直接把
//      `UserId` 当作 `int`），实现最严格的领域隔离。
// 2) `implements` 透明子类型：
//    - 如果写成 `extension type const PositiveInt(int value) implements int`，
//      则 `PositiveInt` 自动继承 `int` 的所有运算符与方法，并可直接传给期望 `int` 的 API，
//      但普通 `int` 依然不能隐式赋值给 `PositiveInt`。
// 3) 命名构造函数与校验：可定义 `UserId.parse(String raw)` 等命名构造函数，甚至加 `assert` 或抛异常。

/// 严格隔离的领域 ID：与普通 `int`、`OrderId` 在编译期互不兼容。
extension type const UserId(int value) {
  /// 自定义命名构造函数：支持从字符串安全解析。
  factory UserId.parse(String raw) {
    final parsed = int.parse(raw);
    if (parsed <= 0) {
      throw ArgumentError.value(raw, 'raw', 'UserId 必须为正整数');
    }
    return UserId(parsed);
  }

  /// 提供专属领域方法。
  String toCacheKey() => 'user:$value';
}

/// 另一个独立的领域 ID，底层同样是 `int`，但在编译期绝不能与 `UserId` 混用。
extension type const OrderId(int value) {
  String toCacheKey() => 'order:$value';
}

/// 使用 `implements num` 暴露部分底层能力：支持数值读取，但禁止与普通 `double` 随意混淆业务语义。
extension type const Cents(int value) implements int {
  /// 转换为「元」格式字符串。
  String toYuanString() => '¥${(value / 100).toStringAsFixed(2)}';
}

/// 强类型业务函数：如果调用方把 `orderId` 和 `userId` 传反，编译期直接拦截！
String queryOrderDetail({required UserId userId, required OrderId orderId}) {
  return '查询成功 -> ${userId.toCacheKey()} / ${orderId.toCacheKey()}';
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runExtensionTypeDemo() {
  print('=== 07_language_features / extension_type.dart ===');

  const userId = UserId(10086);
  const orderId = OrderId(90001);
  final parsedUserId = UserId.parse('2048');

  print(queryOrderDetail(userId: userId, orderId: orderId));
  print('解析得到的 UserId 缓存键: ${parsedUserId.toCacheKey()}');

  // 演示 implements int：Cents 可以直接参与 int 运算，同时拥有专属格式化方法
  const itemPrice = Cents(1999);
  const shippingFee = Cents(600);
  final total = Cents(itemPrice + shippingFee);
  print(
    '商品 ${itemPrice.toYuanString()} + 运费 ${shippingFee.toYuanString()} = ${total.toYuanString()}',
  );

  // 验证「零开销类型擦除」：运行时 `userId` 的真实类型就是 `int`！
  print('运行期 userId.runtimeType: ${userId.runtimeType}');
  print('运行期 identical(userId, 10086): ${identical(userId, 10086)}');

  // 下面这行若取消注释会在编译期直接报错：
  // queryOrderDetail(userId: orderId, orderId: userId);
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 误以为 Extension Type 在运行期也能用 `is` 区分：
//    因为运行期类型被擦除，`(userId as Object) is int` 为 `true`，甚至 `(userId as Object) is OrderId`
//    在运行期也会返回 `true`！绝不要用 `is` 在运行时区分两个底层类型相同的 Extension Type。
// 2) 试图在 Extension Type 中声明额外实例字段：
//    Extension Type 只能有唯一的底层表示字段，不允许定义第二个非静态实例字段。
// 3) 忽略 `const` 构造函数：
//    如果底层类型支持常量，建议给 Extension Type 加上 `const`，这样就能在 Widget 常量树中无缝使用。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：定义一个 `extension type const EmailAddress(String value)`，提供 `EmailAddress.validated(String raw)`
//         工厂构造校验必须包含 `@`，并提供 `String get domain` 返回邮箱域名部分。
// 练习 2：定义 `Celsius(double value)` 和 `Fahrenheit(double value)` 两个 Extension Type，
//         分别提供 `toFahrenheit()` 和 `toCelsius()` 转换方法，验证无法直接混传。
// 练习 3：编写一个 `JsonMap` 扩展类型封装 `Map<String, Object?>`，提供类型安全的
//         `String? getString(String key)` 和 `int? getInt(String key)` 辅助方法。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - 路由参数与状态标识：用 `ProductId`、`TenantId`、`ConversationId` 替代满屏裸 `String`/`int`，
//   在列表渲染成千上万个 Item 时既保住强类型安全，又不增加任何 GC 负担。
// - 金额与尺寸单位：用 `Cents`（分）避免浮点精度误差，用 `LogicalPixels` 区分物理像素与逻辑像素。
// - Flutter Web 互操作：官方 `package:web` 全面采用 `extension type` 封装浏览器 DOM 与 JS API。

void main() {
  runExtensionTypeDemo();
}
