// ============================================================================
// 05_advanced / patterns.dart
// 主题：模式匹配（Patterns，Dart 3.0+）：解构、JSON 解析、关系模式与守卫
// ============================================================================
//
// 【1. 知识点说明】
// Patterns（模式匹配）是 **Dart 3.0** 的另一大核心特性，它将“类型/结构匹配”与“变量解构”合二为一：
//   - 匹配（Matching）：判断一个值是否符合某种形状、类型、常量或数值范围；
//   - 解构（Destructuring）：在匹配成功的同时，直接把内部字段提取成强类型的局部变量。
//
// 【2. Java 对照】
// ┌────────────────────────────────────┬──────────────────────────────────────┐
// │ Java (17 / 21)                     │ Dart (3.0+)                          │
// ├────────────────────────────────────┼──────────────────────────────────────┤
// │ `if (obj instanceof Point(int x,y))`│ `if (obj case _Point(:final x, :final y))`│
// │ `switch` + `when` 守卫（Java 21）   │ `switch` 表达式/语句 + `when` 守卫    │
// │ 不支持原生 List/Map 字面量解构      │ 原生支持 `[a, b, ...rest]` 与 `{'k': v}`│
// │ 不支持关系模式（`< 60`）            │ 原生支持 `< 60`, `>= 90 && <= 100`    │
// └────────────────────────────────────┴──────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) 解构赋值与变量交换：
//    `var (a, b) = (1, 2); (a, b) = (b, a);`（无需临时变量即可交换）。
// 2) 列表模式（List Pattern）与剩余元素（Rest Element）：
//    `final [first, second, ...rest] = numbers;`
// 3) Map 模式（JSON 安全解构）：
//    `if (json case {'user': {'name': String name, 'roles': [String primaryRole, ...]}})`
//    一条语句同时完成 Key 存在性检查、非空检查、嵌套类型检查与变量提取！
// 4) 对象模式（Object Pattern）：
//    `_Order(amount: >= 100, isVip: true)` 直接匹配类的 getter 属性。
// 5) 关系模式（Relational Pattern）与逻辑组合（`&&` / `||`）：
//    `>= 90 && <= 100 => '优秀'`。
// 6) `when` 守卫子句（Guard Clause）：
//    在模式匹配通过后，附加任意布尔表达式做二次过滤，如 `case _Order(:final amount) when amount > 500:`。

class _Order {
  const _Order({
    required this.id,
    required this.amount,
    required this.isVip,
    required this.couponCode,
  });

  final String id;
  final double amount;
  final bool isVip;
  final String? couponCode;
}

/// 关系模式 + switch 表达式：成绩分级
String _gradeLabel(int score) => switch (score) {
  < 0 || > 100 => '非法分数',
  >= 90 => 'A（优秀）',
  >= 80 => 'B（良好）',
  >= 60 => 'C（及格）',
  _ => 'D（不及格）',
};

/// 对象模式 + when 守卫：订单折扣策略
String _evaluateDiscount(_Order order) => switch (order) {
  _Order(isVip: true, amount: >= 500) => 'VIP 大额订单：立减 100 元',
  _Order(couponCode: final String code, :final double amount)
      when code.startsWith('NEW') && amount >= 100 =>
    '新人券（$code）生效：立减 30 元',
  _Order(amount: >= 200) => '满 200 减 20 元',
  _ => '暂无满减优惠',
};

/// Map/List 模式：类型安全地解析嵌套 JSON（无需任何强制类型转换 as）
String _parseUserProfile(Object? json) {
  if (json case {
    'id': final int id,
    'profile': {
      'name': final String name,
      'tags': [final String primaryTag, ...final List<Object?> otherTags],
    },
  }) {
    return '用户 #$id：$name，主标签=$primaryTag，其余标签数=${otherTags.length}';
  }
  return 'JSON 结构不符合预期：$json';
}

/// 【4. 完整运行示例】
void runPatternsDemo() {
  print('=== 05_advanced / patterns.dart ===\n');

  // 1. 解构赋值与无临时变量交换
  int left = 10;
  int right = 20;
  (left, right) = (right, left);
  print('1. 模式交换变量：left=$left, right=$right');

  // 2. List 模式与 rest 剩余元素
  final List<int> scores = <int>[98, 85, 76, 62, 54];
  final <int>[int top1, int top2, ...List<int> others] = scores;
  print('2. List 解构：top1=$top1, top2=$top2, others=$others');

  // 3. 关系模式（switch 表达式）
  print(
    '3. 关系模式评分：92 -> ${_gradeLabel(92)}, 58 -> ${_gradeLabel(58)}, 120 -> ${_gradeLabel(120)}',
  );

  // 4. 对象模式 + when 守卫
  final List<_Order> orders = <_Order>[
    const _Order(id: 'O1', amount: 680, isVip: true, couponCode: null),
    const _Order(id: 'O2', amount: 150, isVip: false, couponCode: 'NEW2026'),
    const _Order(id: 'O3', amount: 80, isVip: false, couponCode: null),
  ];
  print('4. 对象模式与 when 守卫：');
  for (final _Order o in orders) {
    print('   - ${o.id}: ${_evaluateDiscount(o)}');
  }

  // 5. if-case 嵌套 JSON 解构
  final Map<String, Object?> validJson = <String, Object?>{
    'id': 1001,
    'profile': <String, Object?>{
      'name': 'Bob',
      'tags': <String>['Flutter', 'Dart', 'Java'],
    },
  };
  final Map<String, Object?> badJson = <String, Object?>{'id': 'not_an_int'};
  print('5. if-case JSON 解构：');
  print('   - 合法数据：${_parseUserProfile(validJson)}');
  print('   - 非法数据：${_parseUserProfile(badJson)}');
}

void main() => runPatternsDemo();

// 【5. 容易犯错的地方】
// 1) 混淆 `==` 与模式中的 `:` / `when`：
//    在对象模式或 Map 模式中，字段匹配用冒号 `amount: >= 100`，而不是 `amount >= 100`。
// 2) 误以为 Map 模式要求严格匹配所有键：
//    Map 模式默认忽略 JSON 中多余的未知键（只检查声明的键是否存在）；
//    且声明的键必须存在（哪怕值为 `null`），否则匹配失败。
// 3) 在 `when` 守卫中写过多副作用逻辑：
//    守卫应当是纯布尔判断，避免修改外部状态，否则分支回退时极难排查。
// 4) 忘记处理 `List` 模式长度不匹配：
//    `final [a, b] = list;` 如果 `list.length != 2`，会在运行时抛出 `StateError`（反驳失败）。
//    不确定长度时应放在 `if (list case [final a, final b])` 中安全匹配。
//
// 【6. 动手练习（不含答案）】
// 1) 使用 `if-case` 编写一个函数解析后端返回的 JSON：`{'code': 0, 'data': {'token': 'xxx', 'expiresIn': 3600}}`，
//    提取 `token` 和 `expiresIn`；若格式不匹配或 `code != 0`，返回错误提示。
// 2) 编写一个函数使用 `switch` 表达式与 List 模式处理命令行参数 `List<String> args`：
//    - `['help']` -> 打印帮助
//    - `['get', final key]` -> 查询 key
//    - `['set', final key, final value]` -> 设置 key=value
//    - 其他 -> 提示非法命令
// 3) 定义一个 `HttpResponse(int statusCode, String body)` 类，用对象模式和 `when` 守卫分类处理：
//    2xx 且 body 非空、2xx 但 body 为空、401/403 鉴权失败、5xx 服务端异常。
//
// 【7. Flutter 应用场景】
// - 解析 REST API / WebSocket 的 `Map<String, Object?>` 响应，零 `as` 强转，彻底规避 `Null check operator` 崩溃。
// - 在 `build` 方法中配合 `if (snapshot.data case final User user)` 优雅完成非空与类型解包。
// - 配合 `switch` 表达式按屏幕宽度（`MediaQuery.sizeOf(context).width`）用关系模式 `< 600` / `< 1024` 切换响应式布局。
