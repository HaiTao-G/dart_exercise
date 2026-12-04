/// 工程实战：可测试架构设计、隐式接口 Stub 注入与 `package:test` 单元测试对照
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// Dart 官方测试框架是 `package:test`（已在 `pubspec.yaml` 的 `dev_dependencies` 中声明）：
// - 组织结构：`group('模块名', () { setUp(() {}); tearDown(() {}); test('用例名', () {}); });`
// - 断言方式：`expect(actual, equals(expected))`、`throwsA(isA<StateError>())`、`completion(...)` 等。
// - 高可测试性的关键在于「依赖倒置」：纯业务 Service 只依赖接口（`abstract interface class`）
//   或通过构造函数注入时钟/仓储，测试时直接传入轻量级 Stub / Fake 对象，无需重型反射 Mock 框架！

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java (JUnit 5 + Mockito)                     | Dart (`package:test` + Stub / mocktail)       |
// |------------|----------------------------------------------|-----------------------------------------------|
// | 测试分组   | `@Nested class ...`                          | `group('描述', () { ... })`                   |
// | 测试用例   | `@Test void shouldCalculate() {}`            | `test('描述', () { ... })`                    |
// | 前置/清理  | `@BeforeEach` / `@AfterEach`                 | `setUp(() {})` / `tearDown(() {})`            |
// | 断言       | `assertEquals(exp, act)` / `assertThrows`    | `expect(act, exp)` / `throwsA(isA<E>())`      |
// | Mock/Stub  | Mockito（运行时字节码生成）                  | 隐式接口手写 Fake/Stub，或 `mocktail`/`mockito`|
//
// 资深 Java 开发者会非常喜欢 Dart 的「隐式接口（Implicit Interface）」特性：
// 在 Dart 中，每个类都隐式定义了一个同名接口，你可以直接 `class FakeGateway implements PaymentGateway`
// 快速写出零依赖、编译期类型安全的测试替身（Fake / Stub），比反射 Mock 更稳定、运行更快！

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) 真实单元测试文件放在项目根目录的 `test/` 下，以 `*_test.dart` 结尾，运行命令：
//    `dart test`
// 2) 本文件位于 `lib/08_practical/`，演示「如何设计可测试的纯业务 Service + Stub 替身」，
//    并提供一个轻量级自检断言演示，方便在 `dart run` 控制台直接运行观察。
// 3) 真实 `test/xxx_test.dart` 中的标准写法示例（供对照）：
//    ```dart
//    import 'package:test/test.dart';
//    void main() {
//      group('CheckoutService', () {
//        late StubInventoryGateway inventory;
//        late CheckoutService service;
//        setUp(() {
//          inventory = StubInventoryGateway({'SKU-1': 5});
//          service = CheckoutService(inventory: inventory, now: () => DateTime.utc(2026, 12, 4));
//        });
//        test('库存充足时下单成功', () {
//          final receipt = service.checkout(sku: 'SKU-1', quantity: 2, unitPrice: 50.0);
//          expect(receipt.totalAmount, equals(100.0));
//        });
//        test('库存不足时抛出 StateError', () {
//          expect(() => service.checkout(sku: 'SKU-1', quantity: 10, unitPrice: 50.0), throwsStateError);
//        });
//      });
//    }
//    ```

/// 外部库存网关接口（被测 Service 仅依赖此抽象）。
abstract interface class InventoryGateway {
  int getAvailableStock(String sku);
  void deductStock(String sku, int quantity);
}

/// 订单回执值对象。
class CheckoutReceipt {
  const CheckoutReceipt({
    required this.sku,
    required this.quantity,
    required this.totalAmount,
    required this.issuedAt,
  });

  final String sku;
  final int quantity;
  final double totalAmount;
  final DateTime issuedAt;

  @override
  String toString() =>
      'CheckoutReceipt(sku=$sku, qty=$quantity, total=¥${totalAmount.toStringAsFixed(2)}, at=${issuedAt.toIso8601String()})';
}

/// 被测纯业务 Service：通过构造函数注入 `InventoryGateway` 与时钟函数 `now`（消灭不可控的 `DateTime.now()`）。
class CheckoutService {
  CheckoutService({required this.inventory, DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final InventoryGateway inventory;
  final DateTime Function() _now;

  CheckoutReceipt checkout({
    required String sku,
    required int quantity,
    required double unitPrice,
  }) {
    if (quantity <= 0) {
      throw ArgumentError.value(quantity, 'quantity', '购买数量必须大于 0');
    }
    final available = inventory.getAvailableStock(sku);
    if (available < quantity) {
      throw StateError('SKU[$sku] 库存不足：需要 $quantity，剩余 $available');
    }

    inventory.deductStock(sku, quantity);
    return CheckoutReceipt(
      sku: sku,
      quantity: quantity,
      totalAmount: unitPrice * quantity,
      issuedAt: _now(),
    );
  }
}

/// 测试替身（Stub/Fake）：直接实现 `InventoryGateway` 接口，完全脱离数据库与网络。
class StubInventoryGateway implements InventoryGateway {
  StubInventoryGateway(Map<String, int> initialStock)
    : _stock = Map<String, int>.of(initialStock);

  final Map<String, int> _stock;

  @override
  int getAvailableStock(String sku) => _stock[sku] ?? 0;

  @override
  void deductStock(String sku, int quantity) {
    _stock[sku] = getAvailableStock(sku) - quantity;
  }
}

/// 仅用于控制台演示的极简断言辅助函数（真实测试请使用 `package:test` 的 `expect`）。
void _demoAssert(bool condition, String caseName) {
  if (!condition) {
    throw AssertionError('测试失败: $caseName');
  }
  print('[PASS] $caseName');
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runUnitTestDemo() {
  print('=== 08_practical / unit_test_demo.dart ===');

  // 固定测试时钟，确保时间相关断言 100% 确定性通过
  final fixedClock = DateTime.utc(2026, 12, 4, 10, 0, 0);
  final stubInventory = StubInventoryGateway(<String, int>{'SKU-DART': 3});
  final service = CheckoutService(
    inventory: stubInventory,
    now: () => fixedClock,
  );

  // 用例 1：正常下单并扣减库存
  final receipt = service.checkout(
    sku: 'SKU-DART',
    quantity: 2,
    unitPrice: 99.5,
  );
  _demoAssert(receipt.totalAmount == 199.0, '库存充足时金额计算正确');
  _demoAssert(receipt.issuedAt == fixedClock, '注入固定时钟后时间断言稳定');
  _demoAssert(stubInventory.getAvailableStock('SKU-DART') == 1, '下单后库存正确扣减为 1');
  print('生成回执: $receipt');

  // 用例 2：库存不足时抛出 StateError
  var threwStateError = false;
  try {
    service.checkout(sku: 'SKU-DART', quantity: 5, unitPrice: 99.5);
  } on StateError catch (e) {
    threwStateError = true;
    print('预期异常捕获: $e');
  }
  _demoAssert(threwStateError, '库存不足时抛出 StateError');
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 在业务逻辑内部直接写死 `DateTime.now()`、`Random()` 或静态单例 `HttpClient.instance`：
//    这会导致单元测试难以复现、偶发失败（Flaky Test）；应通过构造函数参数注入依赖。
// 2) 异步测试忘记 `await` 或返回 `Future`：
//    在 `package:test` 中，如果 `test('...', () { someAsync(); })` 忘了 `async`/`await`，
//    用例会在异步断言执行前就提前显示绿灯通过！
// 3) 把测试代码放进 `lib/` 目录并依赖 `package:test`：
//    `package:test` 属于 `dev_dependencies`，正式 `lib/` 代码不应导入它，测试应放在 `test/` 目录。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：在项目的 `test/` 目录下新建 `checkout_service_test.dart`，用 `package:test` 的
//         `group`、`setUp`、`test`、`expect` 完整覆盖正常下单、数量 <= 0、库存不足 3 个场景，
//         并运行 `dart test` 验证通过。
// 练习 2：为 `CheckoutService` 增加一个 `DiscountCalculator` 接口依赖（如满 200 减 30），
//         编写对应的 Stub 验证折扣边界条件（199.99 vs 200.00）。
// 练习 3：写一个异步方法 `Future<CheckoutReceipt> checkoutAsync(...)`，在 `package:test` 中
//         练习使用 `expect(() => service.checkoutAsync(...), throwsA(isA<StateError>()))` 断言异步异常。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - Flutter 测试金字塔最底层（也是执行最快、占比最高的一层）就是纯 Dart 单元测试：
//   Model 解析、Repository 缓存策略、UseCase 业务规则、ViewModel/Notifier 状态流转全部用 `package:test` 跑毫秒级单测。
// - 上层 Widget 测试（`flutter_test` 的 `testWidgets`）和集成测试（`integration_test`）
//   同样复用 `group` / `setUp` / `expect` 这套完全一致的语法体系！

void main() {
  runUnitTestDemo();
}
