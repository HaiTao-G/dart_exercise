// ============================================================================
// 05_advanced / cascade_operator.dart
// 主题：级联运算符（`..`）与空安全级联（`?..`）
// ============================================================================
//
// 【1. 知识点说明】
// 级联运算符（Cascade Notation）`..` 与空安全级联 `?..` 是 Dart 极具表现力的语法糖：
// 它允许你对**同一个对象**连续调用多个方法或修改多个属性，而**无需这些方法返回 `this`**！
// 级联表达式的最终求值结果始终是**最开始的那个接收者对象本身**（忽略中间每个方法/setter 的返回值）。
//
// 【2. Java 对照】
// ┌──────────────────────────────────────┬──────────────────────────────────────┐
// │ Java                                 │ Dart                                 │
// ├──────────────────────────────────────┼──────────────────────────────────────┤
// │ 手写 Builder 模式（`return this;`）   │ 任意普通类天生支持 `..` 级联，零改造成本 │
// │ `list.add(1); list.add(2);`（返回bool）│ `final list = <int>[]..add(1)..add(2);` │
// │ 需写 `if (obj != null) { obj.a(); }` │ `obj?..a()..b()` 短路空安全级联        │
// │ Lombok `@Builder` / `@Accessors`     │ 语言级原生支持，无需注解处理器         │
// └──────────────────────────────────────┴──────────────────────────────────────┘
// 在 Java 里，`List.add()` 返回 `boolean`，所以无法链式写 `new ArrayList<>().add(1).add(2)`；
// 而在 Dart 里，因为 `..` 忽略方法返回值并返回原对象，`<int>[]..add(1)..add(2)..sort()` 完全合法！
//
// 【3. 重点语法讲解】
// 1) 基础级联 `..`：
//    ```dart
//    final req = HttpRequestConfig()
//      ..url = 'https://api.example.com'
//      ..timeoutMs = 3000
//      ..addHeader('Authorization', 'Bearer token');
//    ```
// 2) 空安全级联 `?..`：
//    只需要在**第一个**级联操作处写 `?..`，如果左侧接收者为 `null`，整条级联链都会自动短路跳过，
//    后续的 `..` 无需重复写 `?..`！
// 3) 级联嵌套：
//    可以在属性赋值中嵌套另一个对象的级联，但建议不超过两层以保证可读性。

class _HttpRequestConfig {
  String method = 'GET';
  String url = '';
  int timeoutMs = 5000;
  final Map<String, String> headers = <String, String>{};

  /// 注意：返回类型为 void，并不是 `return this;`！
  void addHeader(String key, String value) {
    headers[key] = value;
  }

  void enableJson() {
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = 'application/json';
  }

  @override
  String toString() =>
      '_HttpRequestConfig(method: $method, url: $url, timeoutMs: $timeoutMs, headers: $headers)';
}

/// 模拟可能返回 null 的配置获取函数
_HttpRequestConfig? _maybeCreateConfig(bool enabled) {
  if (!enabled) return null;
  return _HttpRequestConfig();
}

/// 【4. 完整运行示例】
void runCascadeOperatorDemo() {
  print('=== 05_advanced / cascade_operator.dart ===\n');

  // 1. 普通对象配置：即使方法返回 void，也能像 Builder 一样优雅链式初始化
  final _HttpRequestConfig request = _HttpRequestConfig()
    ..method = 'POST'
    ..url = 'https://api.dart.dev/v1/users'
    ..timeoutMs = 3000
    ..enableJson()
    ..addHeader('X-Trace-Id', 'trace-9527');
  print('1. 对象级联配置：$request');

  // 2. 标准集合类级联：解决 Java 中 List.add / List.sort 返回 void/bool 无法链式调用的痛点
  final List<int> rawScores = <int>[42, 7, 19, 3, 25];
  rawScores
    ..add(10)
    ..remove(42)
    ..sort();
  final List<int> sortedTop = rawScores.take(3).toList();
  print('2. 集合级联操作（add -> remove -> sort -> take）：$sortedTop');

  // 3. 空安全级联 ?..（仅首个操作需要 ?..，为 null 时整链短路）
  final _HttpRequestConfig? disabledConfig = _maybeCreateConfig(false)
    ?..method = 'DELETE'
    ..url = 'https://api.dart.dev/v1/cache'
    ..addHeader('X-Reason', 'cleanup');
  print('3. 空安全级联（接收者为 null）：$disabledConfig');

  final _HttpRequestConfig? enabledConfig = _maybeCreateConfig(true)
    ?..method = 'PUT'
    ..url = 'https://api.dart.dev/v1/profile'
    ..enableJson();
  print('   空安全级联（接收者非 null）：$enabledConfig');

  // 4. StringBuffer 级联构建多行文本
  final String report =
      (StringBuffer()
            ..writeln('--- 构建摘要 ---')
            ..writeln('目标：Dart Console')
            ..write('状态：OK'))
          .toString();
  print('4. StringBuffer 级联输出：\n$report');
}

void main() => runCascadeOperatorDemo();

// 【5. 容易犯错的地方】
// 1) 把 `.` 和 `..` 混用导致返回值类型不对：
//    `final sb = StringBuffer()..write('Hi').toString();` 是错的！
//    因为 `.` 的优先级高于 `..`，上面代码实际在 `write()` 返回的 `void` 上调用了 `.toString()`。
//    正确做法是加括号：`(StringBuffer()..write('Hi')).toString()`。
// 2) 对不可变（immutable）方法误用 `..`：
//    `final s = 'hello'..toUpperCase();` 不会把 `s` 变成 `'HELLO'`！
//    因为 `String.toUpperCase()` 返回新字符串，`..` 丢弃了返回值并依然返回原 `'hello'`。
// 3) 空安全级联中给每个步骤都写 `?..`：
//    只需在第一个级联符写 `?..`，后面全部写 `..` 即可，否则会触发不必要的空判断警告。
//
// 【6. 动手练习（不含答案）】
// 1) 定义一个 `PaintStyle` 类（含 `String color`, `double strokeWidth`, `bool isAntiAlias` 字段
//    及 `void reset()` 方法），用级联运算符创建并配置一个 `PaintStyle` 实例。
// 2) 给定一个 `List<String> tags = ['dart', 'java', 'flutter', 'dart']`，
//    使用级联运算符在一条表达式内完成：添加 `'kotlin'`、移除 `'java'`、按字母排序。
// 3) 编写一个函数 `StringBuffer? appendLog(StringBuffer? buffer, String msg)`，
//    使用 `?..` 在 `buffer` 非空时追加时间戳和消息并返回 `buffer`，为空时直接返回 `null`。
//
// 【7. Flutter 应用场景】
// - **CustomPainter 绘图**：配置 `Paint` 与 `Path` 是 Flutter 中 `..` 最经典的使用场景：
//   ```dart
//   final paint = Paint()
//     ..color = Colors.blue
//     ..strokeWidth = 3.0
//     ..style = PaintingStyle.stroke;
//   ```
// - **动画控制器**：`AnimationController(vsync: this, duration: ...)..forward();`
// - **依赖注入 / 状态初始化**：`final bloc = UserBloc()..add(const LoadUserEvent());`
