// ============================================================================
// 模块 03 - 集合：集合内嵌 if / for 与 Dart 3.8+ 空安全元素（`?item`）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 允许直接在 `List`、`Set`、`Map` 字面量内部编写 **`if`（Collection if）**、
// **`for`（Collection for）** 以及 **Dart 3.8+ 空安全元素（Null-aware Elements：`?expr`）**！
// 这套语法是专为声明式 UI（尤其是 Flutter Widget 树构建）量身定制的杀手级特性，
// 让集合构建从“先建空列表再命令式 `if/for + add`”彻底进化为“单表达式声明式构建”。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 必须先创建可变 List，再写命令式 if / for 语句逐个 add
// List<String> menu = new ArrayList<>();
// menu.add("首页");
// if (isLoggedIn) {
//     menu.add("个人中心");
// } else {
//     menu.add("登录");
// }
// if (promoBanner != null) {
//     menu.add(promoBanner);
// }
// for (String tab : customTabs) {
//     menu.add("自定义:" + tab);
// }
// ```
//
// 【Dart 写法】
// ```dart
// // 声明式一步到位！直接内嵌 if/else、for 和 Dart 3.8+ 空安全元素 `?promoBanner`
// final List<String> menu = [
//   '首页',
//   if (isLoggedIn) '个人中心' else '登录',
//   ?promoBanner, // 若 promoBanner 非空则插入，为 null 则自动忽略！
//   for (final String tab in customTabs) '自定义:$tab',
// ];
// ```
//
// 【底层差异分析】
// - 相比 Java 的命令式 `add` 或 Stream `concat`，Dart 的集合 `if`/`for`/`?expr` 是在
//   语法层面直接支持的控制流元素，不仅适用于 `List`，也同样适用于 `Set` 和 `Map`
//   （Map 中甚至支持 `?key: value` 和 `key: ?value` 空安全键值对！）。
// - **Dart 3.8+ 空安全元素（Null-aware Elements）**：
//   以前写可选元素要写 `if (banner != null) banner`，现在如果 `banner` 是局部变量或任意
//   可空表达式，只需写 `?banner`——当表达式求值为 `null` 时自动跳过，非空时自动解包为
//   非空类型 `T` 加入集合，再也不用担心字段无法类型提升或重复求值！
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - Collection `if`：支持 `if (cond) elem`、`if (cond) elemA else elemB`，还支持 Dart 3 `if-case`！
// - Collection `for`：支持 `for (final x in list) ...`、传统计数 `for (int i = 0; i < n; i++) ...`，
//   并且可以与 `if` 自由嵌套：`for (final x in list) if (x > 0) x * 2`。
// - Dart 3.8+ Null-aware Elements：
//   * 列表/集合：`[?nullableItem]`、`{?nullableTag}`
//   * Map：`{'optionalKey': ?nullableValue}`（值为 `null` 时整个键值对都不会插入 Map！）
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 模拟构建页面导航菜单：演示集合内嵌 if/else、for 以及 Dart 3.8+ 空安全元素 `?item`。
List<String> _buildMenuItems({
  required bool isLoggedIn,
  required bool isAdmin,
  String? announcement,
  List<String> dynamicTabs = const <String>[],
}) {
  return <String>[
    '首页',
    // Dart 3.8+ 空安全元素：announcement 非空时才插入，为 null 时静默跳过
    ?announcement,
    // 集合内嵌 if / else
    if (isLoggedIn) '我的订单' else '立即登录',
    if (isLoggedIn && isAdmin) '后台管理',
    // 集合内嵌 for + 嵌套 if 过滤
    for (final String tab in dynamicTabs)
      if (tab.trim().isNotEmpty) '频道: ${tab.trim()}',
  ];
}

/// 演示 Map 中的集合 if/for 与 Dart 3.8+ 空安全值 `?value`。
Map<String, Object> _buildRequestHeaders({
  required String appVersion,
  String? authToken,
  String? traceId,
}) {
  return <String, Object>{
    'X-App-Version': appVersion,
    // 若 authToken 为 null，则整个 'Authorization' 键不会出现在 Map 中！
    'Authorization': ?authToken,
    'X-Trace-Id': ?traceId,
  };
}

/// 演示集合内嵌 if / for 与 Dart 3.8+ 空安全元素。
void runCollectionIfForDemo() {
  print('=== 03_collections / collection_if_for.dart ===');

  // 1) 未登录游客菜单（announcement 为 null，自动跳过）
  final List<String> guestMenu = _buildMenuItems(
    isLoggedIn: false,
    isAdmin: false,
    announcement: null,
    dynamicTabs: const ['推荐', '  ', '热门'],
  );
  print('游客菜单: $guestMenu');

  // 2) 管理员菜单（带公告）
  final List<String> adminMenu = _buildMenuItems(
    isLoggedIn: true,
    isAdmin: true,
    announcement: '系统维护公告',
    dynamicTabs: const ['监控', '审计'],
  );
  print('管理员菜单: $adminMenu');

  // 3) Map 空安全键值对（Dart 3.8+）：null 值对应的 key 自动省略
  final Map<String, Object> publicHeaders = _buildRequestHeaders(
    appVersion: '2.4.0',
  );
  final Map<String, Object> authedHeaders = _buildRequestHeaders(
    appVersion: '2.4.0',
    authToken: 'Bearer secret-token',
    traceId: 'trace-9988',
  );
  print('匿名请求头: $publicHeaders');
  print('鉴权请求头: $authedHeaders');

  // 4) 嵌套 for 生成坐标网格（类似 Python 列表推导式）
  final List<String> grid = <String>[
    for (int row = 1; row <= 2; row++)
      for (int col = 1; col <= 3; col++) '($row,$col)',
  ];
  print('嵌套 collection for 生成网格: $grid');
}

void main() => runCollectionIfForDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在集合 `if` 或 `for` 里加上花括号代码块 `if (cond) { item1, item2 }`。
//   真相：集合内的 `if`/`for` 后只能跟**单个元素**，加 `{}` 会变成 `Set` 字面量！
//   如果一个条件要插入多个元素，必须结合展开运算符：`if (cond) ...[item1, item2]`。
//
// 误区 2：用三元表达式插入空占位 `cond ? MyWidget() : SizedBox.shrink()` 而不优先用集合 `if`。
//   真相：在 `Column(children: [...])` 列表中，直接写 `if (cond) const MyWidget(),`
//   比插入多余的 `SizedBox.shrink()` 更简洁、Widget 树更浅。
//
// 误区 3：忘记 Dart 3.8+ 的 `?expr` 仅跳过 `null`，不会跳过空字符串 `''` 或 `false`。
//   真相：需要判断 `str != null && str.isNotEmpty` 时，仍应使用 `if (str != null && str.isNotEmpty) str`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写函数 `List<int> buildNumbers({required bool includeZero, required int max})`，
//   仅用一个列表字面量（内嵌 `if` 和 `for`）返回结果：若 `includeZero` 为 `true` 则包含 `0`，
//   接着依次加入 `1..max` 中的所有偶数。
//
// 练习 2（理解题）：
//   编写一个构造 HTTP 查询参数的函数 `Map<String, String> buildQuery({String? keyword, int? page, String? sort})`，
//   利用 Dart 3.8+ 的 Map 空安全值语法 `'key': ?value`（以及条件判断），确保所有为 `null`
//   的参数不会出现在返回的 Map 中。
//
// 练习 3（实战题）：
//   模拟一个 Flutter `Column` 的子节点列表构建函数 `List<String> buildProfileWidgets(...)`，
//   接收 `required String username`、`String? subtitle`、`required bool showBadge`、
//   `required List<String> skills`，用集合 `if`、`?subtitle` 和集合 `for` 一步构建出完整组件描述列表。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - **Flutter `Column` / `Row` / `Stack` 的 `children` 构建神器**：
//   ```dart
//   Column(
//     children: [
//       HeaderWidget(title: title),
//       ?subtitleWidget, // Dart 3.8+ 空安全元素，subtitleWidget 为 null 时自动省略！
//       if (isLoading) const LinearProgressIndicator(),
//       for (final item in items) ItemTile(item: item),
//     ],
//   )
//   ```
// - 相比 `items.map((e) => ItemTile(item: e)).toList()`，集合 `for` 无需调用 `.toList()`、
//   不需要额外闭包，性能更好，而且能直接在列表里无缝混排前后其他静态 Widget。
