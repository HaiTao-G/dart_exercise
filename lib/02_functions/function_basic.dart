// ============================================================================
// 模块 02 - 函数：函数基础（一等公民、顶层函数 vs Java 静态方法、Tear-off 方法引用）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// 在 Dart 中，函数是真正的一等公民（First-class Citizens）：
// - 函数本身就是对象（类型为 `Function` 或更精确的函数签名类型，如 `int Function(int, int)`）。
// - 可以直接定义在文件顶层（Top-level Function），无需像 Java 那样硬塞进 `MathUtils` 类里。
// - 可以赋值给变量、作为参数传递、作为另一个函数的返回值、甚至放进 `List`/`Map` 中。
// - **Tear-off（方法引用 / 撕离）**：直接写函数名、实例方法名或构造函数名（不加 `()`）
//   即可拿到对应的函数对象，等价于 Java 8 的 `ClassName::methodName` / `ClassName::new`。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 不允许顶层函数，工具函数必须包在类里并写成 static
// public final class StringUtils {
//     private StringUtils() {}
//     public static String shout(String s) {
//         return s.toUpperCase() + "!";
//     }
// }
//
// // Java 函数必须依赖函数式接口（Function<T, R> / BiFunction 等）包装
// Function<String, String> formatter = StringUtils::shout;
// List<String> results = List.of("a", "b").stream()
//     .map(StringUtils::shout)
//     .toList();
// ```
//
// 【Dart 写法】
// ```dart
// // 直接定义顶层函数，文件本身就是命名空间（配合 import ... as utils）
// String shout(String s) => '${s.toUpperCase()}!';
//
// // 函数类型是原生结构化类型，不需要预先定义 @FunctionalInterface
// final String Function(String) formatter = shout;
// final List<String> results = ['a', 'b'].map(shout).toList();
// ```
//
// 【底层差异分析】
// - Java 的 Lambda / 方法引用是靠“单一抽象方法接口（SAM / `@FunctionalInterface`）”
//   在编译期通过 `invokedynamic` 桥接出来的名义类型（Nominal Type）：两个签名一模一样的
//   接口 `MyPredicate` 和 `Predicate<T>` 不能直接互相赋值。
// - Dart 的函数类型是**结构化类型（Structural Type）**：只要参数列表和返回类型匹配，
//   任意函数都能赋值，还可以用 `typedef` 起可读性极佳的别名（例如 `typedef VoidCallback = void Function();`）。
// - Dart 2.15+ 还支持**构造函数 Tear-off**：`User.new` 或 `User.fromJson`，极大简化集合映射。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 函数类型声明格式：`返回类型 Function(参数类型列表)`，例如：
//   `int Function(int a, int b)`（参数名 `a, b` 可选，写上更利于 IDE 提示与文档化）。
// - `typedef` 函数类型别名：
//   `typedef TextTransformer = String Function(String input);`
// - 四种 Tear-off 写法：
//   1) 顶层函数 Tear-off：`shout`
//   2) 静态方法 Tear-off：`int.parse`
//   3) 实例方法 Tear-off：`formatter.format`（自动绑定了 `this` 实例！）
//   4) 构造函数 Tear-off：`_Tag.new` 或 `_Tag.fromName`
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

typedef TextTransformer = String Function(String input);

/// 顶层函数：等价于 Java 的 static 工具方法，但无需包裹在空壳 Utils 类中。
String _shout(String text) => '${text.toUpperCase()}!';

/// 演示实例方法 Tear-off 的小工具类。
class _PrefixFormatter {
  final String prefix;
  const _PrefixFormatter(this.prefix);

  String format(String input) => '[$prefix] $input';
}

/// 演示构造函数 Tear-off（`.new` 与命名构造）。
class _Tag {
  final String label;
  const _Tag(this.label);

  factory _Tag.normalized(String raw) => _Tag(raw.trim().toLowerCase());

  @override
  String toString() => '_Tag($label)';
}

/// 演示一等公民函数、函数类型变量与四种 Tear-off。
void runFunctionBasicDemo() {
  print('=== 02_functions / function_basic.dart ===');

  // 1) 函数赋值给变量（结构化函数类型）
  final TextTransformer transformer = _shout;
  print('直接调用函数变量: ${transformer('hello dart')}');

  // 2) 顶层函数 Tear-off：直接传入 map，比 (s) => _shout(s) 更简洁
  const List<String> words = ['java', 'dart', 'flutter'];
  final List<String> shouted = words.map(_shout).toList();
  print('顶层函数 Tear-off: $shouted');

  // 3) 静态方法 Tear-off：int.parse
  const List<String> rawNumbers = ['10', '20', '30'];
  final List<int> numbers = rawNumbers.map(int.parse).toList();
  print('静态方法 Tear-off (int.parse): $numbers');

  // 4) 实例方法 Tear-off：自动捕获接收者实例
  const _PrefixFormatter logFormatter = _PrefixFormatter('INFO');
  final List<String> logs = ['启动成功', '加载完成'].map(logFormatter.format).toList();
  print('实例方法 Tear-off: $logs');

  // 5) 构造函数 Tear-off：_Tag.new 与命名构造 _Tag.normalized
  final List<_Tag> tags1 = ['UI', 'State'].map(_Tag.new).toList();
  final List<_Tag> tags2 = [
    '  Dart  ',
    ' FLUTTER ',
  ].map(_Tag.normalized).toList();
  print('构造函数 Tear-off (.new): $tags1');
  print('命名构造 Tear-off (.normalized): $tags2');

  // 6) 函数存入 Map 实现策略路由（免去 Java 大量策略接口样板代码）
  final Map<String, int Function(int, int)> calculators = {
    'add': (int a, int b) => a + b,
    'mul': (int a, int b) => a * b,
  };
  final int Function(int, int)? op = calculators['mul'];
  if (op != null) {
    print('策略表执行 mul(6, 7) = ${op(6, 7)}');
  }
}

void main() => runFunctionBasicDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：沿用 Java 习惯，把所有工具函数都写进 `abstract class StringUtils { static ... }`。
//   真相：Dart 官方 Effective Dart 明确建议“避免只包含静态成员的类”，优先使用顶层函数，
//   调用方如需命名空间隔离，使用 `import 'string_utils.dart' as str_utils;` 即可。
//
// 误区 2：把 `onPressed: handleClick` 错写成 `onPressed: handleClick()`。
//   真相：加了 `()` 会立刻执行函数并把返回值传给 `onPressed`！传递函数引用（Tear-off）
//   时绝不能加括号。
//
// 误区 3：写了冗余的匿名包装函数，如 `list.map((e) => int.parse(e))`。
//   真相：当参数完全透传时，直接用 Tear-off `list.map(int.parse)` 更简洁，且避免多余闭包分配
//   （也会满足 lint 规则 `unnecessary_lambdas`）。
//
// 误区 4：忽略 `always_declare_return_types` 或使用裸类型 `Function`。
//   真相：在严格模式下，裸 `Function` 会丧失参数数量和类型检查，应始终写明完整函数签名
//   如 `void Function(int)` 或定义 `typedef`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   定义一个 `typedef IntOperator = int Function(int a, int b);`，编写两个顶层函数
//   `add` 和 `subtract`，再写一个函数 `int compute(int x, int y, IntOperator op)`，
//   通过 Tear-off 传入并打印结果。
//
// 练习 2（理解题）：
//   定义一个 `User` 类，提供默认构造函数 `User(this.name)` 和命名构造函数
//   `User.fromUpperCase(String name)`。使用 `List<String>.map(...)` 分别结合
//   `User.new` 和 `User.fromUpperCase` 构造 `List<User>`，对比手写 Lambda 的差异。
//
// 练习 3（实战题）：
//   用 `Map<String, double Function(double)>` 实现一个单位换算分发器（支持 `'kmToMile'`、
//   `'cToF'`、`'kgToLb'`），输入换算键名和数值后安全执行并返回结果；对比在 Java 中
//   实现同等策略模式需要多少个类或接口。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - 事件回调 Tear-off：在 `StatefulWidget` 中常见 `ElevatedButton(onPressed: _handleSubmit, ...)`，
//   直接把实例方法 `_handleSubmit` 作为 Tear-off 传入，无需再套一层 `() => _handleSubmit()`。
// - JSON 列表反序列化：`rawList.map(OrderModel.fromJson).toList()` 是 Flutter 数据层
//   最优雅的命名构造 Tear-off 写法。
// - Flutter 内置了大量 `typedef`，如 `VoidCallback = void Function()`、
//   `ValueChanged<T> = void Function(T value)`、`WidgetBuilder = Widget Function(BuildContext)`。
