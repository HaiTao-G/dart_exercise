// ============================================================================
// 模块 01 - 基础语法：类型转换（数字/字符串互转、tryParse、集合转换与安全强转）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 是强类型语言，不会像 JavaScript 那样做隐式字符串/数字拼接转换（例如 `'age: ' + 18`
// 在 Dart 中直接编译报错）。常见的类型转换分为三大类：
// 1) 字符串与数字互转：`int.parse` / `int.tryParse`、`double.parse` / `double.tryParse`、
//    `num.tryParse`、`toString()`、`toStringAsFixed(n)`。
// 2) 数字内部互转：`int.toDouble()`、`double.toInt()`、`round()`、`floor()`、`ceil()`。
// 3) 集合类型转换与安全强转：`cast<T>()`、`whereType<T>()`、`List<T>.from(...)`、`as` 与 `is`。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // 字符串转数字：解析失败必须 try-catch NumberFormatException
// int n = Integer.parseInt("42");
// double d = Double.parseDouble("3.14");
//
// // 数字转字符串：支持隐式拼接或 String.valueOf
// String s1 = String.valueOf(n);
// String s2 = String.format("%.2f", d);
//
// // 数值截断强转
// int truncated = (int) d;
// double widened = n; // Java 支持 int -> double 自动拓宽
// ```
//
// 【Dart 写法】
// ```dart
// // 推荐使用 tryParse，解析失败返回 null 而不是抛异常
// final int? n = int.tryParse('42');       // 42
// final int? bad = int.tryParse('abc');    // null
// final double? d = double.tryParse('3.14');
//
// // 数字转字符串：显式调用 toString 或使用字符串插值
// final String s1 = 42.toString();
// final String s2 = 3.14159.toStringAsFixed(2); // '3.14'
//
// // 数值转换：全部通过方法显式表达语义
// final int truncated = 3.9.toInt(); // 3（向零截断）
// final int rounded = 3.9.round();   // 4（四舍五入）
// final double widened = 42.toDouble();
// ```
//
// 【底层差异分析】
// - Java 的 `Integer.parseInt` 失败就抛受检/非受检异常，用异常做控制流成本高且代码臃肿；
//   Dart 提供了 `tryParse` 系列方法，天然契合空安全，配合 `??` 可以一行写出健壮的兜底逻辑。
// - Java 的泛型在运行期会被类型擦除（Type Erasure），因此 `List<Object>` 强转为
//   `List<String>` 在强转瞬间不会报错，直到取出元素时才爆 `ClassCastException`。
//   **Dart 的泛型是具化的（Reified Generics）！** 运行期完整保留泛型参数，
//   `List<Object?>` 直接 `as List<String>` 会立刻抛出 `TypeError`，必须使用
//   `List<String>.from(...)`、`whereType<String>()` 或 `.cast<String>()`。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - `int.parse(str, radix: 16)`：支持指定进制解析（如解析十六进制颜色值）。
// - `double` 转 `int` 的四种方式：
//   * `toInt()` / `truncate()`：向零截断（`-3.9.toInt() == -3`）
//   * `round()`：四舍五入（`3.5.round() == 4`）
//   * `floor()`：向下取整（`-3.1.floor() == -4`）
//   * `ceil()`：向上取整（`3.1.ceil() == 4`）
// - 集合转换三剑客：
//   * `iterable.whereType<T>()`：最安全！只保留类型匹配的元素，自动过滤掉不匹配项和 `null`。
//   * `List<T>.from(rawList)`：立即创建新列表并校验每个元素是否为 `T`，不匹配立即抛 `TypeError`。
//   * `rawList.cast<T>()`：创建一个惰性视图（不拷贝），每次读取元素时才检查类型。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示安全的 JSON 数值解析（兼容 int、double 和数字字符串）。
double _parseAmount(Object? raw, {double fallback = 0.0}) {
  if (raw is num) {
    return raw.toDouble();
  }
  if (raw is String) {
    return double.tryParse(raw.trim()) ?? fallback;
  }
  return fallback;
}

/// 演示 Dart 类型转换：数字/字符串互转、进制解析、集合转换与具化泛型。
void runTypeConversionDemo() {
  print('=== 01_basic / type_conversion.dart ===');

  // 1) String -> int / double：优先使用 tryParse
  final int parsedAge = int.tryParse('28') ?? 0;
  final int invalidAge = int.tryParse('28岁') ?? -1;
  final int hexValue = int.parse('FF', radix: 16);
  final double parsedPrice = double.tryParse('99.95') ?? 0.0;
  print(
    'parsedAge=$parsedAge, invalidAge=$invalidAge, hex(FF)=$hexValue, price=$parsedPrice',
  );

  // 2) 数字 -> String
  const double ratio = 0.87654;
  print('toStringAsFixed(2): ${ratio.toStringAsFixed(2)}');
  print('十进制 255 转 16 进制: ${255.toRadixString(16).toUpperCase()}');

  // 3) double <-> int 的精确语义
  const double sample = -3.7;
  print(
    'sample=$sample -> toInt=${sample.toInt()}, round=${sample.round()}, '
    'floor=${sample.floor()}, ceil=${sample.ceil()}',
  );

  // 4) 具化泛型下的集合安全转换
  final List<Object?> rawPayload = ['Alice', 100, null, 'Bob', true, 'Charlie'];
  final List<String> onlyStrings = rawPayload.whereType<String>().toList();
  print('whereType<String>() 过滤结果: $onlyStrings');

  final List<Object> rawScores = [90, 85, 92];
  final List<int> typedScores = List<int>.from(rawScores);
  print(
    'List<int>.from 转换结果: $typedScores (runtimeType=${typedScores.runtimeType})',
  );

  // 5) 业务场景：多态输入安全转 double
  print('parseAmount(100) = ${_parseAmount(100)}');
  print('parseAmount(" 49.9 ") = ${_parseAmount(' 49.9 ')}');
  print('parseAmount("N/A") = ${_parseAmount('N/A')}');
}

void main() => runTypeConversionDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：尝试用 `'count = ' + count` 拼接字符串和数字。
//   真相：Dart 中 `String` 的 `+` 运算符只接受 `String`，不接受 `int`。
//   必须写成 `'count = $count'`（插值会自动调用 `.toString()`）。
//
// 误区 2：直接把 `jsonDecode` 得到的 `List<dynamic>` 写成 `raw as List<String>`。
//   真相：因为 Dart 泛型是运行期具化的，`List<dynamic>` 并不是 `List<String>` 的子类型，
//   直接 `as List<String>` 会在运行期立刻抛出 `TypeError`。
//   正确写法：`raw.cast<String>().toList()` 或 `List<String>.from(raw)` 或 `raw.whereType<String>().toList()`。
//
// 误区 3：用 `int.parse` 直接解析用户输入而不做异常捕获。
//   真相：表单输入可能包含空格或非法字符，应使用 `int.tryParse(text.trim())`。
//
// 误区 4：忽略 `double.nan` 或 `double.infinity` 调用 `.toInt()` 会抛 `UnsupportedError`。
//   真相：不确定是否为有限数字时，先检查 `value.isFinite`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写函数 `int parsePort(String raw, {int defaultPort = 8080})`，使用 `int.tryParse`
//   解析端口字符串，仅当端口在 `1..65535` 范围内时返回解析值，否则返回 `defaultPort`。
//
// 练习 2（理解题）：
//   创建一个 `List<Object?> raw = ['10', 20, 'invalid', 30.5, null];`，
//   将其转换为 `List<double>`：能解析为数字的元素全部保留，无法解析的跳过。
//
// 练习 3（实战题）：
//   模拟处理后端返回的 `Map<String, Object?>`（其中 `tags` 字段是 `List<Object?>`），
//   编写函数安全提取出 `List<String>` 类型的 `tags`，并解释为什么不能直接写
//   `json['tags'] as List<String>`。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - 表单输入解析：在 `TextField` / `TextFormField` 的 `validator` 和 `onSaved` 回调中，
//   `final amount = double.tryParse(value.trim());` 是校验金额、数量、年龄的标准写法。
// - JSON 反序列化：使用 `dart:convert` 的 `jsonDecode` 后，所有集合默认是
//   `List<dynamic>` 和 `Map<String, dynamic>`，必须通过 `List<String>.from(...)`、
//   `whereType<Map<String, dynamic>>()` 或 `json_serializable` 代码生成完成类型安全转换。
// - 价格展示：`price.toStringAsFixed(2)` 常用于商品卡片价格渲染。
