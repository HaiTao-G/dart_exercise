/// 初级练习参考答案与解析（B01 ~ B30）。
///
/// 每道题均包含：完整可运行实现、中文核心解析、Java 对照说明。
library;

// ============================================================================
// Part 1：变量、final/const、数据类型、运算符与字符串（B01 ~ B10）
// ============================================================================

/// B01 参考答案
///
/// 解析：使用 `String.trim()` 去除首尾空白，`isEmpty` 判断空串，并通过 `$变量` 插值拼接。
/// Java 对照：Java 需要 `rawName.trim().isEmpty()` 并使用 `"Hello, " + name + "!"` 或 `String.format`。
String solB01TrimAndGreet(String rawName) {
  final String trimmed = rawName.trim();
  final String display = trimmed.isEmpty ? 'Guest' : trimmed;
  return 'Hello, $display!';
}

/// B02 参考答案
///
/// 解析：Dart 的 `/` 始终返回 `double`，整数除法必须使用 `~/`；`padLeft(2, '0')` 用于左侧补零。
/// Java 对照：Java 中 `int / int` 直接整除，格式化常用 `String.format("%02d:%02d", mins, secs)`。
String solB02FormatDuration(int totalSeconds) {
  final int minutes = totalSeconds ~/ 60;
  final int seconds = totalSeconds % 60;
  final String mm = minutes.toString().padLeft(2, '0');
  final String ss = seconds.toString().padLeft(2, '0');
  return '$mm:$ss';
}

/// B03 参考答案
///
/// 解析：`toStringAsFixed(2)` 将 `double` 四舍五入并格式化为固定 2 位小数字符串。
/// Java 对照：Java 通常使用 `String.format("%.2f", bmi)` 或 `DecimalFormat`。
String solB03FormatBmi(double weightKg, double heightMeters) {
  final double bmi = weightKg / (heightMeters * heightMeters);
  return bmi.toStringAsFixed(2);
}

/// B04 参考答案
///
/// 解析：`const` 表示编译期常量，值在编译阶段确定；`final` 表示运行期单次赋值。
/// Java 对照：Java 用 `static final double TAX_RATE = 0.13;` 表示编译期常量，Dart 明确区分 `const` 与 `final`。
String solB04PriceWithTax(double netPrice) {
  const double taxRate = 0.13;
  final double total = netPrice * (1 + taxRate);
  return '¥${total.toStringAsFixed(2)}';
}

/// B05 参考答案
///
/// 解析：利用逻辑运算符 `&&`、`||` 与取模 `%` 实现闰年判断。
/// Java 对照：布尔逻辑运算符与 Java 完全一致，但 Dart 条件表达式严格要求 `bool` 类型。
bool solB05IsLeapYear(int year) {
  return (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
}

/// B06 参考答案
///
/// 解析：使用 `substring(start, end)` 截取前 3 位与后 4 位并用插值拼接。
/// Java 对照：与 Java `String.substring(beginIndex, endIndex)` 语义一致，但 Dart 字符串插值更简洁。
String solB06MaskPhone(String phone) {
  if (phone.length < 7) {
    return phone;
  }
  final String prefix = phone.substring(0, 3);
  final String suffix = phone.substring(phone.length - 4);
  return '$prefix****$suffix';
}

/// B07 参考答案
///
/// 解析：原始字符串 `r'\'` 避免双反斜杠转义；循环或正则去除末尾多余的 `/`，但保留单独根路径 `'/'`。
/// Java 对照：Java 无原生原始字符串字面量（除文本块），替换反斜杠常需写 `"\\\\"`，容易出错。
String solB07NormalizePath(String path) {
  String normalized = path.replaceAll(r'\', '/');
  while (normalized.length > 1 && normalized.endsWith('/')) {
    normalized = normalized.substring(0, normalized.length - 1);
  }
  return normalized;
}

/// B08 参考答案
///
/// 解析：`StringBuffer` 避免循环拼接产生大量临时字符串；Dart 的 `String * int` 可直接重复字符串。
/// Java 对照：对标 Java `StringBuilder` + Java 11 的 `" ".repeat(n)`。
String solB08BuildPyramid(int rows) {
  if (rows <= 0) {
    return '';
  }
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < rows; i++) {
    final String spaces = ' ' * (rows - 1 - i);
    final String stars = '*' * (2 * i + 1);
    buffer.write('$spaces$stars');
    if (i < rows - 1) {
      buffer.write('\n');
    }
  }
  return buffer.toString();
}

/// B09 参考答案
///
/// 解析：先去除可选 `#` 前缀并校验长度为 6，再通过 `int.tryParse(str, radix: 16)` 安全解析。
/// Java 对照：Java 的 `Integer.parseInt(s, 16)` 失败会抛 `NumberFormatException`，Dart 提供非异常的 `tryParse` 返回 `int?`。
int solB09ParseHexColor(String hexColor) {
  final String cleaned = hexColor.startsWith('#')
      ? hexColor.substring(1)
      : hexColor;
  if (cleaned.length != 6) {
    return -1;
  }
  return int.tryParse(cleaned, radix: 16) ?? -1;
}

/// B10 参考答案
///
/// 解析：`num.clamp(min, max)` 返回 `num`，通过 `.toInt()` 转为 `int`；`& 1 == 0` 判断偶数。
/// Java 对照：Java 21 才新增 `Math.clamp`，老版本需手写 `Math.max(min, Math.min(max, v))`。
String solB10ClampAndParity(int value, int minVal, int maxVal) {
  final int clamped = value.clamp(minVal, maxVal).toInt();
  final String parity = (clamped & 1) == 0 ? 'even' : 'odd';
  return '$clamped:$parity';
}

// ============================================================================
// Part 2：空安全、类型提升、类型转换与控制流（B11 ~ B20）
// ============================================================================

/// B11 参考答案
///
/// 解析：链式空安全调用 `text?.trim().length` 返回 `int?`，再用 `?? 0` 提供默认值。
/// Java 对照：Java 需要 `Optional.ofNullable(text).map(String::trim).map(String::length).orElse(0)`，Dart 语法更轻量。
int solB11SafeTrimmedLength(String? text) {
  return text?.trim().length ?? 0;
}

/// B12 参考答案
///
/// 解析：提取局部辅助函数把空白串标准化为 `null`，再通过 `??` 优雅实现三级降级。
/// Java 对照：Java 常用三元运算符嵌套或 `Stream.of(...).filter(...).findFirst().orElse(...)`。
String solB12ResolveDisplayName(String? nickname, String? fullName) {
  String? nonBlank(String? value) {
    final String? trimmed = value?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  return nonBlank(nickname) ?? nonBlank(fullName) ?? 'Anonymous';
}

/// B13 参考答案
///
/// 解析：`Map` 的索引运算符 `config[key]` 返回可空类型 `String?`，配合 `??` 即可安全兜底且不修改原 Map。
/// Java 对照：Java 的 `Map.getOrDefault(key, def)` 在 key 存在但 value 为 `null` 时仍会返回 `null`！Dart 的 `config[key] ?? def` 天然规避该坑。
String solB13GetConfigValue(
  Map<String, String?> config,
  String key,
  String defaultValue,
) {
  return config[key] ?? defaultValue;
}

/// B14 参考答案
///
/// 解析：Dart 编译器对局部变量执行流敏感的类型提升（Type Promotion），`if (value is int)` 块内 `value` 自动拥有 `int` 类型，无需强转。
/// Java 对照：对标 Java 16+ 的 Pattern Matching for `instanceof`（`if (value instanceof Integer i)`），但 Dart 无需声明新变量名。
String solB14DescribeObject(Object? value) {
  if (value == null) {
    return 'null';
  }
  if (value is int) {
    return 'int:${value * 2}';
  }
  if (value is String) {
    return 'str:${value.length}';
  }
  if (value is bool) {
    return 'bool:$value';
  }
  return 'other';
}

/// B15 参考答案
///
/// 解析：遍历字符串列表并使用 `int.tryParse` 过滤合法整数进行累加。
/// Java 对照：Java 中没有 `tryParse`，必须用 `try { Integer.parseInt(s); } catch (NumberFormatException e) {}`。
int solB15SumValidInts(List<String> tokens) {
  int sum = 0;
  for (final String token in tokens) {
    final int? parsed = int.tryParse(token);
    if (parsed != null) {
      sum += parsed;
    }
  }
  return sum;
}

/// B16 参考答案
///
/// 解析：Dart 3 `switch` 表达式支持关系模式（`< 0 || > 100`、`>= 90` 等）并直接返回值，无需 `break`。
/// Java 对照：Java 14+ `switch` 表达式仅支持常量或带 `when` 守卫的类型模式，不支持直接的关系运算符模式。
String solB16GradeScore(int score) {
  return switch (score) {
    < 0 || > 100 => 'INVALID',
    >= 90 => 'A',
    >= 80 => 'B',
    >= 70 => 'C',
    >= 60 => 'D',
    _ => 'F',
  };
}

/// B17 参考答案
///
/// 解析：标准 `for` 循环结合整除判断生成列表。
/// Java 对照：与 Java `for (int i = 1; i <= n; i++)` 语法几乎一致，列表字面量 `<String>[]` 更简洁。
List<String> solB17FizzBuzz(int n) {
  if (n <= 0) {
    return <String>[];
  }
  final List<String> result = <String>[];
  for (int i = 1; i <= n; i++) {
    if (i % 15 == 0) {
      result.add('FizzBuzz');
    } else if (i % 3 == 0) {
      result.add('Fizz');
    } else if (i % 5 == 0) {
      result.add('Buzz');
    } else {
      result.add('$i');
    }
  }
  return result;
}

/// B18 参考答案
///
/// 解析：使用 `n.abs()` 取绝对值，结合 `while` 循环与 `~/`、`%` 逐位累加。
/// Java 对照：Java 用 `Math.abs(n)`，Dart 中 `abs()` 是 `num` 上的实例方法。
int solB18SumDigits(int n) {
  int remaining = n.abs();
  int sum = 0;
  while (remaining > 0) {
    sum += remaining % 10;
    remaining ~/= 10;
  }
  return sum;
}

/// B19 参考答案
///
/// 解析：`for-in` 遍历集合，`continue` 跳过负数，`break` 遇到 `0` 立即终止。
/// Java 对照：对应 Java 的增强 `for (int num : numbers)`，语义完全一致。
int solB19SumUntilZero(List<int> numbers) {
  int sum = 0;
  for (final int num in numbers) {
    if (num == 0) {
      break;
    }
    if (num < 0) {
      continue;
    }
    sum += num;
  }
  return sum;
}

/// B20 参考答案
///
/// 解析：先判空（`items == null || items.isEmpty`），类型提升后安全访问 `items.first` 与 `items.last`。
/// Java 对照：Java 21 才在 `SequencedCollection` 中引入 `getFirst()`/`getLast()`，Dart 集合原生支持 `.first` / `.last`。
int? solB20FirstPlusLast(List<int>? items) {
  if (items == null || items.isEmpty) {
    return null;
  }
  return items.first + items.last;
}

// ============================================================================
// Part 3：基础函数、可选参数、命名参数、箭头函数、闭包与高阶函数（B21 ~ B30）
// ============================================================================

/// B21 参考答案
///
/// 解析：`[int times = 2, String separator = '-']` 声明可选位置参数及默认值，配合 `List.filled` 与 `join`。
/// Java 对照：Java 不支持默认参数值，只能写 3 个重载方法（Method Overloading）互相转发。
String solB21RepeatText(String text, [int times = 2, String separator = '-']) {
  if (times <= 0) {
    return '';
  }
  return List<String>.filled(times, text).join(separator);
}

/// B22 参考答案
///
/// 解析：`{required ...}` 声明必填命名参数，其余为带默认值的可选命名参数；这是 Flutter Widget 构造器的核心风格。
/// Java 对照：Java 通常需要 Builder 模式（如 Lombok `@Builder`）才能获得类似的可读性。
String solB22FormatPrice({
  required double amount,
  String currency = '¥',
  int decimals = 2,
  bool showSign = false,
}) {
  final String sign = showSign && amount > 0 ? '+' : '';
  return '$sign$currency${amount.toStringAsFixed(decimals)}';
}

/// B23 参考答案
///
/// 解析：单表达式函数可使用 `=>` 箭头语法简写。
/// Java 对照：Java 仅 Lambda 表达式支持 `->`，普通方法不支持箭头简写。
double solB23CelsiusToFahrenheit(double celsius) => celsius * 9 / 5 + 32;

/// B24 参考答案
///
/// 解析：Dart 闭包可直接捕获并修改外层作用域的可变局部变量 `current`。
/// Java 对照：Java Lambda 只能捕获 `final` 或 effectively final 变量，若要可变计数必须借助 `AtomicInteger` 或单元素数组。
int Function() solB24CreateCounter({int start = 0, int step = 1}) {
  int current = start;
  return () {
    current += step;
    return current;
  };
}

/// B25 参考答案
///
/// 解析：函数在 Dart 中是一等公民，`int Function(int)` 即函数类型，可直接遍历调用。
/// Java 对照：Java 需要借助函数式接口 `IntUnaryOperator` 或 `Function<Integer, Integer>` 并调用 `.apply(x)`。
List<int> solB25MapInts(List<int> values, int Function(int) transform) {
  return <int>[for (final int v in values) transform(v)];
}

/// B26 参考答案
///
/// 解析：返回匿名闭包 `(int x) => f(g(x))` 实现数学意义上的函数复合。
/// Java 对照：对标 Java `Function.compose`（`f.compose(g)`）。
int Function(int) solB26Compose(int Function(int) f, int Function(int) g) {
  return (int x) => f(g(x));
}

/// B27 参考答案
///
/// 解析：外层函数捕获 `min` 与 `max`，返回特化后的谓词函数，便于传入 `List.where`。
/// Java 对照：对标返回 `IntPredicate` 的工厂方法。
bool Function(int) solB27RangeChecker(int min, int max) {
  return (int value) => value >= min && value <= max;
}

/// B28 参考答案
///
/// 解析：使用传入的 `predicate` 逐一筛选元素并收集为新列表。
/// Java 对照：对标 `items.stream().filter(predicate).toList()`。
List<String> solB28FilterStrings(
  List<String> items,
  bool Function(String) predicate,
) {
  return <String>[
    for (final String item in items)
      if (predicate(item)) item,
  ];
}

/// B29 参考答案
///
/// 解析：校验负数参数抛出 `ArgumentError`，基线条件 `n <= 1` 返回 `1`，递归计算 `n * f(n - 1)`。
/// Java 对照：对应 Java 的 `IllegalArgumentException`。
int solB29Factorial(int n) {
  if (n < 0) {
    throw ArgumentError.value(n, 'n', '阶乘参数不能为负数');
  }
  if (n <= 1) {
    return 1;
  }
  return n * solB29Factorial(n - 1);
}

/// B30 参考答案
///
/// 解析：在闭包中维护私有 `Map<int, int> cache`，通过 `putIfAbsent` 实现惰性计算与结果缓存。
/// Java 对照：对标 Java `Map.computeIfAbsent(key, compute)`。
int Function(int) solB30Memoize(int Function(int) compute) {
  final Map<int, int> cache = <int, int>{};
  return (int input) => cache.putIfAbsent(input, () => compute(input));
}
