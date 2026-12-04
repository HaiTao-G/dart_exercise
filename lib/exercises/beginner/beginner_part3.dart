/// 初级练习 Part 3（B21 ~ B30）：基础函数、可选参数、命名参数、箭头函数、闭包与高阶函数。
///
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

/// 题目编号：B21
/// 知识点：可选位置参数 `[...]` 与默认值
/// 题目描述：将字符串 `text` 重复 `times` 次并用 `separator` 连接。`times` 默认为 `2`，`separator` 默认为 `'-'`；若 `times <= 0` 返回 `''`。
/// 输入输出要求：
/// - 输入：`String text`, `[int times = 2, String separator = '-']`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB21RepeatText('ha') == 'ha-ha'`
/// - `exB21RepeatText('ha', 3, ' ') == 'ha ha ha'`
String exB21RepeatText(String text, [int times = 2, String separator = '-']) {
  throw UnimplementedError('B21 尚未作答');
}

/// 题目编号：B22
/// 知识点：命名参数 `{required ...}` 与默认值（Flutter Widget 参数风格）
/// 题目描述：格式化商品价格标签：`currency` 默认 `'¥'`，`decimals` 默认 `2`，`showSign` 默认 `false`（为 `true` 且 `amount > 0` 时在货币符号前加 `'+'`）。
/// 输入输出要求：
/// - 输入：`{required double amount, String currency = '¥', int decimals = 2, bool showSign = false}`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB22FormatPrice(amount: 19.5) == '¥19.50'`
/// - `exB22FormatPrice(amount: 5, currency: '\$', decimals: 0, showSign: true) == '+\$5'`
String exB22FormatPrice({
  required double amount,
  String currency = '¥',
  int decimals = 2,
  bool showSign = false,
}) {
  throw UnimplementedError('B22 尚未作答');
}

/// 题目编号：B23
/// 知识点：箭头函数 `=>` 与纯函数封装
/// 题目描述：将摄氏温度转换为华氏温度（`celsius * 9 / 5 + 32`）。
/// 输入输出要求：
/// - 输入：`double celsius`
/// - 输出：`double`
/// 参考测试用例：
/// - `exB23CelsiusToFahrenheit(0) == 32.0`
/// - `exB23CelsiusToFahrenheit(100) == 212.0`
double exB23CelsiusToFahrenheit(double celsius) {
  throw UnimplementedError('B23 尚未作答');
}

/// 题目编号：B24
/// 知识点：闭包（Closure）捕获可变状态
/// 题目描述：返回一个计数器闭包函数 `int Function()`：每次调用先递增 `step` 再返回新值，初始值为 `start`（首次调用返回 `start + step`）。
/// 输入输出要求：
/// - 输入：`{int start = 0, int step = 1}`
/// - 输出：`int Function()`
/// 参考测试用例：
/// - `final c = exB24CreateCounter(start: 10, step: 2); c() == 12; c() == 14;`
int Function() exB24CreateCounter({int start = 0, int step = 1}) {
  throw UnimplementedError('B24 尚未作答');
}

/// 题目编号：B25
/// 知识点：高阶函数（函数作为参数）
/// 题目描述：对整数列表中的每个元素依次应用转换函数 `transform`，返回新列表。
/// 输入输出要求：
/// - 输入：`List<int> values`, `int Function(int) transform`
/// - 输出：`List<int>`
/// 参考测试用例：
/// - `exB25MapInts([1, 2, 3], (x) => x * x) == [1, 4, 9]`
List<int> exB25MapInts(List<int> values, int Function(int) transform) {
  throw UnimplementedError('B25 尚未作答');
}

/// 题目编号：B26
/// 知识点：函数组合（Function Composition）
/// 题目描述：接收两个函数 `f` 和 `g`，返回一个新函数 `h(x) = f(g(x))`。
/// 输入输出要求：
/// - 输入：`int Function(int) f`, `int Function(int) g`
/// - 输出：`int Function(int)`
/// 参考测试用例：
/// - `exB26Compose((x) => x + 1, (x) => x * 2)(5) == 11`
int Function(int) exB26Compose(int Function(int) f, int Function(int) g) {
  throw UnimplementedError('B26 尚未作答');
}

/// 题目编号：B27
/// 知识点：柯里化（Currying）与高阶函数返回函数
/// 题目描述：返回一个校验器函数 `bool Function(int)`，用于判断传入整数是否落在闭区间 `[min, max]` 内。
/// 输入输出要求：
/// - 输入：`int min`, `int max`
/// - 输出：`bool Function(int)`
/// 参考测试用例：
/// - `final inRange = exB27RangeChecker(1, 10); inRange(5) == true; inRange(11) == false;`
bool Function(int) exB27RangeChecker(int min, int max) {
  throw UnimplementedError('B27 尚未作答');
}

/// 题目编号：B28
/// 知识点：高阶函数与自定义谓词过滤
/// 题目描述：使用传入的 `predicate` 过滤字符串列表，返回所有满足条件的元素，并保持原顺序。
/// 输入输出要求：
/// - 输入：`List<String> items`, `bool Function(String) predicate`
/// - 输出：`List<String>`
/// 参考测试用例：
/// - `exB28FilterStrings(['dart', 'java', 'go'], (s) => s.length >= 4) == ['dart', 'java']`
List<String> exB28FilterStrings(
  List<String> items,
  bool Function(String) predicate,
) {
  throw UnimplementedError('B28 尚未作答');
}

/// 题目编号：B29
/// 知识点：递归函数
/// 题目描述：计算非负整数 `n` 的阶乘（`0! == 1`）；若 `n < 0` 抛出 `ArgumentError`。
/// 输入输出要求：
/// - 输入：`int n`
/// - 输出：`int`
/// 参考测试用例：
/// - `exB29Factorial(0) == 1`
/// - `exB29Factorial(5) == 120`
int exB29Factorial(int n) {
  throw UnimplementedError('B29 尚未作答');
}

/// 题目编号：B30
/// 知识点：闭包记忆化（Memoization）
/// 题目描述：包装一个纯函数 `int Function(int) compute`，返回带缓存的新函数：对相同参数只调用一次 `compute`，后续直接返回缓存结果。
/// 输入输出要求：
/// - 输入：`int Function(int) compute`
/// - 输出：`int Function(int)`
/// 参考测试用例：
/// - 调用两次相同参数时，底层 `compute` 仅执行一次且返回值相同。
int Function(int) exB30Memoize(int Function(int) compute) {
  throw UnimplementedError('B30 尚未作答');
}
