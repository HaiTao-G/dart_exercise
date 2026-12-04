/// 中级练习 Part 2（I11 ~ I20）：类、构造器、继承、抽象类、隐式接口、Mixin、factory、Getter/Setter、增强枚举与 Extension。
///
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

// I19 作答时可直接使用的公共模型（HttpStatus 等）
// ignore: unused_import
import '../exercise_models.dart';

/// 题目编号：I11
/// 知识点：类与命名构造器（Named Constructor）
/// 题目描述：解析形如 `'name:age'` 的字符串（如 `'Alice:28'`），构造对象并格式化为 `'Alice (28)'`；若格式非法或年龄无法解析为非负整数，返回 `'INVALID'`。
/// 输入输出要求：
/// - 输入：`String raw`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI11ParsePersonLabel('Alice:28') == 'Alice (28)'`
/// - `exI11ParsePersonLabel('bad') == 'INVALID'`
String exI11ParsePersonLabel(String raw) {
  throw UnimplementedError('I11 尚未作答');
}

/// 题目编号：I12
/// 知识点：初始化列表（Initializer List）与断言校验
/// 题目描述：构造一个矩形并计算其面积与周长，返回 `'area=<area>,perimeter=<perimeter>'`（整数格式）；若 `width <= 0` 或 `height <= 0`，抛出 `ArgumentError`。
/// 输入输出要求：
/// - 输入：`int width`, `int height`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI12RectangleMetrics(3, 4) == 'area=12,perimeter=14'`
String exI12RectangleMetrics(int width, int height) {
  throw UnimplementedError('I12 尚未作答');
}

/// 题目编号：I13
/// 知识点：继承（`extends`）与 `super` 参数转发
/// 题目描述：根据员工类型计算月薪：
/// - `'fulltime'`：基础月薪 `baseSalary` + 奖金 `bonus`
/// - `'contractor'`：`baseSalary`（视作时薪）* `hours`
/// - 其他类型抛出 `ArgumentError`
/// 输入输出要求：
/// - 输入：`{required String type, required double baseSalary, double bonus = 0, int hours = 0}`
/// - 输出：`double`
/// 参考测试用例：
/// - `exI13CalculatePayroll(type: 'fulltime', baseSalary: 10000, bonus: 2000) == 12000.0`
/// - `exI13CalculatePayroll(type: 'contractor', baseSalary: 200, hours: 80) == 16000.0`
double exI13CalculatePayroll({
  required String type,
  required double baseSalary,
  double bonus = 0,
  int hours = 0,
}) {
  throw UnimplementedError('I13 尚未作答');
}

/// 题目编号：I14
/// 知识点：抽象类（`abstract class`）与多态分发
/// 题目描述：模拟多种通知渠道（`'email'`、`'sms'`、`'push'`），返回格式化发送结果：
/// - `'email'` -> `'[EMAIL] to <target>: <message>'`
/// - `'sms'` -> `'[SMS] to <target>: <message>'`
/// - `'push'` -> `'[PUSH] to <target>: <message>'`
/// - 不支持的渠道抛出 `UnsupportedError`
/// 输入输出要求：
/// - 输入：`String channel`, `String target`, `String message`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI14SendNotification('email', 'a@b.com', 'Hi') == '[EMAIL] to a@b.com: Hi'`
String exI14SendNotification(String channel, String target, String message) {
  throw UnimplementedError('I14 尚未作答');
}

/// 题目编号：I15
/// 知识点：隐式接口（`implements`）与策略模式
/// 题目描述：对同一段明文 `text` 应用指定的编码策略：
/// - `'upper'`：全部转大写
/// - `'reverse'`：字符反转
/// - `'brackets'`：包裹方括号 `'<text>'` -> `'[<text>]'`
/// - 其他策略原样返回
/// 输入输出要求：
/// - 输入：`String text`, `String strategy`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI15ApplyTextStrategy('dart', 'reverse') == 'trad'`
String exI15ApplyTextStrategy(String text, String strategy) {
  throw UnimplementedError('I15 尚未作答');
}

/// 题目编号：I16
/// 知识点：`mixin` 多能力组合（`with`）
/// 题目描述：给定能力标签列表（支持 `'audit'`、`'timestamp'`），按顺序为消息添加前缀：
/// - 包含 `'timestamp'` 时添加 `'[TS]'`
/// - 包含 `'audit'` 时添加 `'[AUDIT]'`
/// （建议用 Mixin 组合行为模拟），最终返回 `'<prefixes> <message>'`（若无任何有效标签则直接返回 `message`）。
/// 输入输出要求：
/// - 输入：`String message`, `List<String> mixins`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI16ComposeWithMixins('saved', ['timestamp', 'audit']) == '[TS][AUDIT] saved'`
/// - `exI16ComposeWithMixins('saved', []) == 'saved'`
String exI16ComposeWithMixins(String message, List<String> mixins) {
  throw UnimplementedError('I16 尚未作答');
}

/// 题目编号：I17
/// 知识点：`factory` 工厂构造器与对象缓存（享元模式）
/// 题目描述：模拟日志记录器工厂：根据传入的 `names` 列表依次获取 Logger（同名返回同一实例），返回实际创建的唯一 Logger 实例数量。
/// 输入输出要求：
/// - 输入：`List<String> names`
/// - 输出：`int`
/// 参考测试用例：
/// - `exI17CountCachedLoggers(['auth', 'http', 'auth']) == 2`
int exI17CountCachedLoggers(List<String> names) {
  throw UnimplementedError('I17 尚未作答');
}

/// 题目编号：I18
/// 知识点：Getter / Setter 与私有字段封装校验
/// 题目描述：模拟银行账户从 `initialBalance` 开始依次执行一系列金额变动 `deltas`（正数存款，负数取款）：
/// - 若取款后余额会小于 `0`，拒绝该笔操作（跳过）
/// - 返回最终余额（初始余额若 `< 0` 视为 `0.0`）
/// 输入输出要求：
/// - 输入：`double initialBalance`, `List<double> deltas`
/// - 输出：`double`
/// 参考测试用例：
/// - `exI18SimulateAccount(100.0, [50.0, -200.0, -30.0]) == 120.0`
double exI18SimulateAccount(double initialBalance, List<double> deltas) {
  throw UnimplementedError('I18 尚未作答');
}

/// 题目编号：I19
/// 知识点：增强枚举（Enhanced Enum）
/// 题目描述：根据状态码 `statusCode` 查找对应的 `HttpStatus` 枚举：
/// - 若存在，返回 `'<code > <reason> (<category>)'`，其中 `category` 为 `'SUCCESS'` / `'CLIENT_ERROR'` / `'SERVER_ERROR'`
/// - 若不存在，返回 `'UNKNOWN'`
/// 输入输出要求：
/// - 输入：`int statusCode`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI19DescribeHttpStatus(200) == '200 OK (SUCCESS)'`
/// - `exI19DescribeHttpStatus(404) == '404 Not Found (CLIENT_ERROR)'`
/// - `exI19DescribeHttpStatus(999) == 'UNKNOWN'`
String exI19DescribeHttpStatus(int statusCode) {
  throw UnimplementedError('I19 尚未作答');
}

/// 题目编号：I20
/// 知识点：扩展方法（`extension ... on ...`）
/// 题目描述：为字符串提供首字母大写扩展逻辑（每个空格分隔的单词首字母大写、其余小写，多个连续空格压缩为单个空格并去除首尾空白）。
/// 输入输出要求：
/// - 输入：`String sentence`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI20ToTitleCase('  hello   DART world ') == 'Hello Dart World'`
/// - `exI20ToTitleCase('   ') == ''`
String exI20ToTitleCase(String sentence) {
  throw UnimplementedError('I20 尚未作答');
}
