// ============================================================================
// 模块 02 - 函数：箭头函数（Arrow Functions `=>` 语法边界）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 的箭头函数语法 `=> expr;` 是 `{ return expr; }` 的简写形式（官方称 Expression Body）。
// 它不仅可以用于匿名函数/回调，还可以用于**顶层函数、类方法、getter、setter、运算符重载**！
// 但必须牢记它的核心语法边界：
// **`=>` 右侧只能是一个“单一表达式（Single Expression）”，不能是语句块（Statement）！**
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 的 -> 只能用于 Lambda（函数式接口），普通类方法不能用 ->
// Function<Integer, Integer> square = x -> x * x;
//
// // Java Lambda 的 -> 右侧既可以是单表达式，也可以跟花括号代码块 { ... }
// Consumer<String> logger = msg -> {
//     System.out.println("Log: " + msg);
//     saveToDisk(msg);
// };
// ```
//
// 【Dart 写法】
// ```dart
// // 1) Dart 的 => 可以直接用于具名函数、类方法、getter
// int square(int x) => x * x;
//
// // 2) Dart 的匿名函数如果有多条语句，不能写 () => { ... }，必须直接写 () { ... }！
// final void Function(String) logger = (String msg) {
//   print('Log: $msg');
//   print('Saved!');
// };
// ```
//
// 【底层差异分析】
// - **Java / JS 开发者最高频的语法踩坑**：
//   在 Java 或 JavaScript 中，`() -> { doA(); doB(); }` 或 `() => { doA(); doB(); }`
//   表示一个包含多条语句的函数体。
//   但在 Dart 中，花括号 `{ ... }` 出现在 `=>` 右侧时会被解析为 **Set 或 Map 字面量**！
//   例如：`var f = () => { print('hi') };` 实际上定义了一个“返回 `Set<void>` 的函数”！
//   因此，Dart 中多语句匿名函数**不写 `=>`**，直接写 `(params) { stmt1; stmt2; }`。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 允许出现在 `=>` 右侧的常见表达式：
//   * 算术、逻辑、字符串插值、函数调用：`=> a + b;`
//   * 三元条件表达式：`=> isVip ? price * 0.8 : price;`
//   * 空值合并表达式：`=> nickname ?? '访客';`
//   * Dart 3 `switch` 表达式：`=> switch (code) { 200 => 'OK', _ => 'ERR' };`
//   * `throw` 表达式：`=> throw UnimplementedError();`
//   * 集合字面量（含集合 `if`/`for`）：`=> [if (showHeader) 'Header', ...items];`
// - **禁止**出现在 `=>` 右侧的语句（Statement）：
//   * `if (...) { ... }` 语句、`for (...) { ... }` 语句、`while`、`try/catch`、`return`。
//   * 需要这些语句时，改用常规花括号函数体 `{ ... }`。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

class _Rectangle {
  final double width;
  final double height;

  const _Rectangle(this.width, this.height);

  // getter 使用箭头语法：极其简洁
  double get area => width * height;
  double get perimeter => 2 * (width + height);
  bool get isSquare => width == height;

  // 方法与 toString 使用箭头语法
  _Rectangle scale(double factor) =>
      _Rectangle(width * factor, height * factor);

  @override
  String toString() => '_Rectangle(${width}x$height, area=$area)';
}

/// 顶层函数结合 Dart 3 switch 表达式 + 箭头语法。
String _formatTempLevel(int celsius) => switch (celsius) {
  <= 0 => '冰点以下 ($celsius°C)',
  < 20 => '凉爽 ($celsius°C)',
  < 30 => '舒适 ($celsius°C)',
  _ => '炎热 ($celsius°C)',
};

/// 演示箭头函数在顶层函数、类方法、getter、集合回调中的用法与语法边界。
void runArrowFunctionsDemo() {
  print('=== 02_functions / arrow_functions.dart ===');

  // 1) 类方法与 getter 箭头语法
  const _Rectangle rect = _Rectangle(4, 6);
  print('原始矩形: $rect, 周长=${rect.perimeter}, 是否正方形=${rect.isSquare}');
  print('放大 2 倍: ${rect.scale(2)}');

  // 2) 箭头函数配合 switch 表达式
  print(_formatTempLevel(-5));
  print(_formatTempLevel(24));
  print(_formatTempLevel(35));

  // 3) 集合操作中的单表达式匿名箭头函数
  const List<int> nums = [1, 2, 3, 4, 5];
  final List<int> squaredEvens = nums
      .where((int n) => n.isEven)
      .map((int n) => n * n)
      .toList();
  print('偶数的平方: $squaredEvens');

  // 4) 多语句匿名函数：正确写法是不加 `=>`，直接用 `{ ... }`
  final List<String> logs = nums.map((int n) {
    final String tag = n.isEven ? '偶' : '奇';
    return '$n($tag)';
  }).toList();
  print('多语句匿名函数收集结果: $logs');
}

void main() => runArrowFunctionsDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：受 Java/JS 影响，写出 `onPressed: () => { doSomething(); }`。
//   真相：这是 Dart 初学者第一大坑！`=> { ... }` 会把 `{ ... }` 当作 Set/Map 字面量，
//   加了分号直接语法错误，不加分号会莫名其妙返回一个 `Set`。
//   正确写法：单表达式用 `() => doSomething()`，多语句用 `() { doA(); doB(); }`。
//
// 误区 2：试图在 `=>` 后面写 `if (a) return 1; else return 2;`。
//   真相：`if` 是语句不是表达式。在箭头函数中做分支请使用三元表达式 `a ? 1 : 2` 或
//   Dart 3 `switch` 表达式，或者直接改回 `{ ... }` 函数体。
//
// 误区 3：给 `void` 返回类型的箭头函数传了有返回值的表达式感到困惑。
//   真相：`void log(String s) => print(s);` 甚至 `void addItem(List<int> l) => l.add(1);`
//   都是完全合法的，Dart 允许 `void` 箭头函数忽略右侧表达式的返回值。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   定义一个 `Circle` 类（字段 `final double radius`），全部使用箭头函数实现：
//   `area` getter、`circumference` getter、`scale(double factor)` 方法和 `toString()`。
//
// 练习 2（理解题）：
//   判断以下 4 段代码哪些合法、哪些会编译报错，并说明原因：
//   a) `int maxOf(int a, int b) => a >= b ? a : b;`
//   b) `int maxOf(int a, int b) => { if (a >= b) return a; return b; };`
//   c) `Map<String, int> makeMap() => {'a': 1};`
//   d) `void fail() => throw StateError('boom');`
//
// 练习 3（实战题）：
//   用箭头函数结合 Dart 3 `switch` 表达式，写一个函数将 HTTP 方法名（`'GET'`、`'POST'`、
//   `'PUT'`、`'DELETE'`）映射为是否幂等（`bool`），要求全函数不超过 8 行代码。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - `void main() => runApp(const MyApp());`：几乎每个 Flutter 项目的入口第一行。
// - 简洁的 `build` 方法与事件回调：
//   * `onPressed: () => setState(() => _counter++)`
//   * `itemBuilder: (context, index) => ListTile(title: Text(items[index]))`
//   * `Widget build(BuildContext context) => Scaffold(...);`
// - 记住“单表达式用 `=>`，多语句直接 `() { ... }`”能避免写 Flutter 回调时 90% 的语法报错。
