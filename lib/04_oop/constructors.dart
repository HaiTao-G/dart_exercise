// ============================================================================
// 04_oop / 02. 构造函数（Constructors & Dart 3.13 Primary Constructors）
// ============================================================================
//
// 【1. 知识点说明】
// Dart 的构造函数体系比 Java 丰富得多，核心特点是：
// 1. 不支持同名重载（Overloading），而是通过“命名构造函数（Named Constructors）”和
//    “可选参数（位置/命名）”表达多种构造语义。
// 2. 初始化形式参数（`this.x`）：直接把参数绑定到同名字段，省去 `this.x = x;` 样板代码。
// 3. 初始化列表（Initializer List `: ...`）：在构造函数体运行前执行，用于初始化 `final` 字段、
//    执行 `assert(...)` 参数校验，或调用父类构造函数。
// 4. `const` 常量构造函数：在编译期创建不可变对象，并进入常量池（Canonicalization）复用同一实例。
// 5. 重定向构造函数（Redirecting Constructor `: this(...)`）：委托给同类中的另一个构造函数。
// 6. Dart 3.13+ 主构造函数（Primary Constructors）：类似 Kotlin/Java Record，将字段声明与
//    默认构造函数合并到类头 `class const Point(final int x, final int y);`，大幅消除样板代码。
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法（靠构造器重载 + 静态工厂 + record）：
// ```java
// public class Point {
//     private final double x;
//     private final double y;
//
//     public Point(double x, double y) {
//         if (Double.isNaN(x) || Double.isNaN(y)) throw new IllegalArgumentException();
//         this.x = x;
//         this.y = y;
//     }
//     public Point() { this(0, 0); } // 构造器重定向
//     public static Point fromPolar(double r, double theta) { ... } // 语义化构造只能靠静态方法
// }
// // Java 16+ record 类似 Dart 3.13 的 primary constructor，但 record 不能继承其他类且固定 final。
// public record GeoCoord(double lat, double lng) {}
// ```
//
// Dart 写法：
// ```dart
// class Point {
//   final double x;
//   final double y;
//   const Point(this.x, this.y);                   // const 构造 + this.x 简写
//   const Point.origin() : this(0, 0);             // 命名构造 + 重定向
//   Point.fromJson(Map<String, double> json)       // 初始化列表赋值 final 字段
//       : x = json['x'] ?? 0,
//         y = json['y'] ?? 0;
// }
// // Dart 3.13+ 主构造函数（可声明 final 或 var 字段，支持普通类继承与扩展）：
// class const GeoCoord(final double lat, final double lng);
// ```
//
// 底层差异分析：
// - 为什么初始化列表比构造函数体更早执行？
//   在 Dart 空安全下，`final` 字段必须在进入构造函数体 `{ ... }` 之前完成初始化，且初始化列表中
//   不能访问 `this`（此时对象尚未完全构造完成），这比 Java 在构造体里把半成品 `this` 泄露出去更安全。
// - `const` 对象的常量池复用：
//   Java 中 `new Point(1, 2)` 每次都在堆上分配新对象（除非手动缓存）；
//   Dart 中 `const Point(1, 2)` 在编译期生成规范化（Canonicalized）常量，程序运行期间无论写多少次
//   `const Point(1, 2)`，它们都指向内存中的同一个实例（`identical(a, b) == true`）。
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 初始化形式参数：`Point(this.x, this.y)`
//    可与命名参数结合：`Point({required this.x, this.y = 0})`。
// 2. 命名构造函数：`ClassName.named(...)`
//    语义清晰，例如 `DateTime.now()`、`DateTime.utc(...)`、`List.filled(...)`。
// 3. 初始化列表：`: field1 = expr1, field2 = expr2, assert(cond, 'msg')`
//    注意：初始化列表中的 `assert` 仅在开发/调试模式（`dart --enable-asserts` 或 Flutter Debug）生效，
//    生产 Release 模式会被编译器完全剥离，零性能开销。
// 4. `const` 构造函数要求：
//    - 类中所有实例字段都必须是 `final`；
//    - 构造函数不能有函数体（不能有 `{ ... }`）。
// 5. 重定向构造函数：`MyClass.zero() : this(0, 0);`
//    重定向构造函数不能有函数体，也不能在 `: this(...)` 之外再写其他字段初始化器。
// 6. Dart 3.13+ 主构造函数（Primary Constructors）：
//    - 类头直接声明字段参数：`class User(final String name, var int age);`
//    - `const` 主构造把 `const` 写在类名前：`class const Vec2(final double x, final double y);`
//    - 空类体可直接用分号 `;` 结束，无需 `{}`。
//    - 若需断言或自定义初始化，在类体内写 `this : assert(...);`。
// ============================================================================

import 'dart:math' as math;

/// 1. 传统构造语法：this.x、const 构造、命名构造、重定向构造、初始化列表
class Vector2D {
  final double x;
  final double y;

  /// const 常量构造函数（无函数体，所有字段为 final）
  const Vector2D(this.x, this.y);

  /// 命名构造函数 + 重定向到主构造
  const Vector2D.zero() : this(0, 0);

  /// 命名构造函数 + 初始化列表计算 final 字段
  Vector2D.fromPolar({required double radius, required double radians})
    : assert(radius >= 0, '半径不能为负数'),
      x = radius * math.cos(radians),
      y = radius * math.sin(radians);

  double get length => math.sqrt(x * x + y * y);

  @override
  String toString() =>
      'Vector2D(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)})';
}

/// 2. 初始化列表与 assert 校验示例（非 const 构造，可带函数体）
class Rectangle {
  final double width;
  final double height;
  final double area; // 在初始化列表中直接计算并固化为 final

  Rectangle(this.width, this.height)
    : assert(width > 0, 'width 必须大于 0'),
      assert(height > 0, 'height 必须大于 0'),
      area = width * height {
    // 进入构造函数体时，width / height / area 均已完成初始化，可安全访问 this
    print('  [Rectangle] 构造完成: ${width}x$height, area=$area');
  }

  /// 重定向构造函数：正方形是特殊的矩形
  Rectangle.square(double size) : this(size, size);
}

/// 3. Dart 3.13+ 主构造函数（Primary Constructors）示例
/// - `const` 置于类名前，类头直接用 `final` 声明字段，空类体以 `;` 结尾
class const GeoPoint(final double lat, final double lng);

/// 带类体初始化断言与派生字段的主构造函数
class Range(final int start, final int end) {
  /// 非 late 字段初始化器可直接引用主构造函数参数（Primary Initializer Scope）
  final int length = end - start;

  /// 类体内的 `this :` 初始化列表用于断言校验
  this : assert(start <= end, 'start 必须小于等于 end');

  /// 命名构造函数必须重定向到主构造函数
  Range.single(int value) : this(value, value);

  @override
  String toString() => 'Range[$start..$end] (length=$length)';
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runConstructorsDemo() {
  print('=== 02. 构造函数（Constructors & Primary Constructors）===');

  // 1. const 常量构造与常量池复用
  const Vector2D v1 = Vector2D(3, 4);
  const Vector2D v2 = Vector2D(3, 4);
  final Vector2D v3 = Vector2D(3, 4); // 非 const 调用，每次新建堆对象

  print('v1=$v1, length=${v1.length}');
  print('identical(const v1, const v2) = ${identical(v1, v2)}'); // true！复用同一实例
  print('identical(const v1, final v3) = ${identical(v1, v3)}'); // false

  // 2. 命名构造与重定向构造
  const Vector2D origin = Vector2D.zero();
  final Vector2D polar = Vector2D.fromPolar(radius: 10, radians: math.pi / 6);
  print('origin=$origin, polar=$polar');

  // 3. 初始化列表 + 重定向
  final Rectangle square = Rectangle.square(5);
  print('square.area = ${square.area}');

  // 4. Dart 3.13 主构造函数
  const GeoPoint p1 = GeoPoint(31.2304, 121.4737);
  const GeoPoint p2 = GeoPoint(31.2304, 121.4737);
  print('GeoPoint p1=(${p1.lat}, ${p1.lng}), identical=${identical(p1, p2)}');

  final Range range = Range(10, 25);
  final Range single = Range.single(7);
  print('Primary Constructor Range: $range, single: $single');
}

void main() => runConstructorsDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 在初始化列表里访问 `this` 或调用实例方法：
//    例如 `MyClass(int x) : y = this.compute(x);` 会编译报错！
//    初始化列表阶段对象还没构造完，只能调用顶层函数或 `static` 方法。
// 2. 写了 `const` 构造函数，却在调用时漏写 `const`：
//    `final v = Vector2D(3, 4);` 依然是在运行时动态 new 出来的对象，不会进常量池。
//    必须显式写 `const Vector2D(3, 4)` 或处于 const 上下文中才能享受编译期复用。
// 3. 试图用 `assert` 做生产环境参数校验：
//    `assert` 在 Release 模式下不会执行！业务级的非法入参防御必须用 `if (...) throw ArgumentError(...)`。
// 4. 在 Dart 3.13 主构造函数类中再写一个非重定向的普通构造函数：
//    一旦类声明了主构造函数，类体内其他普通（generative）构造函数都必须重定向到主构造函数，
//    否则会触发编译错误（`nonRedirectingGenerativeConstructorWithPrimary`）。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 为 `ColorRgb` 类编写一个 `const` 构造函数 `const ColorRgb(this.r, this.g, this.b)`，
//    并增加两个重定向命名构造：`ColorRgb.black()` 和 `ColorRgb.white()`，用 `identical()` 验证复用。
// 2. [理解题] 为什么 `final` 字段可以在初始化列表中赋值，却不能在构造函数体 `{ ... }` 中赋值？
//    这和 Java 的 `final` 字段赋值规则有什么不同？
// 3. [实战题] 用 Dart 3.13 主构造函数重写一个 `Pagination(final int page, final int pageSize)` 类，
//    要求在 `this :` 中使用 `assert` 校验 `page >= 1` 且 `pageSize > 0`，并添加一个计算好的
//    非 late 字段 `final int offset = (page - 1) * pageSize;` 以及命名构造 `Pagination.firstPage()`。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - `const` Widget 性能优化：Flutter 中大量使用 `const SizedBox(height: 16)`、`const Text('保存')`、
//   `const EdgeInsets.all(12)`。当父 Widget `setState` 重建时，如果子 Widget 是 `const` 常量实例，
//   Flutter 框架通过 `identical(oldWidget, newWidget)` 瞬间判定无需重建子树，极大提升渲染帧率。
// - 命名构造函数打造高可读性 API：例如 `EdgeInsets.symmetric(horizontal: 16)`、`EdgeInsets.only(top: 8)`、
//   `BorderRadius.circular(12)`，比 Java 的多参数构造器重载清晰得多。
// ============================================================================
