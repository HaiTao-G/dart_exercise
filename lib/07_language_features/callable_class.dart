/// Dart 语言特性：可调用类（Callable Class，`call()` 方法）
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 在 Dart 中，任何类只要实现了名为 `call(...)` 的实例方法，其实例就可以像普通函数一样
// 直接使用圆括号 `instance(...)` 调用！这种类称为「可调用类（Callable Class）」。
//
// 适用场景与实际价值：
// - Clean Architecture 中的用例类（UseCase / Interactor）：如 `GetUserProfileUseCase`，
//   既能通过构造函数注入依赖（Repository），调用时又可以极简地写成 `await getUserProfile(userId)`。
// - 有状态的策略对象（Stateful Strategy）或可配置校验器：把配置参数保存在对象字段中，
//   同时对外保持函数式调用接口，且可直接赋值给匹配签名的函数类型变量！

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java                                             | Dart                                            |
// |------------|--------------------------------------------------|-------------------------------------------------|
// | 函数式接口 | `Function<T, R>` / `Predicate<T>` / 自定义 `@FunctionalInterface` | 直接定义 `call(...)` 方法，无需实现特定接口 |
// | 调用语法   | 必须显式调用方法名：`validator.test(input)` / `useCase.execute(req)` | 可直接像函数一样调用：`validator(input)` / `useCase(req)` |
// | 类型兼容   | 需通过方法引用 `obj::apply` 转为函数接口         | 可调用对象可直接传给期望对应函数签名的参数（自动 tear-off `call`） |
//
// Java 开发者理解起来非常直观：Dart 的 `call()` 类似于 Kotlin 的 `operator fun invoke()`
// 或 Python 的 `__call__`，本质上是语言级语法糖，把 `obj(args)` 编译为 `obj.call(args)`。

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) `call` 方法可以是同步的，也可以是 `async` 返回 `Future<T>`；参数支持位置参数、可选参数、命名参数。
// 2) 当把一个 Callable Class 实例传给需要函数类型（如 `bool Function(String)`）的位置时，
//    Dart 会自动将其 `call` 方法隐式 tear-off，无缝融入高阶函数（如 `List.where`）。
// 3) 命名规范：不要为了炫技给普通实体类加 `call()`；仅当该类天然代表「单一核心动作」
//    （如 UseCase、Validator、DiscountStrategy、Command）时使用，避免降低代码可读性。

/// 示例 1：策略模式 —— 带状态的折扣计算器（Callable Class）。
class TieredDiscountStrategy {
  const TieredDiscountStrategy({required this.threshold, required this.rate});

  final double threshold;
  final double rate;

  /// 实现 `call` 方法后，对象即可像函数 `double Function(double)` 一样被调用。
  double call(double originalPrice) {
    if (originalPrice >= threshold) {
      return originalPrice * rate;
    }
    return originalPrice;
  }
}

/// 示例 2：Clean Architecture 中的 UseCase —— 依赖仓储并封装单一业务用例。
abstract interface class CouponRepository {
  double? findCouponAmount(String code);
}

class InMemoryCouponRepository implements CouponRepository {
  const InMemoryCouponRepository();

  static const Map<String, double> _coupons = <String, double>{
    'VIP50': 50.0,
    'NEW20': 20.0,
  };

  @override
  double? findCouponAmount(String code) => _coupons[code];
}

class CalculateOrderPayableUseCase {
  const CalculateOrderPayableUseCase(this._couponRepository);

  final CouponRepository _couponRepository;

  double call({
    required double subtotal,
    String? couponCode,
    required double Function(double) discountStrategy,
  }) {
    final afterDiscount = discountStrategy(subtotal);
    final coupon = couponCode == null
        ? 0.0
        : (_couponRepository.findCouponAmount(couponCode) ?? 0.0);
    final payable = afterDiscount - coupon;
    return payable < 0 ? 0.0 : payable;
  }
}

/// 示例 3：作为高阶函数谓词传入 `where` 的可调用校验器。
class MinLengthFilter {
  const MinLengthFilter(this.minLength);

  final int minLength;

  bool call(String value) => value.trim().length >= minLength;
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runCallableClassDemo() {
  print('=== 07_language_features / callable_class.dart ===');

  // 1. 直接像函数一样调用策略对象
  const vipDiscount = TieredDiscountStrategy(threshold: 200.0, rate: 0.85);
  print('原价 300 折后: ¥${vipDiscount(300.0).toStringAsFixed(2)}');
  print('原价 150 折后: ¥${vipDiscount(150.0).toStringAsFixed(2)}');

  // 2. UseCase 调用：同时将 Callable Class（vipDiscount）直接作为函数参数传入！
  const calculatePayable = CalculateOrderPayableUseCase(
    InMemoryCouponRepository(),
  );
  final finalAmount = calculatePayable(
    subtotal: 300.0,
    couponCode: 'VIP50',
    discountStrategy: vipDiscount.call,
  );
  print('叠加 VIP50 优惠券后实付: ¥${finalAmount.toStringAsFixed(2)}');

  // 3. 无缝配合集合高阶函数 `where`（直接传入可调用实例）
  const tags = <String>['go', 'dart', 'flutter', '  ', 'java'];
  const filter = MinLengthFilter(4);
  final validTags = tags.where(filter.call).toList();
  print('长度 >= 4 的标签: $validTags');
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 在多职责 Service 类上滥用 `call()`：
//    如果一个类有增删改查 5 个方法，千万别把其中一个设为 `call()`，调用方根本猜不出 `service(x)` 在干嘛。
// 2) 与普通方法混用导致混淆：
//    在 `strict-casts: true` 下，如果需要把可调用对象传给泛型函数参数，显式写 `obj.call`
//    比依赖隐式 tear-off 更清晰，也避免泛型类型推断歧义。
// 3) 忘记 `call` 方法名区分大小写且必须精确拼写为 `call`，写错成 `Call` 不会触发可调用特性。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：实现一个 `RegexValidator` 可调用类，通过构造函数接收 `RegExp` 和错误提示，
//         调用 `validator(input)` 时返回 `String?`（合法返回 `null`，非法返回错误提示，贴合 Flutter 表单校验）。
// 练习 2：实现一个 `RetryPolicy` 可调用类，接收最大重试次数，调用 `policy(() => ...)` 执行闭包并统计尝试次数。
// 练习 3：将你常用的一个 Java `Comparator` 或 `Predicate` 改写为 Dart Callable Class，
//         并将其用于 `List.where` 或 `List.sort`。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - Clean Architecture + Riverpod/BLoC：每个业务动作抽象为 `GetOrdersUseCase`、`SubmitOrderUseCase`，
//   在 ViewModel / Notifier 中用 `final orders = await _getOrders(page: 1);` 调用，非常干净。
// - 表单校验器组合：将 `FormFieldValidator<String>` 封装为可配置的可调用对象（如 `RequiredValidator`、
//   `EmailValidator`），直接传给 `TextFormField(validator: EmailValidator('邮箱格式错误').call)`。
// - Riverpod 路由守卫或拦截器策略对象，利用可调用类同时拥有「依赖注入能力」与「函数调用简洁性」。

void main() {
  runCallableClassDemo();
}
