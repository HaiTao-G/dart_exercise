// ============================================================================
// 模块 01 - 基础语法：流程控制（if/else、for-in、while、Dart 3 switch 表达式、assert）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 的基础流程控制（`if/else`、`for`、`for-in`、`while`、`do-while`、`break`、`continue`）
// 与 Java 高度相似，但 Dart 3 对 `switch` 进行了脱胎换骨的升级：
// 1) `switch` 语句的非空 `case` 默认**不需要写 `break`**，不会意外穿透（fall-through）！
// 2) 新增 **`switch` 表达式**（类似 Java 14+ 的 `switch` expression），直接返回值且支持穷尽性检查。
// 3) `switch` 原生支持模式匹配（常量、关系运算符 `>= 90`、逻辑组合 `||`、`when` 守卫条件）。
// 4) `assert(condition, message)`：仅在开发/调试模式生效的断言，生产（release）编译时完全移除。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // 传统 switch 忘记 break 会穿透导致严重 bug；Java 14+ 才引入箭头 switch 表达式
// String label = switch (statusCode) {
//     case 200, 201 -> "Success";
//     case 404 -> "Not Found";
//     default -> "Unknown";
// };
//
// // Java 增强 for 循环用冒号
// for (String item : items) {
//     System.out.println(item);
// }
// ```
//
// 【Dart 写法】
// ```dart
// // Dart 3 switch 表达式：支持关系模式、逻辑组合与 when 守卫
// final String label = switch (statusCode) {
//   200 || 201 => 'Success',
//   >= 400 && < 500 => 'Client Error ($statusCode)',
//   >= 500 => 'Server Error ($statusCode)',
//   _ => 'Other ($statusCode)',
// };
//
// // Dart for-in 循环用 in 关键字
// for (final String item in items) {
//   print(item);
// }
// ```
//
// 【底层差异分析】
// - `switch` 穷尽性检查（Exhaustiveness Checking）：
//   在 Dart 3 中，如果对 `enum` 或 `sealed class` 使用 `switch` 表达式（或全覆盖的 `switch` 语句），
//   当你未来新增了一个枚举值或子类时，编译器会在所有未处理该分支的 `switch` 处直接报错！
//   这比 Java 里写一个 `default: throw ...` 默默掩盖遗漏要安全得多。
// - `assert` 的启用方式：
//   * 命令行运行 Dart：`dart run --enable-asserts file.dart` 才会执行断言。
//   * Flutter 调试模式（`flutter run` / debug mode）默认开启 `assert`，发布包（release mode）自动剔除。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - `switch` 语句（Dart 3）：
//   * 非空 `case` 执行完自动退出，无需 `break`。
//   * 空 `case` 依然会自然落入下一个 `case`（等价于共享同一处理逻辑）。
// - `switch` 表达式：
//   * 使用 `=>` 分隔模式与结果表达式，各分支用逗号 `,` 分隔，通配符是 `_`（而不是 `default`）。
// - `when` 守卫子句：可以在模式后面追加额外的布尔条件，例如 `case int n when n.isEven => ...`。
// - `if-case` 语句：Dart 3 新增，可对单个模式做匹配和解构。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

enum _OrderStatus { pending, paid, shipped, completed, cancelled }

/// 使用 Dart 3 switch 表达式对枚举进行穷尽匹配（无需 `_` 默认分支）。
String _describeOrderStatus(_OrderStatus status) => switch (status) {
  _OrderStatus.pending => '待支付',
  _OrderStatus.paid => '已支付，等待发货',
  _OrderStatus.shipped => '运输中',
  _OrderStatus.completed => '已完成',
  _OrderStatus.cancelled => '已取消',
};

/// 使用关系模式与逻辑模式分类 HTTP 状态码。
String _classifyHttpStatus(int code) => switch (code) {
  >= 200 && < 300 => '2xx 成功 ($code)',
  301 || 302 || 304 => '3xx 重定向/缓存 ($code)',
  >= 400 && < 500 => '4xx 客户端错误 ($code)',
  >= 500 && < 600 => '5xx 服务端错误 ($code)',
  _ => '其他状态码 ($code)',
};

/// 演示 Dart 3 switch 语句免 break 与 `when` 守卫条件。
String _evaluateDiscount(int amount, {required bool isVip}) {
  switch (amount) {
    case >= 500 when isVip:
      return 'VIP 满 500 享 8 折';
    case >= 500:
      return '普通满 500 享 9 折';
    case >= 200:
      return '满 200 减 20';
    default:
      return '无满减优惠';
  }
}

/// 演示 Dart 3 流程控制：循环、switch 语句与表达式、assert。
void runControlFlowDemo() {
  print('=== 01_basic / control_flow.dart ===');

  // 1) if / else if / else 与 assert
  const int retryLimit = 3;
  assert(retryLimit > 0, 'retryLimit 必须大于 0');

  // 2) for-in 遍历与传统索引 for 循环
  const List<String> steps = ['拉取配置', '校验登录', '渲染首页'];
  for (final String step in steps) {
    print('  执行步骤: $step');
  }

  // 3) while 循环示例（指数退避模拟）
  int attempt = 1;
  int delayMs = 100;
  while (attempt <= retryLimit) {
    print('  第 $attempt 次尝试，退避等待 ${delayMs}ms');
    delayMs *= 2;
    attempt++;
  }

  // 4) Dart 3 switch 表达式：枚举穷尽检查
  for (final _OrderStatus status in _OrderStatus.values) {
    print('  状态 ${status.name} -> ${_describeOrderStatus(status)}');
  }

  // 5) Dart 3 switch 表达式：关系模式
  for (final int code in [200, 302, 404, 503, 999]) {
    print('  HTTP ${_classifyHttpStatus(code)}');
  }

  // 6) Dart 3 switch 语句免 break + when 守卫
  print('  折扣评估(600, VIP): ${_evaluateDiscount(600, isVip: true)}');
  print('  折扣评估(600, 普通): ${_evaluateDiscount(600, isVip: false)}');
  print('  折扣评估(250, 普通): ${_evaluateDiscount(250, isVip: false)}');
}

void main() => runControlFlowDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在 `switch` 表达式里写 `default => ...`。
//   真相：`switch` 语句里用 `default:`，而 `switch` 表达式里通配符必须是 `_ => ...`。
//
// 误区 2：在 `switch` 表达式中习惯性加 `_` 兜底一个 `enum`。
//   真相：如果加了 `_`，当你给 `enum` 新增成员时编译器就不会提醒你漏处理分支了！
//   对于 `enum` 和 `sealed class`，尽量枚举全部分支，充分利用编译器的穷尽性检查。
//
// 误区 3：把有副作用的业务校验写进 `assert(...)`。
//   真相：生产环境（release）构建会彻底移除 `assert` 及其内部表达式！
//   `assert` 只用于开发期捕获程序员的契约违背，真实业务参数校验必须用 `if (...) throw ArgumentError(...)`。
//
// 误区 4：在 `for-in` 循环体里直接删除当前遍历的集合元素。
//   真相：与 Java 的 `ConcurrentModificationError` 一样，Dart 会抛出 `ConcurrentModificationError`。
//   应使用 `removeWhere(...)` 或遍历副本。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   使用 Dart 3 的 `switch` 表达式编写函数 `String gradeOf(int score)`：
//   90~100 返回 `'A'`，80~89 返回 `'B'`，70~79 返回 `'C'`，60~69 返回 `'D'`，
//   0~59 返回 `'F'`，其余范围返回 `'无效分数'`。
//
// 练习 2（理解题）：
//   定义一个枚举 `enum NetworkState { idle, loading, success, error }`，
//   使用 `switch` 表达式映射为中文提示文案，然后尝试新增一个枚举值 `offline`，
//   观察 `dart analyze` 给出的穷尽性报错提示。
//
// 练习 3（实战题）：
//   编写一个带 `when` 守卫的 `switch` 函数，根据 `(int weightKg, bool isExpress)`
//   计算快递运费规则（例如：加急且超重、普通超重、首重以内等），并添加 `assert(weightKg > 0)`
//   验证输入契约。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - 状态驱动 UI 渲染：在 `build()` 方法中用 Dart 3 `switch` 表达式直接返回 Widget：
//   ```dart
//   return switch (viewState) {
//     LoadingState() => const CircularProgressIndicator(),
//     ErrorState(:final message) => ErrorView(message: message),
//     DataState(:final items) => ListView.builder(...),
//   };
//   ```
// - Widget 构造契约校验：Flutter 源码中随处可见
//   `assert(color == null || decoration == null, 'Cannot provide both a color and a decoration')`，
//   在开发阶段立即暴露错误用法，同时零开销不影响线上包体和性能。
