/// 中级练习 Part 3（I21 ~ I30）：真泛型、泛型约束、Record、Pattern、Sealed、级联、异常处理、Future/async-await 与 Stream。
///
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

import '../exercise_models.dart';

/// 题目编号：I21
/// 知识点：真泛型（Reified Generics）与内存分页
/// 题目描述：对泛型列表 `allItems` 进行分页（`page` 从 1 开始），返回 `PageResult<T>`；若 `page < 1` 或 `pageSize <= 0` 抛出 `ArgumentError`；若页码越界则 `items` 为空列表。
/// 输入输出要求：
/// - 输入：`List<T> allItems`, `{required int page, required int pageSize}`
/// - 输出：`PageResult<T>`
/// 参考测试用例：
/// - `exI21Paginate([1, 2, 3, 4, 5], page: 2, pageSize: 2)` -> `items: [3, 4], hasMore: true`
PageResult<T> exI21Paginate<T>(
  List<T> allItems, {
  required int page,
  required int pageSize,
}) {
  throw UnimplementedError('I21 尚未作答');
}

/// 题目编号：I22
/// 知识点：泛型上界约束 `<T extends Comparable<Object>>`
/// 题目描述：返回非空列表中的最大值；若列表为空则返回 `null`。
/// 输入输出要求：
/// - 输入：`List<T> items`
/// - 输出：`T?`
/// 参考测试用例：
/// - `exI22FindMax<int>([3, 9, 2]) == 9`
/// - `exI22FindMax<String>([]) == null`
T? exI22FindMax<T extends Comparable<Object>>(List<T> items) {
  throw UnimplementedError('I22 尚未作答');
}

/// 题目编号：I23
/// 知识点：Record（命名字段记录类型）多值返回
/// 题目描述：一次遍历计算非空整数列表的最小值、最大值和平均值，以命名 Record `({int min, int max, double avg})` 返回；若列表为空抛出 `ArgumentError`。
/// 输入输出要求：
/// - 输入：`List<int> numbers`
/// - 输出：`({int min, int max, double avg})`
/// 参考测试用例：
/// - `exI23ComputeStats([2, 4, 6]) == (min: 2, max: 6, avg: 4.0)`
({int min, int max, double avg}) exI23ComputeStats(List<int> numbers) {
  throw UnimplementedError('I23 尚未作答');
}

/// 题目编号：I24
/// 知识点：Pattern 解构（Map Pattern + Guard `when`）
/// 题目描述：使用模式匹配解析 JSON Map：
/// - 若包含 `'role': 'admin'` 且 `'name': String name`，返回 `'ADMIN:$name'`
/// - 若包含 `'role': 'user'`、`'name': String name` 且 `'age': int age` 且 `age >= 18`，返回 `'ADULT:$name'`
/// - 若包含 `'role': 'user'`、`'name': String name` 且 `'age': int age` 且 `age < 18`，返回 `'MINOR:$name'`
/// - 其余情况返回 `'UNKNOWN'`
/// 输入输出要求：
/// - 输入：`Map<String, Object?> payload`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI24MatchUserRole({'role': 'admin', 'name': 'Ada'}) == 'ADMIN:Ada'`
/// - `exI24MatchUserRole({'role': 'user', 'name': 'Bob', 'age': 16}) == 'MINOR:Bob'`
String exI24MatchUserRole(Map<String, Object?> payload) {
  throw UnimplementedError('I24 尚未作答');
}

/// 题目编号：I25
/// 知识点：`sealed class` 穷举 `switch` 表达式
/// 题目描述：计算 `Shape`（`Circle`、`Rectangle`、`Triangle`）的面积（圆周率取 `3.141592653589793` 即 `math.pi`）。
/// 输入输出要求：
/// - 输入：`Shape shape`
/// - 输出：`double`
/// 参考测试用例：
/// - `exI25ShapeArea(const Rectangle(3, 4)) == 12.0`
/// - `exI25ShapeArea(const Triangle(6, 4)) == 12.0`
double exI25ShapeArea(Shape shape) {
  throw UnimplementedError('I25 尚未作答');
}

/// 题目编号：I26
/// 知识点：级联运算符 `..`
/// 题目描述：使用级联运算符构建查询字符串：对给定键值对按 key 字典序排序后，使用 `StringBuffer` 拼接为 `'k1=v1&k2=v2'` 格式。
/// 输入输出要求：
/// - 输入：`Map<String, String> params`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI26BuildQueryString({'b': '2', 'a': '1'}) == 'a=1&b=2'`
String exI26BuildQueryString(Map<String, String> params) {
  throw UnimplementedError('I26 尚未作答');
}

/// 题目编号：I27
/// 知识点：异常处理 `try / on / catch` 与自定义 `AppException`
/// 题目描述：执行传入的同步回调 `action` 并返回其结果：
/// - 若抛出 `AppException`，返回 `'APP_ERR:${e.code}'`
/// - 若抛出 `FormatException`，返回 `'FORMAT_ERR'`
/// - 若抛出其他异常，返回 `'UNKNOWN_ERR'`
/// 输入输出要求：
/// - 输入：`String Function() action`
/// - 输出：`String`
/// 参考测试用例：
/// - `exI27SafeExecute(() => throw const AppException('E01', 'bad')) == 'APP_ERR:E01'`
String exI27SafeExecute(String Function() action) {
  throw UnimplementedError('I27 尚未作答');
}

/// 题目编号：I28
/// 知识点：`Future` 与 `async / await` 串行编排
/// 题目描述：依次异步获取用户名（`fetchName()`）和积分（`fetchPoints(name)`），返回 `'<name>:<points>'`。
/// 输入输出要求：
/// - 输入：`Future<String> Function() fetchName`, `Future<int> Function(String) fetchPoints`
/// - 输出：`Future<String>`
/// 参考测试用例：
/// - `await exI28LoadUserSummary(() async => 'Tom', (n) async => 100) == 'Tom:100'`
Future<String> exI28LoadUserSummary(
  Future<String> Function() fetchName,
  Future<int> Function(String name) fetchPoints,
) async {
  throw UnimplementedError('I28 尚未作答');
}

/// 题目编号：I29
/// 知识点：`Stream` 异步生成器 `async*` 与 `yield`
/// 题目描述：创建一个异步流，从 `start` 倒数至 `1`（若 `start <= 0` 则为空流），每次发送整数后等待 `delay`。
/// 输入输出要求：
/// - 输入：`int start`, `{Duration delay = Duration.zero}`
/// - 输出：`Stream<int>`
/// 参考测试用例：
/// - `await exI29CountdownStream(3).toList() == [3, 2, 1]`
Stream<int> exI29CountdownStream(int start, {Duration delay = Duration.zero}) {
  throw UnimplementedError('I29 尚未作答');
}

/// 题目编号：I30
/// 知识点：`Stream` 操作符（`where` / `map` / `fold`）
/// 题目描述：消费整数流，仅保留正偶数并乘以 `2`，最终返回所有处理后数字的总和。
/// 输入输出要求：
/// - 输入：`Stream<int> source`
/// - 输出：`Future<int>`
/// 参考测试用例：
/// - `await exI30SumDoubledPositiveEvens(Stream.fromIterable([-2, 1, 2, 3, 4])) == 12`
Future<int> exI30SumDoubledPositiveEvens(Stream<int> source) async {
  throw UnimplementedError('I30 尚未作答');
}
