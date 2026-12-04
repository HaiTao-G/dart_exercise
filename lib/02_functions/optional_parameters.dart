// ============================================================================
// 模块 02 - 函数：可选位置参数（Optional Positional Parameters `[Type? p = default]`）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// **重要前提：Dart 不支持方法重载（Method Overloading）！**
// 你不能在同一个作用域或同一个类里定义两个同名但参数列表不同的函数。
// 为了替代 Java 中冗长的“伸缩式方法重载（Telescoping Overloads）”，Dart 提供了两种
// 原生参数机制：
// 1) **可选位置参数（本节重点）**：用方括号 `[...]` 包裹在参数列表末尾，调用时按顺序省略。
// 2) **命名参数（下一节重点）**：用花括号 `{...}` 包裹，调用时通过 `paramName: value` 传参。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 没有默认参数，只能写一堆重载方法层层转发
// public String logMessage(String msg) {
//     return logMessage(msg, "INFO", false);
// }
// public String logMessage(String msg, String level) {
//     return logMessage(msg, level, false);
// }
// public String logMessage(String msg, String level, boolean includeTime) {
//     return "[" + level + "] " + msg + (includeTime ? " @now" : "");
// }
// ```
//
// 【Dart 写法】
// ```dart
// // 一个函数搞定全部重载，默认值必须是编译期常量
// String logMessage(
//   String msg, [
//   String level = 'INFO',
//   bool includeTime = false,
// ]) {
//   final String suffix = includeTime ? ' @now' : '';
//   return '[$level] $msg$suffix';
// }
// ```
//
// 【底层差异分析】
// - 为什么 Dart 不支持方法重载？
//   因为 Dart 的函数是一等公民并且支持 Tear-off（例如直接引用 `logMessage`），如果允许
//   同名重载，Tear-off 引用函数名时就会出现二义性，且与动态调用、可选参数机制冲突。
// - 可选位置参数的约束：
//   1) 必须放在必填位置参数之后。
//   2) 同一个函数不能同时拥有可选位置参数 `[...]` 和命名参数 `{...}`。
//   3) 在健全空安全下，可选位置参数要么声明为可空类型（默认值为 `null`），要么提供编译期
//      常量默认值（如 `String level = 'INFO'`）。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 语法形式：`ReturnType fn(RequiredType a, [OptionalType? b, OptionalType c = defaultVal])`
// - 按顺序省略：如果有 `[String level = 'INFO', bool includeTime = false]`，调用方想传
//   `includeTime = true` 时，**必须**先把前面的 `level` 也传进去，不能跳过中间位置！
//   因此：
//   * 适合：1~2 个含义极其直观、有天然先后顺序的可选参数（如 `substring(start, [end])`）。
//   * 不适合：3 个以上可选参数或多个布尔开关（此时应果断使用命名参数 `{...}`）。
// - 默认值必须是编译期常量（如字面量、`const` 对象、`const []`）；如果默认值需要在运行时
//   动态计算（如 `DateTime.now()`），应把参数设为可空，在函数体内用 `??` 赋值。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示带编译期常量默认值的可选位置参数。
String _formatLog(
  String message, [
  String level = 'INFO',
  bool uppercase = false,
]) {
  final String body = uppercase ? message.toUpperCase() : message;
  return '[$level] $body';
}

/// 演示“运行时默认值”的惯用写法：参数声明为可空，函数体内用 `??` 兜底。
String _createAuditEntry(String action, [DateTime? timestamp]) {
  final DateTime effectiveTime = timestamp ?? DateTime.now();
  return '${effectiveTime.toIso8601String()} | $action';
}

/// 演示类似 `String.substring(start, [end])` 的自然位置参数设计。
List<T> _sliceList<T>(List<T> source, int start, [int? end]) {
  final int safeStart = start.clamp(0, source.length);
  final int safeEnd = (end ?? source.length).clamp(safeStart, source.length);
  return source.sublist(safeStart, safeEnd);
}

/// 演示 Dart 可选位置参数及与 Java 方法重载的对比。
void runOptionalParametersDemo() {
  print('=== 02_functions / optional_parameters.dart ===');

  // 1) 三种不同参数个数的调用，替代 Java 的 3 个重载方法
  print(_formatLog('服务启动完成'));
  print(_formatLog('磁盘空间不足', 'WARN'));
  print(_formatLog('数据库连接断开', 'ERROR', true));

  // 2) 运行时默认值（DateTime.now() 不能直接写在参数默认值位置）
  print(_createAuditEntry('USER_LOGIN'));
  print(_createAuditEntry('ORDER_PAID', DateTime.utc(2026, 12, 4, 8, 30)));

  // 3) 泛型切片：1 个或 2 个位置参数都很直观
  const List<String> letters = ['A', 'B', 'C', 'D', 'E'];
  print('从索引 2 到末尾: ${_sliceList(letters, 2)}');
  print('从索引 1 到 4: ${_sliceList(letters, 1, 4)}');
}

void main() => runOptionalParametersDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在同一个类里写两个同名方法，试图实现 Java 风格的 Overload。
//   真相：直接编译报错（`The name 'xxx' is already defined`）。
//   解法：合并为一个方法并使用可选位置参数 / 命名参数，或使用不同的命名构造函数（如 `DateTime.utc`）。
//
// 误区 2：试图把运行时表达式作为参数默认值，如 `void f([DateTime time = DateTime.now()])`。
//   真相：编译报错（`The default value of an optional parameter must be constant`）。
//   解法：写成 `[DateTime? time]`，并在函数体里写 `final actualTime = time ?? DateTime.now();`。
//
// 误区 3：试图把可选位置参数和命名参数混用在同一个函数里，如 `void f([int a = 1], {bool b = false})`。
//   真相：Dart 语法不允许同时出现 `[...]` 和 `{...}`，只能二选一。
//
// 误区 4：定义了一长串布尔型可选位置参数 `render(text, true, false, true)`。
//   真相：调用处完全看不出三个布尔值分别代表什么含义！凡是布尔开关或超过 2 个可选参数，
//   强烈建议改用命名参数 `{...}`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写函数 `String repeatText(String text, [int times = 2, String separator = ''])`，
//   将 `text` 重复 `times` 次并用 `separator` 拼接返回，测试传入 1 个、2 个、3 个参数的输出。
//
// 练习 2（理解题）：
//   编写函数 `List<int> generateRange(int end, [int start = 0, int step = 1])`，
//   生成 `[start, end)` 区间的整数列表；思考：如果调用方只想修改 `step` 而保持 `start = 0`，
//   用可选位置参数有什么不便？改用命名参数是否更好？
//
// 练习 3（实战题）：
//   将 Java 风格的 3 个重载方法 `connect(host)`、`connect(host, port)`、`connect(host, port, timeout)`
//   重构为一个 Dart 函数，其中 `port` 默认 `443`，`timeout` 默认为运行时创建的 `Duration` 或
//   `const Duration(seconds: 10)`，并验证 `const Duration` 可以直接作为编译期默认值。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - `Text(String data, {Key? key, TextStyle? style, ...})`：注意 `Text` 的第一个参数是
//   必填位置参数，其余全部是命名参数。
// - `EdgeInsets.fromLTRB(double left, double top, double right, double bottom)` 与
//   `String.substring(int start, [int? end])`、`Navigator.pop<T>(BuildContext context, [T? result])`：
//   当可选参数只有 1 个且语义不言自明时（例如 `Navigator.pop(context, savedData)` 的返回值），
//   Flutter 框架就会采用可选位置参数，让调用代码极其干脆。
