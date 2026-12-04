/// 初级练习 Part 2（B11 ~ B20）：空安全 `?`/`??`/`?.`、类型提升、类型转换与控制流。
///
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

/// 题目编号：B11
/// 知识点：空合并运算符 `??` 与空安全调用 `?.`
/// 题目描述：返回可空字符串去除首尾空白后的长度；若为 `null` 则返回 `0`。
/// 输入输出要求：
/// - 输入：`String? text`
/// - 输出：`int`
/// 参考测试用例：
/// - `exB11SafeTrimmedLength(null) == 0`
/// - `exB11SafeTrimmedLength('  dart ') == 4`
int exB11SafeTrimmedLength(String? text) {
  throw UnimplementedError('B11 尚未作答');
}

/// 题目编号：B12
/// 知识点：空安全链式默认值 `??`
/// 题目描述：按优先级 `nickname` -> `fullName` -> `'Anonymous'` 返回显示名称（若字符串为 `null` 或去除空白后为空，则降级到下一个候选）。
/// 输入输出要求：
/// - 输入：`String? nickname`, `String? fullName`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB12ResolveDisplayName('  ', 'Alice') == 'Alice'`
/// - `exB12ResolveDisplayName(null, null) == 'Anonymous'`
String exB12ResolveDisplayName(String? nickname, String? fullName) {
  throw UnimplementedError('B12 尚未作答');
}

/// 题目编号：B13
/// 知识点：空合并赋值 `??=` 与可空 Map 查找
/// 题目描述：在配置表 `config` 中查找 `key` 对应的值；若不存在或值为 `null`，使用 `defaultValue`（注意不要修改调用方传入的原 Map，返回最终字符串即可）。
/// 输入输出要求：
/// - 输入：`Map<String, String?> config`, `String key`, `String defaultValue`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB13GetConfigValue({'env': null}, 'env', 'prod') == 'prod'`
/// - `exB13GetConfigValue({'env': 'dev'}, 'env', 'prod') == 'dev'`
String exB13GetConfigValue(
  Map<String, String?> config,
  String key,
  String defaultValue,
) {
  throw UnimplementedError('B13 尚未作答');
}

/// 题目编号：B14
/// 知识点：类型判断 `is` 与自动类型提升（Type Promotion）
/// 题目描述：接收任意 `Object?`：
/// - 若为 `null`，返回 `'null'`
/// - 若为 `int`，返回 `'int:<value * 2>'`
/// - 若为 `String`，返回 `'str:<length>'`
/// - 若为 `bool`，返回 `'bool:<true/false>'`
/// - 其他类型返回 `'other'`
/// 输入输出要求：
/// - 输入：`Object? value`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB14DescribeObject(21) == 'int:42'`
/// - `exB14DescribeObject('hi') == 'str:2'`
String exB14DescribeObject(Object? value) {
  throw UnimplementedError('B14 尚未作答');
}

/// 题目编号：B15
/// 知识点：安全数字解析与可空返回
/// 题目描述：将字符串列表中的所有元素尝试用 `int.tryParse` 解析为整数，忽略无法解析的项，返回所有成功解析整数之和。
/// 输入输出要求：
/// - 输入：`List<String> tokens`
/// - 输出：`int`
/// 参考测试用例：
/// - `exB15SumValidInts(['10', 'abc', '20', '3.5']) == 30`
int exB15SumValidInts(List<String> tokens) {
  throw UnimplementedError('B15 尚未作答');
}

/// 题目编号：B16
/// 知识点：`switch` 表达式与区间分级
/// 题目描述：根据百分制分数返回等级：
/// - `< 0` 或 `> 100` 返回 `'INVALID'`
/// - `90..100` 返回 `'A'`
/// - `80..89` 返回 `'B'`
/// - `70..79` 返回 `'C'`
/// - `60..69` 返回 `'D'`
/// - `0..59` 返回 `'F'`
/// 输入输出要求：
/// - 输入：`int score`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB16GradeScore(95) == 'A'`
/// - `exB16GradeScore(-1) == 'INVALID'`
String exB16GradeScore(int score) {
  throw UnimplementedError('B16 尚未作答');
}

/// 题目编号：B17
/// 知识点：`for` 循环与 FizzBuzz 控制流
/// 题目描述：生成 `1` 到 `n` 的 FizzBuzz 列表：3 的倍数用 `'Fizz'`，5 的倍数用 `'Buzz'`，同时是 3 和 5 的倍数用 `'FizzBuzz'`，其余用数字字符串。若 `n <= 0` 返回空列表。
/// 输入输出要求：
/// - 输入：`int n`
/// - 输出：`List<String>`
/// 参考测试用例：
/// - `exB17FizzBuzz(5) == ['1', '2', 'Fizz', '4', 'Buzz']`
List<String> exB17FizzBuzz(int n) {
  throw UnimplementedError('B17 尚未作答');
}

/// 题目编号：B18
/// 知识点：`while` 循环与数字各位之和
/// 题目描述：计算整数 `n` 各位数字之和（负数先取绝对值）。
/// 输入输出要求：
/// - 输入：`int n`
/// - 输出：`int`
/// 参考测试用例：
/// - `exB18SumDigits(1234) == 10`
/// - `exB18SumDigits(-905) == 14`
int exB18SumDigits(int n) {
  throw UnimplementedError('B18 尚未作答');
}

/// 题目编号：B19
/// 知识点：`for-in` 循环、`continue` 与 `break`
/// 题目描述：遍历整数列表，跳过所有负数，累加正数，但遇到 `0` 时立即停止遍历并返回当前累加和。
/// 输入输出要求：
/// - 输入：`List<int> numbers`
/// - 输出：`int`
/// 参考测试用例：
/// - `exB19SumUntilZero([3, -2, 5, 0, 10]) == 8`
int exB19SumUntilZero(List<int> numbers) {
  throw UnimplementedError('B19 尚未作答');
}

/// 题目编号：B20
/// 知识点：可空集合安全访问与首尾元素提取
/// 题目描述：接收可空列表 `List<int>? items`，若为 `null` 或为空列表返回 `null`；否则返回首元素与尾元素之和。
/// 输入输出要求：
/// - 输入：`List<int>? items`
/// - 输出：`int?`
/// 参考测试用例：
/// - `exB20FirstPlusLast([10, 20, 30]) == 40`
/// - `exB20FirstPlusLast([]) == null`
/// - `exB20FirstPlusLast(null) == null`
int? exB20FirstPlusLast(List<int>? items) {
  throw UnimplementedError('B20 尚未作答');
}
