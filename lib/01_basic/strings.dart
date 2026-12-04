// ============================================================================
// 模块 01 - 基础语法：字符串（插值、多行字符串、原始字符串、StringBuffer）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 的 `String` 是由 UTF-16 代码单元（code units）组成的不可变序列（与 Java `String` 相同）。
// 但 Dart 在字符串字面量和拼接语法上比 Java 简洁得多：
// - 单引号 `'...'` 与双引号 `"..."` 等价（官方规范 `prefer_single_quotes` 推荐优先单引号）。
// - 字符串插值（String Interpolation）：`$identifier` 与 `${expression}`。
// - 多行字符串：`'''...'''` 或 `"""..."""`（类似 Java 15+ 的 Text Blocks）。
// - 原始字符串（Raw String）：`r'...'`，禁用转义字符和 `$` 插值，专治正则表达式和 Windows 路径。
// - 相邻字面量自动拼接：`'hello ' 'world'` 在编译期合并为一个字符串。
// - 高性能拼接：`StringBuffer`（等价于 Java 的 `StringBuilder`）。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 长期依赖 + 拼接或 String.format / MessageFormat
// String msg = String.format("用户 %s 共消费 %.2f 元", name, total);
//
// // 正则表达式需要双重反斜杠转义
// String regex = "\\d{4}-\\d{2}-\\d{2}";
//
// // 循环内拼接必须用 StringBuilder
// StringBuilder sb = new StringBuilder();
// for (int i = 0; i < 3; i++) {
//     sb.append(i).append(",");
// }
// String joined = sb.toString();
// ```
//
// 【Dart 写法】
// ```dart
// // 内置字符串插值，类型安全且直观
// final String msg = '用户 $name 共消费 ${total.toStringAsFixed(2)} 元';
//
// // 原始字符串 r''，正则只需单反斜杠
// const String regex = r'\d{4}-\d{2}-\d{2}';
//
// // StringBuffer 配合级联或循环使用
// final StringBuffer sb = StringBuffer();
// for (int i = 0; i < 3; i++) {
//   sb..write(i)..write(',');
// }
// final String joined = sb.toString();
// ```
//
// 【底层差异分析】
// - `String` 在 Dart 和 Java 中都是不可变对象：在循环中反复使用 `result += item` 会产生
//   $O(n^2)$ 级别的临时字符串拷贝；大批量拼接必须用 `StringBuffer` 或 `List.join()`。
// - Dart 字符串插值 `$x` 在编译期会被优化为高效的内部拼接调用，并且会自动调用 `x.toString()`。
// - Unicode 表情符号（Emoji）处理：因为底层是 UTF-16，单个 Emoji 如 `'🚀'` 的 `.length` 是 `2`
//   （代理对 surrogate pair），遍历完整 Unicode 码点可用 `.runes`，复杂字素簇（如组合 Emoji）
//   在 Flutter 中推荐使用官方 `characters` 包。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 插值规则：
//   * 单个变量直接写 `$name`，不要画蛇添足写 `${name}`（会触发 lint `unnecessary_brace_in_string_interps`）。
//   * 涉及属性访问、方法调用或运算时必须加花括号：`${user.name}`、`${a + b}`。
//   * 若需要输出字面量 `$` 符号，使用 `\$` 转义，或者使用原始字符串 `r'$100'`。
// - 多行字符串细节：开头 `'''` 后紧跟的第一个换行符会被自动忽略。
// - 常用实用方法：`trim()`、`split()`、`contains()`、`startsWith()`、`replaceAll()`、
//   `padLeft(2, '0')`（时间补零神器）、`substring()`。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示 Dart 字符串插值、多行字符串、原始字符串与 StringBuffer。
void runStringsDemo() {
  print('=== 01_basic / strings.dart ===');

  // 1) 字符串插值 `$a` 与 `${expr}`
  const String user = 'JavaDev';
  const int items = 3;
  const double unitPrice = 29.9;
  final String summary =
      '用户 $user 购买了 $items 件商品，总计 ￥${(items * unitPrice).toStringAsFixed(2)}';
  print(summary);

  // 2) 相邻字符串字面量自动拼接（适合超长文本换行）
  const String longTip =
      'Dart 允许相邻的字符串字面量 '
      '在编译期自动合并，'
      '无需写多余的 + 号。';
  print(longTip);

  // 3) 多行字符串 `'''`
  const String sql = '''
SELECT id, name, email
FROM users
WHERE status = 'ACTIVE'
ORDER BY created_at DESC;
''';
  print('多行 SQL:\n$sql');

  // 4) 原始字符串 `r''`（正则表达式与路径）
  const String windowsPath = r'C:\Users\Admin\Documents\report.txt';
  final RegExp datePattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
  print('原始路径: $windowsPath');
  print('正则匹配 2026-12-04: ${datePattern.hasMatch('2026-12-04')}');
  print('正则匹配 2026/12/04: ${datePattern.hasMatch('2026/12/04')}');

  // 5) StringBuffer 高效拼接（等价 Java StringBuilder）
  final StringBuffer csv = StringBuffer()..writeln('id,name,score');
  final List<(int, String, int)> rows = [
    (1, 'Alice', 95),
    (2, 'Bob', 88),
    (3, 'Charlie', 92),
  ];
  for (final (int id, String name, int score) in rows) {
    csv.writeln('$id,$name,$score');
  }
  print('StringBuffer 生成的 CSV:\n$csv');

  // 6) 实用方法：padLeft 与 runes
  const int hour = 9;
  const int minute = 5;
  final String formattedTime =
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  const String rocket = '🚀';
  print(
    '补零时间: $formattedTime | Emoji "$rocket" UTF-16 length=${rocket.length}, runes=${rocket.runes.length}',
  );
}

void main() => runStringsDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在 Dart 中继续写 `'Hello, ' + name + '!'`。
//   真相：官方 lint（`prefer_interpolation_to_compose_strings`）明确建议使用
//   `'Hello, $name!'`，既更易读又避免忘记 `.toString()`。
//
// 误区 2：在原始字符串 `r'...'` 里写了 `$name` 期望它被替换。
//   真相：`r''` 会禁用所有转义和插值，`$name` 会原样输出为字面文本 `$name`。
//
// 误区 3：用 `str.substring(0, 1)` 截断包含 Emoji 的用户昵称。
//   真相：Emoji 占 2 个 UTF-16 码元，按索引截断会劈开代理对产生乱码字符（``）。
//   实际项目中处理用户输入截断应使用 `characters` 包（`str.characters.take(1).toString()`）。
//
// 误区 4：在循环中频繁 `s += chunk;` 拼接大文本。
//   真相：与 Java 一样，应改用 `StringBuffer` 或先把片段放入 `List<String>` 最后 `.join()`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   给定变量 `String host = 'api.example.com';`、`int port = 443;`、`String path = '/v1/users';`，
//   使用字符串插值拼出完整 URL，并利用 `padLeft` 把 `month = 4, day = 9` 格式化为 `2026-04-09`。
//
// 练习 2（理解题）：
//   使用原始字符串 `r''` 编写一个正则表达式校验手机号（1 开头共 11 位数字）或邮箱格式，
//   对比如果不加 `r` 前缀需要多写多少反斜杠。
//
// 练习 3（实战题）：
//   编写一个函数 `String buildQueryString(Map<String, String> params)`，
//   使用 `StringBuffer`（或 `entries.map(...).join('&')`）将参数表拼接为 `k1=v1&k2=v2`
//   格式（注意对值调用 `Uri.encodeQueryComponent`）。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - UI 文本展示：`Text('共 ${items.length} 条记录')`、`Text('￥${price.toStringAsFixed(2)}')`
//   是 Flutter 页面中最高频的字符串用法。
// - 多行文案与日志：`'''...'''` 常用于协议说明、空状态提示语、调试日志模板。
// - 输入校验正则：`TextFormField` 搭配 `FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))`
//   几乎全部使用原始字符串 `r''`。
