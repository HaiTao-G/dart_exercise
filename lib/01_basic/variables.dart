// ============================================================================
// 模块 01 - 基础语法：变量声明（var / final / const / late / 显式类型）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 是一门静态强类型语言（支持健全的空安全与类型推断）。声明变量常见有五种方式：
// - 显式类型声明：`String name = 'Dart';`
// - 类型推断 `var`：编译期根据初始值锁定静态类型，后续不可更改为其他类型。
// - 运行时常量 `final`：只能赋值一次，值可以在运行时确定（如方法返回值、当前时间）。
// - 编译时常量 `const`：必须在编译期就完全确定，并且是深度不可变（deeply immutable）
//   且 canonicalized（相同值的 const 实例在内存中共享同一份对象）。
// - 延迟初始化 `late`：向编译器承诺“非空变量在使用前一定会被初始化”，也可用于懒加载。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 10+ 的 var 仅限局部变量，且必须初始化
// var count = 10;
//
// // Java 的 final 表示“引用不可变”，但集合/对象内部依然可变
// final List<String> tags = new ArrayList<>();
// tags.add("java"); // 合法
//
// // Java 的编译期常量通常是 static final + 基本类型/String，无法修饰任意对象实例
// public static final int MAX_RETRY = 3;
// // Java 中没有与 Dart const 构造等价的“深度不可变 + 编译期规范化对象”机制
// final Date now = new Date();
// ```
//
// 【Dart 写法】
// ```dart
// var count = 10; // 推断为 int，不仅限于局部变量（虽然公开 API 推荐显式类型）
//
// final List<String> tags = ['dart'];
// tags.add('flutter'); // 合法：final 保证引用不变，列表本身仍可变
//
// const int maxRetry = 3;
// const List<String> fixedTags = ['dart', 'flutter'];
// // fixedTags.add('web'); // 运行时抛 UnsupportedError：const 集合深度不可变
//
// final DateTime now = DateTime.now(); // 合法：运行时确定
// // const DateTime badNow = DateTime.now(); // 编译错误：不是编译期常量
// ```
//
// 【底层差异分析】
// - `var` 并非 JavaScript 的弱类型或 `dynamic`：如果 `var x = 1;`，`x` 的静态类型
//   被锁定为 `int`，再写 `x = 'a'` 会直接编译失败。只有“只声明不初始化的 `var y;`”
//   才会被推断为 `dynamic`（在 `strict-inference` 下应尽量避免）。
// - Java 的 `final` ≈ Dart 的 `final`；而 Dart 的 `const` 比 Java 的 `static final`
//   更强大：它不仅修饰变量，还可以修饰字面量、构造函数与对象图，实现编译期常量折叠
//   和内存对象复用（canonicalization）。
// - 顶级变量与类静态字段在 Dart 中默认是“懒加载”的（首次被读取时才执行初始化表达式），
//   不需要像 Java 那样手写静态内部类 Holder 来实现懒汉单例。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - `final` vs `const` 核心口诀：
//   * 编译期就能算出来、且希望对象彻底不可变并复用内存 -> 用 `const`。
//   * 运行期才能拿到（如网络响应、用户输入、`DateTime.now()`）但只赋值一次 -> 用 `final`。
// - `const` 具有传递性：
//   * `const list = [1, 2, 3];` 中，`[1, 2, 3]` 自动成为编译期常量列表。
//   * `final list = const [1, 2, 3];` 表示变量本身是 `final`，但其引用的列表是 `const`。
// - `late` 的两种典型用法：
//   1) 非空字段延迟赋值（类似依赖注入或 `initState` 中初始化）。
//   2) `late final x = expensiveCompute();` 实现局部或实例字段的惰性求值，首次访问才计算。
// - 私有变量约定：Dart 没有 `private` / `protected` 关键字，标识符以下划线 `_` 开头
//   即表示“库级私有”（library-private，对同一 `.dart` 文件及 `part` 可见）。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示编译期常量构造的不可变配置对象。
class _AppConfig {
  final String env;
  final int timeoutSeconds;

  const _AppConfig({required this.env, required this.timeoutSeconds});

  @override
  String toString() => '_AppConfig(env: $env, timeoutSeconds: $timeoutSeconds)';
}

/// 顶层常量（等价于 Java 常量类中的 public static final 字段）。
const int defaultPageSize = 20;

/// 顶层变量默认懒加载：只有在第一次读取时才会调用初始化函数。
final String _lazyBanner = _buildBanner();

String _buildBanner() {
  print('  [懒加载触发] 正在初始化顶层变量 _lazyBanner');
  return 'Dart 3.x Variables Demo';
}

/// 模拟高开销计算，用于演示 `late final` 的惰性求值。
String _computeHeavyToken() {
  print('  [late final 触发] 正在计算 heavyToken...');
  return 'TOKEN-${DateTime.now().millisecondsSinceEpoch}';
}

/// 演示 Dart 变量声明：`var`、`final`、`const`、`late` 与对象规范化。
void runVariablesDemo() {
  print('=== 01_basic / variables.dart ===');

  // 1) 显式类型与 var 类型推断
  String language = 'Dart';
  var version = 3.14; // 编译期推断为 double
  print('语言: $language, 版本: $version (runtimeType=${version.runtimeType})');

  // 2) final：引用不可变，但指向的可变集合内容可修改
  final List<String> frameworks = ['Flutter'];
  frameworks.add('Dart Frog');
  final DateTime startedAt = DateTime.now();
  print('final 可变列表: $frameworks, 运行时常量 startedAt: $startedAt');

  // 3) const：编译期常量、深度不可变与 canonicalization（内存复用）
  const _AppConfig configA = _AppConfig(env: 'prod', timeoutSeconds: 15);
  const _AppConfig configB = _AppConfig(env: 'prod', timeoutSeconds: 15);
  print('configA: $configA');
  print('identical(configA, configB) = ${identical(configA, configB)}'); // true

  const List<int> constNumbers = [1, 2, 3];
  print('constNumbers = $constNumbers, defaultPageSize = $defaultPageSize');

  // 4) late final 懒加载演示
  late final String heavyToken = _computeHeavyToken();
  print('声明了 late final heavyToken，但尚未读取，因此上面没有触发计算。');
  print('首次读取 heavyToken: $heavyToken');
  print('再次读取 heavyToken（不会重复计算）: $heavyToken');

  // 5) 顶层懒加载变量
  print('读取顶层变量 _lazyBanner: $_lazyBanner');
}

void main() => runVariablesDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：以为 `final list = [1, 2, 3];` 不能增删元素。
//   真相：与 Java 的 `final List` 一样，`final` 只限制变量不能重新指向新对象；
//   若要集合本身不可变，需要 `const [1, 2, 3]` 或 `List.unmodifiable(...)`。
//
// 误区 2：在需要运行期值的场景误用 `const`。
//   真相：`const now = DateTime.now();` 会编译报错；运行期只读变量一律用 `final`。
//
// 误区 3：滥用 `late` 逃避空安全检查。
//   真相：若声明了 `late String title;` 却在赋值前读取，会在运行期抛出
//   `LateInitializationError`（本质上是把编译期安全降级为运行期崩溃）。
//   不确定何时有值时，应优先使用可空类型 `String?`。
//
// 误区 4：以为 Dart 没有 `private` 就无法封装。
//   真相：Dart 以“库（文件）”为封装边界，`_secret` 在当前库外完全不可见。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   定义一个编译期常量 `const double taxRate = 0.08;` 和一个运行时常量 `final` 变量保存
//   当前时间戳，分别打印它们的值和 `runtimeType`，并尝试验证两个相同内容的 `const`
//   列表使用 `identical()` 比较的结果。
//
// 练习 2（理解题）：
//   编写一个 `UserSession` 类，包含 `final String userId` 和一个 `late final String token`
//   （通过一个带 `print` 日志的方法初始化）。创建实例后，观察不读取 `token` 时日志是否
//   打印，连续读取两次 `token` 时日志打印几次，并解释原因。
//
// 练习 3（实战题）：
//   模仿 Java 的 `final List` 误区，分别创建：
//   a) `final List<String> mutableList = ['A'];`
//   b) `const List<String> immutableList = ['A'];`
//   编写一个函数尝试向列表追加元素并用 `try / catch` 捕获 `UnsupportedError`，
//   直观对比 `final` 与 `const` 在可变性上的本质区别。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - `const` Widget 性能优化：在 Flutter 中，`const SizedBox(height: 16)`、
//   `const Icon(Icons.home)` 或自定义 `const MyCard(...)` 会被编译为规范化常量对象。
//   当父组件 `setState` 触发 `build()` 重建时，Flutter 框架通过 `identical(oldWidget, newWidget)`
//   直接短路跳过子树比对与重绘，大幅降低 GC 压力和帧耗时。
// - `late final` 控制器初始化：在 `StatefulWidget` 的 `State` 中常见
//   `late final AnimationController _controller;` 或 `late final TextEditingController _textController;`，
//   在 `initState()` 中初始化并在 `dispose()` 中释放，避免字段被迫声明为可空类型。
