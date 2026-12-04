// ============================================================================
// 模块 01 - 基础语法：核心数据类型（int / double / num / bool / Object / Object? / dynamic）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// 在 Dart 中“一切皆对象（Everything is an Object）”，不存在 Java 那样的基本类型
// （primitive types）与包装类（wrapper classes）的割裂。
// 核心类型体系如下：
// - `num`：数字抽象父类，只有两个子类 `int`（64 位有符号整数，VM 平台）和 `double`（64 位 IEEE 754 浮点）。
// - `bool`：布尔值，只有 `true` 和 `false`，不支持类似 JS/C 的“非零即真”。
// - `Object`：所有“非空”类型的根父类（Dart 空安全启用后，`null` 不再是 `Object` 的子类）。
// - `Object?`：所有类型的真正顶层类型（等价于 Java 中可为 null 的 `Object`）。
// - `dynamic`：关闭静态类型检查的特殊类型，把成员解析推迟到运行期（易抛 `NoSuchMethodError`）。
// - `Never`：底类型（bottom type），表示表达式永远不会正常返回（例如必定抛出异常）。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// int a = 42;             // 基本类型，不能放进泛型 List<int>
// Integer boxed = a;      // 自动装箱（Autoboxing），可能引发 NPE 与额外对象分配
// double d = 3.14;
// Number n = d;           // Number 是抽象类，但 int 不能直接赋值给 Number 而不装箱
// Object obj = null;      // Java 的 Object 允许为 null
// // Java 没有 dynamic，动态调用通常依赖反射或 Object + 强转
// ```
//
// 【Dart 写法】
// ```dart
// int a = 42;             // 逻辑上是对象，但 Dart VM 会在底层做未装箱（unboxed）优化
// List<int> list = [1, 2]; // 直接支持 int 泛型，无需 Integer 包装类
// num n = a;              // int 和 double 都是 num 的子类
// n = 3.14;               // 合法
//
// Object nonNull = 'hi';  // 不可为 null
// Object? nullable = null; // 顶层类型，可为 null，且调用成员前必须做类型检查
// dynamic dyn = 'hi';     // 关闭静态检查，编译期允许任意方法调用（危险！）
// ```
//
// 【底层差异分析】
// - 无拆装箱心智负担：Java 中 `int` vs `Integer`、`boolean` vs `Boolean` 会带来 `==`
//   缓存陷阱（-128~127）和自动拆箱 NPE；Dart 在语言层面统一为对象，由 VM / AOT 编译器
//   自动在寄存器或堆上优化存储。
// - `Object?` vs `dynamic`（资深 Java 开发者最容易混淆）：
//   * `Object?` 保留静态类型检查：你只能调用 `toString()`、`hashCode`、`==`，
//     想调用 `.length` 必须先 `if (x is String)`。
//   * `dynamic` 放弃静态类型检查：编译器对 `dyn.notExist()` 放行，运行期直接崩溃。
//   * 在 Dart 工程中，表示“任意未知类型”应优先使用 `Object?`（类似 Java 的 `Object`），
//     仅在确实需要动态派发或兼容旧版 JSON Map 时才谨慎使用 `dynamic`。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - `int` 与 `double` 的字面量：
//   * 支持数字分隔符（Dart 3.6+）：`const int oneMillion = 1_000_000;`
//   * 支持十六进制：`const int colorHex = 0xFF2196F3;`
//   * `double` 字面量可直接写整数：`double score = 10;`（编译期自动转为 `10.0`），
//     但已声明为 `int` 的变量不能直接赋给 `double` 变量，需调用 `.toDouble()`。
// - `bool` 的严格性：
//   * `if (count)` 会直接编译报错，必须显式写 `if (count != 0)`。
// - `runtimeType` 属性：
//   * 任何非空对象都可访问 `.runtimeType`（类似 Java 的 `obj.getClass()`），
//     但业务判断类型时应使用 `is` 运算符，而非比较 `runtimeType`。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 安全处理 `Object?`：必须通过类型检查（`is`）后才能访问特定类型成员。
String describeValue(Object? value) {
  if (value == null) {
    return '空值 (null)';
  }
  if (value is int) {
    return '整数 $value (是否偶数: ${value.isEven})';
  }
  if (value is double) {
    return '浮点数 ${value.toStringAsFixed(2)}';
  }
  if (value is bool) {
    return '布尔值 $value';
  }
  return '其他对象 (${value.runtimeType}): $value';
}

/// 演示 `dynamic` 在运行期的风险：编译器不会拦截不存在的方法。
void _demonstrateDynamicDanger(dynamic input) {
  try {
    // 编译期不会报错，因为 input 是 dynamic
    final Object? result = input.nonExistentMethod();
    print('结果: $result');
  } on NoSuchMethodError catch (e) {
    print('  [捕获 NoSuchMethodError] dynamic 调用不存在的方法导致运行期崩溃: $e');
  }
}

/// 演示 Dart 核心数据类型及其与 Java 的差异。
void runDataTypesDemo() {
  print('=== 01_basic / data_types.dart ===');

  // 1) int / double / num
  const int population = 1_400_000_000;
  const int argbBlue = 0xFF2196F3;
  const double piApprox = 3.14159;
  const double autoPromotedDouble = 10; // 字面量 10 在 double 上下文中自动成为 10.0

  num flexibleNumber = population;
  print('num 当前为 int: $flexibleNumber (${flexibleNumber.runtimeType})');
  flexibleNumber = piApprox;
  print('num 切换为 double: $flexibleNumber (${flexibleNumber.runtimeType})');
  print('十六进制颜色值: $argbBlue, autoPromotedDouble: $autoPromotedDouble');

  // 2) 泛型直接使用 int，无拆装箱开销与 Integer 缓存陷阱
  final List<int> scores = [100, 200, 300];
  print('List<int> scores: $scores, sum 首个与末个: ${scores.first + scores.last}');

  // 3) bool 严格检查
  const bool isRelease = false;
  print('isRelease = $isRelease, !isRelease = ${!isRelease}');

  // 4) Object vs Object?
  const Object strictObject = '非空对象';
  final List<Object?> mixedValues = [strictObject, 42, 3.1415, true, null];
  for (final Object? item in mixedValues) {
    print('  describeValue -> ${describeValue(item)}');
  }

  // 5) dynamic 与严格类型检查的对比
  _demonstrateDynamicDanger('hello');
}

void main() => runDataTypesDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：把 `int` 变量直接赋值给 `double` 变量。
//   例如：`int a = 5; double b = a;` -> 编译错误！
//   在 Java 中 `int` 会自动拓宽（widening）为 `double`，但 Dart 中 `int` 和 `double`
//   是兄弟类（都继承自 `num`），需要显式写 `a.toDouble()`。
//
// 误区 2：用 `dynamic` 代替 Java 的 `Object`。
//   真相：Java 的 `Object` 在 Dart 中的等价物是 `Object?`。在 `strict-casts: true`
//   配置下，滥用 `dynamic` 还会导致大量隐式强转编译错误或运行期隐患。
//
// 误区 3：用 `a.runtimeType == int` 判断类型。
//   真相：`runtimeType` 不考虑继承关系（例如 `List` 的实际运行时类型可能是 `_GrowableList`），
//   且不利于树摇优化；判断类型一律使用 `a is int` 或 `a is List<int>`。
//
// 误区 4：忽略 Web 平台下 `int` 与 `double` 的底层精度差异。
//   真相：Dart VM（移动端/桌面/服务端）中 `int` 是 64 位整数；但编译到 JavaScript（Web）时，
//   数字底层基于 JS `Number`（最大安全整数 $2^{53} - 1$），超大 ID（如雪花 ID）应存为 `String`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   定义一个 `num` 类型的函数 `double calculateArea(num width, num height)`，
//   使其同时兼容传入 `int` 和 `double`，并保证返回值始终为 `double` 类型。
//
// 练习 2（理解题）：
//   编写一个函数 `int sumValidNumbers(List<Object?> items)`，遍历混合列表
//   （包含 `int`、`double`、`String`、`bool`、`null`），仅累加其中的 `int` 元素；
//   对比如果不使用 `Object?` 而使用 `dynamic` 时编译器能帮你提前发现哪些错误。
//
// 练习 3（实战题）：
//   模拟解析一个后端返回的 `Map<String, Object?>`（包含 `id`、`price`、`active`、
//   `nickname` 四个字段），安全地读取并校验它们的类型（注意价格字段在 JSON 中有时是
//   `int` 如 `100`，有时是 `double` 如 `99.9`，思考如何用 `num` 优雅处理）。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - `double` 统治布局尺寸：Flutter 中 `width`、`height`、`EdgeInsets.all(16)`、
//   `fontSize` 几乎全部是 `double` 类型。由于字面量 `16` 会自动按 `double` 解析，
//   写 `SizedBox(width: 16)` 很自然，但传入一个 `int` 变量时必须写 `count.toDouble()`。
// - JSON 与路由参数：`jsonDecode` 在 Dart 标准库中返回 `dynamic`，在路由
//   `ModalRoute.of(context)?.settings.arguments` 中返回 `Object?`。养成先用 `is`
//   做类型收窄的习惯，可以彻底杜绝 Flutter 页面跳转和反序列化时的运行期类型崩溃。
