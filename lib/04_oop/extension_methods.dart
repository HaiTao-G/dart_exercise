// ============================================================================
// 04_oop / 10. 扩展方法（Extension Methods）
// ============================================================================
//
// 【1. 知识点说明】
// 在 Java 中，如果你想给无法修改源码的第三方类或标准库类（如 `String`、`List<T>`、`DateTime`）
// 增加实用方法，唯一的办法是编写静态工具类：`StringUtils.isBlank(str)`、`CollectionUtils.isEmpty(list)`。
// 一旦嵌套多层，代码就会变成难读的洋葱式调用：`StringUtils.capitalize(StringUtils.trim(str))`。
//
// Dart 提供了 **扩展方法（Extension Methods，`extension ... on ...`）**，
// 允许你在不继承、不修改原类源码的前提下，为任意现有类型（甚至泛型类型、可空类型 `String?`）
// “挂载”新的方法、getter、setter 和运算符，让调用方像调用原生实例方法一样流式链式调用！
//
// 核心机制务必牢记：**扩展方法是编译期静态分发（Static Dispatch）**，而非运行时多态！
// 编译器本质上只是把 `str.capitalize()` 语法糖翻译成了静态方法调用 `StringX.capitalize(str)`。
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法（静态工具类，调用顺序与阅读顺序相反）：
// ```java
// public final class StringUtils {
//     private StringUtils() {}
//     public static boolean isBlank(String s) {
//         return s == null || s.trim().isEmpty();
//     }
//     public static String maskPhone(String s) {
//         return s.substring(0, 3) + "****" + s.substring(7);
//     }
// }
// // 调用方必须从内往外读：
// if (!StringUtils.isBlank(phone)) {
//     String masked = StringUtils.maskPhone(phone.trim());
// }
// ```
//
// Dart 写法（直接扩展 `String?` 和 `String`，流式从左到右阅读）：
// ```dart
// extension NullableStringX on String? {
//   bool get isBlank => this == null || this!.trim().isEmpty;
// }
//
// extension StringX on String {
//   String maskPhone() => '${substring(0, 3)}****${substring(7)}';
// }
// // 调用方像调原生方法一样自然（甚至可以对 null 调用 isBlank！）：
// if (!phone.isBlank) {
//   final masked = phone!.trim().maskPhone();
// }
// ```
//
// 底层差异分析：
// - **零运行时开销**：扩展方法不会在运行时修改目标类的虚方法表（vtable），也没有任何反射或动态代理成本，
//   编译后与普通静态工具函数完全等价。
// - **静态类型决定调用结果**：因为是静态分发，编译器完全根据变量的**声明类型（静态类型）**而非
//   运行时的实际对象类型来决定是否能找到扩展方法以及调用哪一个。
//   因此对 `dynamic` 类型变量调用扩展方法会直接抛出 `NoSuchMethodError`！
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 基本语法：
//    `extension <ExtensionName> on <TargetType> { ... }`
//    - 内部用 `this` 指代被扩展的当前实例；
//    - 扩展名若省略（匿名扩展 `extension on String`），则仅在当前 `.dart` 文件内可见；
//    - 扩展名若以 `_` 开头（`extension _PrivateX on String`），同样仅当前库可见。
// 2. 可扩展的成员类型：
//    - 方法（Method）、计算属性（Getter / Setter）、运算符（Operator）；
//    - **不能**声明实例字段（因为不能改变原对象的内存布局），但可以声明 `static const` 常量。
// 3. 泛型扩展（Generic Extensions）：
//    - `extension IterableX<T> on Iterable<T>`：为所有集合提供通用能力；
//    - 还可加类型上界约束：`extension NumIterableX<T extends num> on Iterable<T>`，
//      这样只有 `List<int>`、`List<double>` 等数值集合才能调用 `.sum` 和 `.average`！
// 4. 命名冲突解决：
//    - 当两个不同库都定义了同名扩展方法时，可以用 `import '...' hide ConflictingExt;`
//      隐藏其一，或显式包裹调用：`StringUtilsExt(str).parse()`。
// ============================================================================

/// 1. 扩展可空类型 `String?`：安全判空（即使值为 null 也能直接调用！）
extension NullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;
}

/// 2. 扩展非空 `String`：提供常用文本处理与脱敏能力（替代 Java StringUtils）
extension StringX on String {
  /// 首字母大写
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// 手机号中间四位脱敏
  String maskPhone() {
    if (length != 11) return this;
    return '${substring(0, 3)}****${substring(7)}';
  }

  /// 运算符扩展：支持用 `'*' * 3` 之外的语义，或安全解析整数
  int? toIntOrNull() => int.tryParse(trim());
}

/// 3. 泛型扩展：为任意 `Iterable<T>` 增加通用分组与安全首元素访问
extension IterableX<T> on Iterable<T> {
  /// 按键分组（类似 Java Stream 的 `Collectors.groupingBy`）
  Map<K, List<T>> groupBy<K>(K Function(T element) keySelector) {
    final Map<K, List<T>> result = <K, List<T>>{};
    for (final T item in this) {
      final K key = keySelector(item);
      (result[key] ??= <T>[]).add(item);
    }
    return result;
  }

  /// 查找首个满足条件的元素，找不到返回 null（比原生 firstWhere 更简洁）
  T? firstWhereOrNull(bool Function(T element) test) {
    for (final T item in this) {
      if (test(item)) return item;
    }
    return null;
  }
}

/// 4. 带泛型上界约束的扩展：仅对 `Iterable<num>`（int / double）生效
extension NumIterableX<T extends num> on Iterable<T> {
  double get sum => fold<double>(0.0, (double acc, T e) => acc + e);
  double get average => isEmpty ? 0.0 : sum / length;
}

/// 5. 演示“静态分发”陷阱的简单类层级
class Animal {
  const Animal();
}

class Dog extends Animal {
  const Dog();
}

extension AnimalSpeakX on Animal {
  String extSpeak() => 'Animal 扩展发声';
}

extension DogSpeakX on Dog {
  String extSpeak() => 'Dog 扩展汪汪叫';
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runExtensionMethodsDemo() {
  print('=== 10. 扩展方法（Extension Methods）===');

  // 1. 可空类型扩展：对 null 或纯空白字符串调用扩展 getter 不会 NPE！
  const List<String?> inputs = <String?>[null, '   ', 'Dart'];
  for (final String? item in inputs) {
    print('  "$item".isNullOrBlank = ${item.isNullOrBlank}');
  }

  // 2. 流式链式调用替代 Java StringUtils
  const String rawName = 'flutter';
  const String phone = '13812345678';
  print('capitalize: ${rawName.capitalize()}, maskPhone: ${phone.maskPhone()}');
  print(
    'toIntOrNull(" 42 "): ${' 42 '.toIntOrNull()}, toIntOrNull("abc"): ${'abc'.toIntOrNull()}',
  );

  // 3. 泛型扩展：groupBy 与 firstWhereOrNull
  final List<String> languages = <String>[
    'dart',
    'java',
    'kotlin',
    'go',
    'dart_ffi',
  ];
  final Map<int, List<String>> groupedByLen = languages.groupBy(
    (String lang) => lang.length,
  );
  print('按长度分组 (groupBy): $groupedByLen');
  print(
    '首个以 k 开头的语言: ${languages.firstWhereOrNull((String s) => s.startsWith('k'))}',
  );

  // 4. 受约束的数值泛型扩展
  final List<int> scores = <int>[88, 92, 79, 95];
  print(
    '成绩汇总: sum=${scores.sum}, average=${scores.average.toStringAsFixed(2)}',
  );

  // 5. 验证静态分发（极其重要！）
  const Dog realDog = Dog();
  const Animal dogAsAnimal = Dog(); // 静态类型是 Animal，运行时类型是 Dog
  print('Dog 静态类型调用:    ${realDog.extSpeak()}'); // Dog 扩展汪汪叫
  print('Animal 静态类型调用: ${dogAsAnimal.extSpeak()}'); // Animal 扩展发声！（静态分发！）
}

void main() => runExtensionMethodsDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 误以为扩展方法支持运行时多态：
//    如上例 `Animal dogAsAnimal = Dog(); dogAsAnimal.extSpeak();` 调用的是 `AnimalSpeakX` 而非 `DogSpeakX`！
//    如果业务需要按运行时类型动态分派，请使用类继承 `@override` 而不是扩展方法。
// 2. 对 `dynamic` 变量调用扩展方法：
//    `dynamic x = 'hello'; x.capitalize();` 编译不报错，但运行期直接抛出 `NoSuchMethodError`！
//    因为 `dynamic` 绕过了静态类型检查，编译器不知道该去哪里找扩展方法。
// 3. 试图在 `extension` 里声明实例字段：
//    `extension Foo on String { int count = 0; }` 编译报错。扩展不能给目标对象增加状态，
//    若确实需要关联临时状态，只能借助 `Expando<T>`（弱引用表）或改用包装类。
// 4. 忘记 `import` 扩展所在的文件：
//    扩展方法必须被显式导入当前文件作用域才会生效（IDE 通常可自动补全 import）。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 为 `DateTime` 编写扩展 `DateTimeX`，增加 getter `bool get isWeekend`
//    和格式化方法 `String toIsoDate()`（返回 `YYYY-MM-DD`，月份和日期不足两位补零）。
// 2. [理解题] 如果你在代码中写了 `Object s = '13812345678';`，此时能直接调用 `s.maskPhone()` 吗？
//    为什么？这说明扩展方法的解析发生在编译期还是运行期？
// 3. [实战题] 为 `List<T>` 编写泛型扩展 `ListChunkX<T> on List<T>`，实现一个 `List<List<T>> chunked(int size)`
//    方法（将列表按固定大小切分为多个子列表，例如 `[1, 2, 3, 4, 5].chunked(2)` 返回 `[[1, 2], [3, 4], [5]]`）。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - `BuildContext` 扩展（Flutter 团队标配最佳实践）：
//   ```dart
//   extension BuildContextX on BuildContext {
//     ThemeData get theme => Theme.of(this);
//     ColorScheme get colors => Theme.of(this).colorScheme;
//     Size get screenSize => MediaQuery.sizeOf(this);
//   }
//   ```
//   从此告别满屏冗长的 `Theme.of(context).colorScheme.primary`，直接写 `context.colors.primary`！
// - 布局间距语法糖：如 `extension NumSpacingX on num { SizedBox get hGap => SizedBox(width: toDouble()); }`，
//   在 `Row`/`Column` 里直接写 `16.hGap` 极大提升 UI 树可读性。
// ============================================================================
