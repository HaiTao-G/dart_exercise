// ============================================================================
// 04_oop / 08. 属性访问器（Getters & Setters）
// ============================================================================
//
// 【1. 知识点说明】
// 在 Java 中，出于封装原则，我们习惯把所有字段设为 `private`，再手写（或靠 Lombok `@Data` 生成）
// 一堆 `getName()` / `setName()` 样板方法，因为一旦未来要加校验逻辑，如果当初直接暴露了 `public` 字段，
// 改造成方法就会破坏所有调用方的二进制与源码兼容性。
//
// Dart 彻底解决了这个痛点——它遵循**统一访问原则（Uniform Access Principle）**：
// 1. **隐式 Getter / Setter**：
//    - 每个非 `final` 字段自动拥有隐式 `get` 和 `set`；
//    - 每个 `final` 字段自动拥有隐式 `get`（无 `set`）。
// 2. **显式 `get` / `set` 无缝替换**：
//    - 当你需要添加只读计算属性（Computed Property），或者对写入值做范围校验、触发通知、同步派生状态时，
//      只需把字段改为 `_field` 并提供同名的 `get` / `set`，**所有外部调用点 `obj.prop` / `obj.prop = v`
//      完全无需任何改动**！
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法（即使没有任何逻辑，也必须写样板代码或引入 Lombok 编译期插件）：
// ```java
// // @Data (Lombok) 或手写：
// public class Temperature {
//     private double celsius;
//
//     public double getCelsius() { return celsius; }
//     public void setCelsius(double value) {
//         if (value < -273.15) throw new IllegalArgumentException("低于绝对零度");
//         this.celsius = value;
//     }
//     public double getFahrenheit() { return celsius * 9.0 / 5.0 + 32.0; }
//     public void setFahrenheit(double f) { setCelsius((f - 32.0) * 5.0 / 9.0); }
// }
// // 调用时满屏 get/set：
// temp.setFahrenheit(temp.getFahrenheit() + 10);
// ```
//
// Dart 写法（语言原生支持，简洁如直接操作属性）：
// ```dart
// class Temperature {
//   double _celsius;
//   Temperature(this._celsius);
//
//   double get celsius => _celsius;
//   set celsius(double value) {
//     if (value < -273.15) throw ArgumentError('温度不能低于绝对零度');
//     _celsius = value;
//   }
//
//   double get fahrenheit => _celsius * 9.0 / 5.0 + 32.0;
//   set fahrenheit(double f) => celsius = (f - 32.0) * 5.0 / 9.0;
// }
// // 调用时直接用属性语法（甚至支持 += 复合赋值！）：
// temp.fahrenheit += 10;
// ```
//
// 底层差异分析：
// - 在 Dart VM 与编译器层面，读取一个普通字段 `obj.x` 和调用一个显式 getter `obj.x`
//   拥有完全相同的调用约定（方法分派）。因此 Dart 社区明确反对写 Java 风格的 `getFoo()` / `setFoo()`，
//   也不需要 Lombok 这类注解处理器来消除样板代码。
// - 并且，在继承或 `implements` 时，子类完全可以用一个显式 `get` 来覆写父类的 `final` 字段！
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. Getter 语法：`ReturnType get propName => expr;`（注意：**没有参数括号 `()`**！）
// 2. Setter 语法：`set propName(ParamType value) { ... }`（注意：不写返回类型，且必须恰好有 1 个参数）。
// 3. 什么时候该用 Getter，什么时候该用方法 `foo()`？
//    Effective Dart 黄金准则：
//    - 如果操作**轻量、无副作用、概念上像对象的某个属性**（如 `rect.area`、`list.isEmpty`、`user.fullName`），用 `get`；
//    - 如果操作**耗时（如 IO/网络/重计算）、有副作用、或需要传参**（如 `fetchData()`、`clear()`），用普通方法。
// 4. 避免无意义的包装（`unnecessary_getters_setters`）：
//    如果只是 `String _name; String get name => _name; set name(String v) => _name = v;`，
//    Dart analyzer 会直接报 lint 警告，应直接写成公开字段 `String name;`。
// ============================================================================

/// 示例 1：私有字段封装 + 合法性校验 + 双向计算属性
class Temperature {
  static const double absoluteZeroCelsius = -273.15;

  double _celsius;

  Temperature.celsius(double value) : _celsius = _validate(value);

  Temperature.fahrenheit(double fahrenheit)
    : _celsius = _validate((fahrenheit - 32.0) * 5.0 / 9.0);

  static double _validate(double c) {
    if (c < absoluteZeroCelsius) {
      throw ArgumentError.value(
        c,
        'celsius',
        '温度不能低于绝对零度 ($absoluteZeroCelsius°C)',
      );
    }
    return c;
  }

  double get celsius => _celsius;

  set celsius(double value) {
    _celsius = _validate(value);
  }

  /// 计算属性（双向可读可写）：华氏度实时与摄氏度换算，无需额外存储字段
  double get fahrenheit => _celsius * 9.0 / 5.0 + 32.0;

  set fahrenheit(double value) {
    // 复用 celsius setter 的合法性校验
    celsius = (value - 32.0) * 5.0 / 9.0;
  }

  /// 只读计算属性：开尔文温度
  double get kelvin => _celsius - absoluteZeroCelsius;

  @override
  String toString() =>
      '${celsius.toStringAsFixed(2)}°C / ${fahrenheit.toStringAsFixed(2)}°F / ${kelvin.toStringAsFixed(2)}K';
}

/// 示例 2：购物车价格模型（组合只读计算属性与折扣范围校验）
class ShoppingCart {
  final List<double> _itemPrices = <double>[];
  double _discountRate = 1.0; // 1.0 表示不打折，0.8 表示八折

  void addItem(double price) {
    if (price < 0) {
      throw ArgumentError.value(price, 'price', '商品价格不能为负');
    }
    _itemPrices.add(price);
  }

  double get discountRate => _discountRate;

  set discountRate(double rate) {
    if (rate <= 0 || rate > 1.0) {
      throw RangeError('折扣率必须在 (0, 1.0] 之间，当前值: $rate');
    }
    _discountRate = rate;
  }

  /// 计算属性：原价小计
  double get subtotal =>
      _itemPrices.fold<double>(0.0, (double sum, double p) => sum + p);

  /// 计算属性：折后应付金额
  double get finalTotal => subtotal * _discountRate;

  /// 计算属性：是否为空
  bool get isEmpty => _itemPrices.isEmpty;
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runGettersSettersDemo() {
  print('=== 08. 属性访问器（Getters & Setters）===');

  // 1. 双向计算属性 + 复合赋值 `+=`
  final Temperature temp = Temperature.celsius(25.0);
  print('初始温度: $temp');

  temp.fahrenheit += 18.0; // 等价于 temp.fahrenheit = temp.fahrenheit + 18.0
  print('华氏度 +18 后: $temp');

  // 2. Setter 校验拦截非法值
  try {
    temp.celsius = -300.0;
  } on ArgumentError catch (e) {
    print('成功拦截非法温度赋值: $e');
  }

  // 3. 购物车只读计算属性与校验
  final ShoppingCart cart = ShoppingCart()
    ..addItem(120.0)
    ..addItem(80.0)
    ..discountRate = 0.85;

  print(
    '购物车: isEmpty=${cart.isEmpty}, 原价=¥${cart.subtotal.toStringAsFixed(2)}, '
    '折扣=${cart.discountRate}, 实付=¥${cart.finalTotal.toStringAsFixed(2)}',
  );
}

void main() => runGettersSettersDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 在 Setter 里误写成递归赋值自己导致栈溢出：
//    ```dart
//    set age(int value) {
//      age = value; // 错！无限递归调用自身 setter -> StackOverflowError
//    }
//    ```
//    正确写法是操作底层私有字段 `_age = value;`。
// 2. 给 Getter 加上括号 `double get area() => ...;`：
//    语法错误！Getter 不能有参数列表括号，必须写成 `double get area => ...;`。
// 3. 机械地给每个字段都写透传的 getter/setter：
//    这不仅冗余，还会触发 `unnecessary_getters_setters` lint 提示。记住 Dart 的统一访问原则：
//    **先直接用公开字段，未来真需要校验或通知时再无痛升级成 `_field` + getter/setter**。
// 4. 在 Getter 里做重度计算或网络请求：
//    调用方看到 `obj.summary` 会默认它是 O(1) 的轻量读取，如果在里面发 HTTP 请求或频繁排序，
//    极易在循环或 Flutter `build()` 中引发严重性能灾难。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 定义一个 `UserAge` 类，内部私有字段 `_age`，通过 setter 限制年龄必须在 `[0, 150]`，
//    并提供只读计算属性 `bool get isAdult => _age >= 18;`。
// 2. [理解题] 如果你在重构一个多人协作的 Dart 库，原先类里有一个公开字段 `String title;`，
//    现在需求变更要求每次修改 `title` 时自动 `trim()` 并记录变更日志。改造后，调用方代码需要修改吗？
//    请对比 Java 中把 `public String title;` 改成 `private` + `getTitle()`/`setTitle()` 的影响。
// 3. [实战题] 设计一个 `Rectangle` 类，内部只存储 `left`、`top`、`width`、`height` 四个字段，
//    通过显式 getter 和 setter 实现 `right` 和 `bottom` 两个联动属性（修改 `right` 时自动调整 `left`）。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - 响应式状态管理（`ChangeNotifier` / `ValueNotifier`）：在 setter 中检测新旧值是否变化，
//   仅当 `_value != newValue` 时更新并调用 `notifyListeners()`，避免无谓的 UI 重建。
// - 布局几何类：`Rect`（`right`、`bottom`、`center`）、`Size`（`aspectRatio`、`shortestSide`）、
//   `MediaQueryData`（`orientation`）全部大量使用计算属性 getter，让 UI 布局代码极度精炼。
// ============================================================================
