// ============================================================================
// 05_advanced / records.dart
// 主题：Records 匿名元组（Dart 3.0+）：多返回值、值相等与解构
// ============================================================================
//
// 【1. 知识点说明】
// Records（记录 / 匿名元组）是 **Dart 3.0** 引入的轻量级、不可变、匿名的复合值类型。
// 它允许你无需先定义一个专门的 DTO / Pair / Triple 类，就能把多个不同类型的值打包在一起传递或返回。
// 核心价值：
//   - 零样板代码实现函数**多返回值**；
//   - 天然具备**结构化值相等（Structural Equality）**与 `hashCode`（按字段值比较，而非引用地址）；
//   - 不可变（Immutable）且类型完全静态安全，编译期即可检查字段名与类型。
//
// 【2. Java 对照】
// ┌──────────────────────────────┬────────────────────────────────────────────┐
// │ Java                         │ Dart (3.0+)                                │
// ├──────────────────────────────┼────────────────────────────────────────────┤
// │ Java 16 `record Point(int x)`│ 具名 Record 类（仍需先声明类名）              │
// │ 无匿名元组（常借 Map.Entry /  │ `(int, int)` 或 `({int x, int y})` 匿名元组 │
// │ Apache Pair / 自定义 DTO）    │ 随用随写，零类声明成本                        │
// │ `equals`/`hashCode` 由编译器  │ 自动生成结构化 `==` 与 `hashCode`            │
// │ 为 record 生成               │ 可直接作为 `Map` Key 或 `Set` 元素           │
// └──────────────────────────────┴────────────────────────────────────────────┘
// 注意：Java 的 `record` 是“具名数据类”，而 Dart 的 `Record` 是“匿名结构化元组”（Structural Type）。
//
// 【3. 重点语法讲解】
// 1) 位置字段（Positional Fields）：
//    `(String, int) user = ('Alice', 28);` -> 通过 `user.$1`、`user.$2` 访问（从 `$1` 开始）。
// 2) 命名字段（Named Fields）：
//    `({String host, int port}) endpoint = (host: 'localhost', port: 8080);` -> 通过 `endpoint.host` 访问。
// 3) 混合字段（位置字段在前，命名字段在后）：
//    `(int, {String message}) result = (200, message: 'OK');`
// 4) 单元素位置 Record 的尾部逗号：
//    `(42,)` 才是单元素 Record；`(42)` 只是普通括号表达式 `int`。
// 5) 解构赋值（Destructuring）：
//    `final (String name, int age) = user;`
//    `final (:String host, :int port) = endpoint;`（命名字段简写语法）
// 6) 结合 `typedef` 提升可读性：
//    `typedef GeoPoint = ({double lat, double lng});`

typedef _GeoPoint = ({double lat, double lng});

/// 多返回值示例：一次遍历同时返回最小值、最大值与平均值
({int min, int max, double avg}) _computeStats(List<int> numbers) {
  if (numbers.isEmpty) {
    throw ArgumentError('列表不能为空');
  }
  int minVal = numbers.first;
  int maxVal = numbers.first;
  int sum = 0;
  for (final int n in numbers) {
    if (n < minVal) minVal = n;
    if (n > maxVal) maxVal = n;
    sum += n;
  }
  return (min: minVal, max: maxVal, avg: sum / numbers.length);
}

/// 位置 + 命名混合 Record 返回值：解析 HTTP 状态行
(int statusCode, {String reason, bool isSuccess}) _parseHttpStatus(int code) {
  return switch (code) {
    200 => (code, reason: 'OK', isSuccess: true),
    404 => (code, reason: 'Not Found', isSuccess: false),
    500 => (code, reason: 'Internal Server Error', isSuccess: false),
    _ => (code, reason: 'Unknown', isSuccess: code >= 200 && code < 300),
  };
}

/// 【4. 完整运行示例】
void runRecordsDemo() {
  print('=== 05_advanced / records.dart ===\n');

  // 1. 位置字段 Record 与解构
  const (String, int) user = ('Alice', 28);
  print('1. 位置字段访问：\$1=${user.$1}, \$2=${user.$2}');
  final (String userName, int userAge) = user;
  print('   位置解构：userName=$userName, userAge=$userAge');

  // 2. 命名字段 Record 与多返回值
  final ({int min, int max, double avg}) stats = _computeStats(<int>[
    12,
    45,
    7,
    36,
  ]);
  // 命名字段简写解构（变量名与字段名一致时使用 :varName）
  final (:int min, :int max, :double avg) = stats;
  print('2. 多返回值统计：min=$min, max=$max, avg=${avg.toStringAsFixed(1)}');

  // 3. 混合字段 Record
  final (int code, :String reason, :bool isSuccess) = _parseHttpStatus(200);
  print('3. 混合字段解构：code=$code, reason=$reason, isSuccess=$isSuccess');

  // 4. 结构化值相等（== 与 hashCode）及作为 Map Key
  final _GeoPoint p1 = (lat: 39.9042, lng: 116.4074);
  final _GeoPoint p2 = (lng: 116.4074, lat: 39.9042); // 命名字段顺序不影响类型与相等性
  print(
    '4. 值相等语义：p1 == p2 -> ${p1 == p2}（hashCode 相等：${p1.hashCode == p2.hashCode}）',
  );

  final Map<_GeoPoint, String> landmarks = <_GeoPoint, String>{p1: '北京'};
  print('   作为 Map 复合 Key 查找：landmarks[p2] = ${landmarks[p2]}');

  // 5. 单元素位置 Record 必须带尾部逗号
  const (int,) singleTuple = (42,);
  print(
    '5. 单元素 Record：value=${singleTuple.$1}, runtimeType=${singleTuple.runtimeType}',
  );
}

void main() => runRecordsDemo();

// 【5. 容易犯错的地方】
// 1) 位置字段从 `$1` 开始，不是 `$0`！写 `record.$0` 会编译报错。
// 2) 命名字段是类型签名的一部分：
//    `({int a, int b})` 与 `({int x, int y})` 是**完全不同的类型**，不能互相赋值；
//    但 `({int a, int b})` 与 `({int b, int a})` 是**相同类型**（命名字段顺序无关）。
// 3) 忽略单元素位置 Record 的尾部逗号：
//    `(10)` 的类型是 `int`，只有 `(10,)` 才是 `(int,)`。
// 4) 滥用匿名 Record 替代核心业务领域模型：
//    Record 无法定义方法、继承或实现接口；当字段超过 3~4 个或承载核心业务行为时，应回归正式的 `class`。
//
// 【6. 动手练习（不含答案）】
// 1) 编写一个函数 `(int quotient, int remainder) divide(int dividend, int divisor)`，
//    同时返回整数商和余数，并用解构赋值接收结果。
// 2) 使用 `typedef CacheKey = (String tenantId, int userId);` 定义复合键类型，
//    创建一个 `Map<CacheKey, String>`，存入两条记录后用新的 Record 字面量验证能否命中缓存。
// 3) 编写一个函数 `({bool valid, String? error}) validatePassword(String pwd)`，
//    要求长度至少 8 位且包含数字，使用命名解构读取校验结果。
//
// 【7. Flutter 应用场景】
// - `Selector<AppState, (String, int)>` / Riverpod `ref.watch(provider.select((s) => (s.title, s.count)))`：
//   利用 Record 天然的值相等（`==`），一次性精准监听多个状态字段，只有当任意字段变化时才触发 Widget 重建，
//   彻底告别手写 `Equatable` 包装类！
// - 布局计算辅助函数返回 `({double width, double height})` 或 `(Offset start, Offset end)`。
// - 页面路由 `Navigator.pop(context, (confirmed: true, note: '已核对'))` 返回多字段结果。
