// ============================================================================
// 05_advanced / exception_handling.dart
// 主题：异常处理：`Exception` vs `Error`、无受检异常、`on/catch`、`rethrow`
// ============================================================================
//
// 【1. 知识点说明】
// Dart 的异常处理机制与 Java 语法相似，但在设计哲学上有两大关键差异：
//   1) **无受检异常（No Checked Exceptions）**：Dart 中所有异常都是非受检的（Unchecked），
//      方法签名上**没有 `throws` 关键字**，编译器不会强制你 `try/catch` 任何异常。
//   2) **`Exception` vs `Error` 语义严格区分**：
//      - `Exception`：可预期的运行时业务/环境异常（如网络超时、格式错误、余额不足），应当被捕获并恢复。
//      - `Error`：程序本身的逻辑 Bug（如 `RangeError`、`ArgumentError`、`StateError`、`TypeError`），
//        通常不应该被吞掉恢复，而应尽快暴露并修复代码缺陷。
//   3) Dart 允许 `throw` 任意非空对象（甚至 `throw 'oops'`），但生产代码强烈建议只抛出实现 `Exception` 或 `Error` 的类。
//
// 【2. Java 对照】
// ┌────────────────────────────────────┬──────────────────────────────────────┐
// │ Java                               │ Dart                                 │
// ├────────────────────────────────────┼──────────────────────────────────────┤
// │ 受检异常（`throws IOException`）    │ 无受检异常（无 `throws` 声明）        │
// │ `catch (IOException e)`            │ `on IOException catch (e, stackTrace)`│
// │ 仅按类型捕获：`catch (IOException _)`│ `on FormatException { ... }`（无需变量）│
// │ `throw e;`（保留原栈）              │ `rethrow;`（专门保留原始堆栈的语句）  │
// │ `finally { ... }`                  │ `finally { ... }`（语义完全一致）     │
// └────────────────────────────────────┴──────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) `on Type` 与 `catch (e, stackTrace)` 分离：
//    - 只需要按类型匹配、不关心异常对象：`on FormatException { ... }`
//    - 需要异常对象与堆栈：`on ApiException catch (e, st) { ... }`
//    - 兜底捕获任意类型：`catch (e, st) { ... }`（不写 `on` 时会连 `Error` 也一起捕获，需谨慎！）
// 2) `rethrow` vs `throw e`：
//    - `rethrow;` 会**完整保留最初抛出点的原始调用栈（StackTrace）**；
//    - `throw e;` 会重置调用栈起点为当前 `catch` 块，丢失根因定位信息！
// 3) 自定义异常：
//    直接 `implements Exception`（Dart 的 `Exception` 是接口风格的抽象类，习惯用 `implements`）。

class _InsufficientBalanceException implements Exception {
  const _InsufficientBalanceException({
    required this.requiredAmount,
    required this.availableAmount,
  });

  final double requiredAmount;
  final double availableAmount;

  @override
  String toString() =>
      '_InsufficientBalanceException(需支付=$requiredAmount, 当前余额=$availableAmount)';
}

/// 模拟扣款服务：抛出自定义 Exception 或参数 Error
void _withdraw({required double balance, required double amount}) {
  if (amount <= 0) {
    // 非法调用参数属于程序缺陷 -> 抛出 Error
    throw ArgumentError.value(amount, 'amount', '扣款金额必须大于 0');
  }
  if (amount > balance) {
    // 余额不足属于可预期业务异常 -> 抛出 Exception
    throw _InsufficientBalanceException(
      requiredAmount: amount,
      availableAmount: balance,
    );
  }
}

/// 演示在中间层记录日志后使用 rethrow 保留原始堆栈
void _processOrderPayment(double balance, double amount) {
  try {
    _withdraw(balance: balance, amount: amount);
  } on _InsufficientBalanceException catch (e) {
    print('   [中间层日志] 扣款失败，准备原样 rethrow：$e');
    rethrow; // 保留 _withdraw 的原始调用栈
  }
}

/// 【4. 完整运行示例】
void runExceptionHandlingDemo() {
  print('=== 05_advanced / exception_handling.dart ===\n');

  // 1. on Type catch (e, stackTrace) + finally
  print('1. 捕获自定义 Exception 与 finally 清理：');
  try {
    _processOrderPayment(100.0, 250.0);
  } on _InsufficientBalanceException catch (e, stackTrace) {
    print('   [调用方捕获] 业务提示：余额不足（差额 ${e.requiredAmount - e.availableAmount}）');
    final String firstFrame = stackTrace.toString().split('\n').first.trim();
    print('   [原始堆栈首行] $firstFrame');
  } finally {
    print('   [finally] 释放支付锁与审计资源');
  }

  // 2. 仅用 on Type（不绑定异常变量）
  print('\n2. 仅使用 on FormatException：');
  try {
    int.parse('not_a_number');
  } on FormatException {
    print('   解析数字失败，已回退默认值 0');
  }

  // 3. Exception vs Error 区分演示
  print('\n3. 区分程序 Bug（ArgumentError）：');
  try {
    _withdraw(balance: 100.0, amount: -50.0);
  } on ArgumentError catch (e) {
    print('   捕获到参数错误（开发阶段应尽早修复调用方）：$e');
  }
}

void main() => runExceptionHandlingDemo();

// 【5. 容易犯错的地方】
// 1) 习惯性写 `catch (e)` 把 `Error`（如 `RangeError`、`TypeError`）也吞掉：
//    在生产环境中，应当优先用 `on Exception catch (e, st)` 只捕获业务异常，
//    或者在全局统一拦截未捕获的 `Error` 并上报 Crash 监控平台（如 Sentry / Crashlytics）。
// 2) 在 `catch` 块里写 `throw e;` 而不是 `rethrow;`：
//    `throw e;` 会破坏原始 `StackTrace`，导致线上排障时看不到真正报错的行号。
// 3) `try/catch` 捕获不到“未 `await` 的异步异常”：
//    如果函数返回 `Future` 而你没有 `await` 它，同步 `try/catch` 会直接跳过并导致未处理异步异常崩溃
//    （详见 `06_async/future_error.dart`）。
//
// 【6. 动手练习（不含答案）】
// 1) 自定义一个 `NetworkException implements Exception`（包含 `statusCode` 与 `message`），
//    编写函数模拟返回 404 和 500 两种异常，并用 `on NetworkException catch (e, st)` 分类处理。
// 2) 编写两层调用 `outer() -> inner()`，`inner()` 抛出 `FormatException`，
//    分别测试 `outer()` 中使用 `rethrow` 与 `throw e` 时打印出来的 `stackTrace` 第一行有何不同。
// 3) 编写一个安全的 JSON 整型读取函数 `int readIntField(Map<String, Object?> map, String key)`，
//    当 key 缺失或类型不对时抛出自定义 `SchemaException`，并在调用处使用 `try / on / finally`。
//
// 【7. Flutter 应用场景】
// - **全局异常兜底**：Flutter 中用 `FlutterError.onError` 捕获框架渲染期异常，
//   用 `PlatformDispatcher.instance.onError` 捕获未处理的异步异常并上报监控。
// - **网络层统一错误转换**：在 Dio / Http 客户端拦截器中将底层 `SocketException`、`TimeoutException`
//   转换为领域层的 `sealed class AppException`，供 UI 层友好提示用户。
