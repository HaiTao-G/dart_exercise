// ============================================================================
// 模块 01 - 基础语法：运算符（~/ 整除、?? / ??=、is / is! / as、== vs identical）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 拥有丰富的运算符，除了常规算术、逻辑、位运算外，还有几类与 Java 差异极大的特色运算符：
// - 除法 `/` 与整除 `~/`：Dart 中 `5 / 2` 返回 `double`（`2.5`），整除必须用 `5 ~/ 2`（`2`）。
// - 空值合并 `??` 与空值赋值 `??=`：极简处理默认兜底值。
// - 类型测试与转换 `is`、`is!`、`as`：对应 Java 的 `instanceof` 和 `(Type)` 强转。
// - 值相等 `==` 与引用相等 `identical(a, b)`：与 Java 的 `==` / `equals()` 语义正好相反！
// - 级联运算符 `..` 与空安全级联 `?..`：在同一个对象上连续调用多个方法或属性赋值。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// int q = 5 / 2;              // 结果是 2（整数除法直接截断）
// double r = 5.0 / 2;         // 结果是 2.5
//
// String name = input != null ? input : "Guest";
// if (cache == null) { cache = "init"; }
//
// if (obj instanceof String s) { ... } // Java 16+ pattern matching
// String str = (String) obj;
//
// // Java 中 == 比较引用地址，equals() 比较逻辑值
// boolean sameValue = str1.equals(str2);
// boolean sameRef = (str1 == str2);
// ```
//
// 【Dart 写法】
// ```dart
// double r = 5 / 2;           // 结果是 2.5（/ 永远返回 double！）
// int q = 5 ~/ 2;             // 结果是 2（整除运算符）
//
// String name = input ?? 'Guest';
// cache ??= 'init';           // 仅当 cache 为 null 时才赋值
//
// if (obj is String) { ... }  // 自动类型提升（Smart Cast）
// if (obj is! String) { ... }
// String str = obj as String;
//
// // Dart 中 == 调用对象的 operator ==（比较逻辑值），identical() 比较引用地址
// bool sameValue = (str1 == str2);
// bool sameRef = identical(str1, str2);
// ```
//
// 【底层差异分析】
// - 为什么 Dart 把 `==` 设计为值相等？
//   在 Java 中字符串用 `==` 比较是无数初学者甚至老手踩过的坑。Dart 允许类重写
//   `operator ==`（`String`、`int`、`Record` 等均已重写），并在 `==` 内部自动处理
//   `null` 安全（`null == 'a'` 直接返回 `false`，绝不抛 `NullPointerException`）。
//   当真正需要比较两个变量是否指向堆上同一块内存时，使用顶层函数 `identical(a, b)`。
// - 为什么 Dart 把 `/` 和 `~/` 分开？
//   避免 `int / int` 静默丢失小数部分引发的精度 bug，需要整除时用 `~/` 显式表意。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - `~/`（truncating division）：向零取整，例如 `7 ~/ 2 == 3`，`-7 ~/ 2 == -3`。
// - `??` 具有短路特性：`a ?? computeDefault()` 当 `a` 非空时，`computeDefault()` 不会执行。
// - `??=` 同样短路：当左侧变量非空时，右侧表达式不会求值。
// - `as` 强制类型转换：若运行期类型不匹配会抛出 `TypeError`；不确定时应优先用 `is`。
// - `..` 级联运算符：返回接收者对象本身（忽略方法的返回值），非常适合配置对象或构建器。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

class _Point {
  final int x;
  final int y;

  const _Point(this.x, this.y);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _Point &&
          runtimeType == other.runtimeType &&
          x == other.x &&
          y == other.y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '_Point($x, $y)';
}

/// 辅助函数：通过参数传入可空字符串，演示 `??` 和 `??=`，避免死代码告警。
String _resolveDisplayName(String? rawName) {
  String? cachedName = rawName;
  cachedName ??= '匿名访客';
  return cachedName;
}

/// 演示 `is` / `is!` 与类型提升。
String _inspectObject(Object? target) {
  if (target is! String) {
    return '非字符串对象: $target';
  }
  // 此处 target 已被自动提升为非空 String
  return '字符串长度=${target.length}, 大写=${target.toUpperCase()}';
}

/// 演示 Dart 核心运算符及与 Java 的关键差异。
void runOperatorsDemo() {
  print('=== 01_basic / operators.dart ===');

  // 1) `/` 与 `~/` 以及 `%`
  const int totalItems = 23;
  const int pageSize = 5;
  final double exactRatio = totalItems / pageSize;
  final int fullPages = totalItems ~/ pageSize;
  final int remainder = totalItems % pageSize;
  print('23 / 5 = $exactRatio (double)');
  print('23 ~/ 5 = $fullPages (int 整除), 余数 23 % 5 = $remainder');

  // 2) `??` 与 `??=`
  print('传入 null -> ${_resolveDisplayName(null)}');
  print('传入 Alice -> ${_resolveDisplayName('Alice')}');

  String? fallbackTag(String? customTag) => customTag ?? 'default-tag';
  print('fallbackTag(null) = ${fallbackTag(null)}');
  print('fallbackTag("vip") = ${fallbackTag('vip')}');

  // 3) `is` / `is!` / `as`
  print(_inspectObject('dart'));
  print(_inspectObject(12345));

  const Object boxedText = '安全强转示例';
  final String text = boxedText as String;
  print('as 强转结果: $text');

  // 4) `==` vs `identical`
  final _Point p1 = _Point(1, 2); // 非 const，堆上新分配对象
  final _Point p2 = _Point(1, 2); // 另一个独立对象
  print('p1 == p2 (值相等): ${p1 == p2}'); // true
  print('identical(p1, p2) (引用相等): ${identical(p1, p2)}'); // false

  const _Point cp1 = _Point(1, 2);
  const _Point cp2 = _Point(1, 2);
  print('identical(const cp1, const cp2): ${identical(cp1, cp2)}'); // true

  // 5) 级联运算符 `..`
  final StringBuffer buffer = StringBuffer()
    ..write('Hello')
    ..write(', ')
    ..write('Cascade!');
  print('级联运算符构建结果: $buffer');
}

void main() => runOperatorsDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：像 Java 一样写 `int mid = (left + right) / 2;`。
//   真相：编译直接报错！因为 `/` 的结果是 `double`，必须写成 `int mid = (left + right) ~/ 2;`。
//
// 误区 2：担心 `a == b` 在 `a` 为 `null` 时抛空指针异常。
//   真相：在 Dart 中 `nullableStr == 'ok'` 是完全安全的，不需要像 Java 那样把常量放左边
//   写成 `'ok'.equals(nullableStr)`。
//
// 误区 3：重写 `operator ==` 却忘了重写 `hashCode`。
//   真相：与 Java 完全一致！如果两个对象 `a == b` 为 `true`，它们的 `hashCode` 必须相等，
//   否则放入 `Set` 或作为 `Map` 的键时会出现“明明存在却查不到”的诡异 bug。
//   Dart 3 推荐使用 `Object.hash(field1, field2)` 生成哈希码。
//
// 误区 4：把级联运算符 `..` 当成链式调用 `.`。
//   真相：`.` 返回前一个方法的返回值；`..` 忽略方法返回值，始终返回最初的接收者对象。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   给定总秒数 `int totalSeconds = 3665;`，使用 `~/` 和 `%` 计算出小时、分钟和剩余秒数，
//   并格式化输出为 `1小时 1分 5秒`。
//
// 练习 2（理解题）：
//   编写一个 `Money` 类（包含 `final int cents` 和 `final String currency`），重写
//   `operator ==` 与 `hashCode`。分别用 `new`/普通构造和 `const` 构造创建两个值相同的
//   `Money` 对象，打印 `==` 和 `identical()` 的结果并解释差异。
//
// 练习 3（实战题）：
//   编写一个 `HttpRequestBuilder` 类，提供 `setUrl`、`setMethod`、`addHeader` 等
//   返回 `void` 的方法，使用级联运算符 `..` 在一条语句中完成请求对象的配置，并对比
//   Java 中手写 `return this;` 的链式 Builder 写法。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - `~/` 分页与网格计算：在 `GridView` 或分页列表计算总页数、行列索引时，频繁使用
//   `index ~/ crossAxisCount` 计算行号、`index % crossAxisCount` 计算列号。
// - `??` 兜底默认主题与参数：例如 `final Color bg = widget.backgroundColor ?? Theme.of(context).colorScheme.surface;`。
// - `..` 级联初始化 `Paint` 与 `AnimationController`：
//   在自定义绘制 `CustomPainter` 中非常常见：
//   `final paint = Paint()..color = Colors.blue..strokeWidth = 2.0..style = PaintingStyle.stroke;`
//   在 `State.initState` 中也常看到 `_controller = AnimationController(...)..forward();`。
