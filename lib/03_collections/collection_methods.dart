// ============================================================================
// 模块 03 - 集合：高阶集合方法（where / map / expand / fold / reduce / any / every / firstWhere）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 的 `List` 和 `Set` 都继承自 `Iterable<E>`，直接内置了丰富的函数式集合操作方法，
// **无需像 Java 那样先 `.stream()` 再 `.collect(Collectors.toList())`**！
// 更关键的是，Dart 的中间操作（`where`、`map`、`expand`、`take`、`skip`）同样是
// **惰性求值（Lazy Evaluation）** 的——它们返回的只是 `Iterable`，直到你遍历它或调用
// `.toList()` / `.toSet()` / `.first` 时才会真正逐个元素计算。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java Stream API 写法】
// ```java
// List<String> names = users.stream()
//     .filter(u -> u.getAge() >= 18)
//     .map(User::getName)
//     .toList();
//
// int totalAge = users.stream()
//     .map(User::getAge)
//     .reduce(0, Integer::sum);
//
// boolean hasAdmin = users.stream().anyMatch(u -> u.isAdmin());
// ```
//
// 【Dart Iterable 写法】
// ```dart
// // 无需 .stream()！直接链式调用
// final List<String> names = users
//     .where((u) => u.age >= 18)       // 对应 Java filter
//     .map((u) => u.name)              // 对应 Java map
//     .toList();                       // 触发求值并物化为 List
//
// // fold 支持自定义初始值与不同返回类型（类似 Java 3 参数 reduce）
// final int totalAge = users.fold<int>(0, (int acc, u) => acc + u.age);
//
// final bool hasAdmin = users.any((u) => u.isAdmin); // 对应 Java anyMatch
// ```
//
// 【底层差异分析】
// - Java Stream 是**一次性消费**的（消费完再遍历会抛 `IllegalStateException`）；
//   **Dart 的惰性 `Iterable` 可以被多次遍历，但每次遍历都会重新执行整条管道！**
//   这是一个巨大的性能陷阱：如果你写 `final filtered = bigList.where(heavyPredicate);`
//   然后又访问 `filtered.length`、又访问 `filtered.first`、又 `for-in`，`heavyPredicate`
//   会被重复跑 3 遍！需要多次读取结果时，务必调用 `.toList()` 物化缓存。
// - `fold` vs `reduce` 的核心区别：
//   * `reduce((a, b) => ...)` 没有初始值，返回类型必须与元素类型相同，且**空集合直接抛 `StateError`**！
//   * `fold<R>(initialValue, (acc, element) => ...)` 有初始值，允许返回任意类型 `R`，
//     空集合直接安全返回 `initialValue`（工程中强烈优先用 `fold`）。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// Java Stream -> Dart Iterable 速查对照表：
// - `filter`       -> `where`
// - `map`          -> `map`
// - `flatMap`      -> `expand`
// - `reduce(id,fn)`-> `fold(initial, fn)`
// - `reduce(fn)`   -> `reduce(fn)`（空集合会崩溃！）
// - `anyMatch`     -> `any`
// - `allMatch`     -> `every`
// - `findFirst`    -> `firstWhere(test, orElse: () => fallback)`
// - `limit` / `skip` -> `take(n)` / `skip(n)`
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

class _Order {
  final String id;
  final double amount;
  final List<String> tags;
  final bool paid;

  const _Order({
    required this.id,
    required this.amount,
    required this.tags,
    required this.paid,
  });

  @override
  String toString() => '_Order($id, ￥$amount, paid=$paid)';
}

/// 演示 Dart 惰性 Iterable 高阶方法及与 Java Stream API 的对照。
void runCollectionMethodsDemo() {
  print('=== 03_collections / collection_methods.dart ===');

  const List<_Order> orders = [
    _Order(id: 'O-101', amount: 120.0, tags: ['book', 'tech'], paid: true),
    _Order(id: 'O-102', amount: 45.5, tags: ['snack'], paid: false),
    _Order(id: 'O-103', amount: 299.0, tags: ['tech', 'hardware'], paid: true),
    _Order(id: 'O-104', amount: 88.0, tags: ['book'], paid: true),
  ];

  // 1) where + map（惰性管道，调用 toList() 时才真正执行）
  final List<String> paidIds = orders
      .where((_Order o) => o.paid)
      .map((_Order o) => '${o.id}(￥${o.amount})')
      .toList();
  print('已支付订单: $paidIds');

  // 2) expand（对应 Java flatMap）：拍平所有订单标签并去重
  final Set<String> allTags = orders.expand((_Order o) => o.tags).toSet();
  print('所有不重复标签 (expand): $allTags');

  // 3) fold（推荐，安全处理空集合与跨类型聚合）vs reduce
  final double totalPaidAmount = orders
      .where((_Order o) => o.paid)
      .fold<double>(0.0, (double sum, _Order o) => sum + o.amount);
  print('已支付总金额 (fold): ￥${totalPaidAmount.toStringAsFixed(2)}');

  const List<int> nums = [3, 7, 2, 9];
  final int maxVal = nums.reduce((int a, int b) => a > b ? a : b);
  print('最大值 (reduce): $maxVal');

  // 4) any / every
  final bool hasUnpaid = orders.any((_Order o) => !o.paid);
  final bool allPositive = orders.every((_Order o) => o.amount > 0);
  print('是否存在未支付订单 (any): $hasUnpaid | 金额全大于 0 (every): $allPositive');

  // 5) firstWhere + orElse 安全兜底
  final _Order firstBigOrder = orders.firstWhere(
    (_Order o) => o.amount >= 500,
    orElse: () =>
        const _Order(id: 'NONE', amount: 0, tags: <String>[], paid: false),
  );
  print('首笔 >=500 订单 (firstWhere + orElse): $firstBigOrder');

  // 6) 验证惰性求值：take(1) 会在找到第一个满足条件的元素后立即短路停止
  int evalCount = 0;
  final List<String> lazyFirst = orders
      .where((_Order o) {
        evalCount++;
        return o.paid;
      })
      .map((_Order o) => o.id)
      .take(1)
      .toList();
  print('惰性短路结果: $lazyFirst (实际仅检查了 $evalCount 个元素)');
}

void main() => runCollectionMethodsDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在可能为空的列表上调用 `reduce(...)` 导致运行期 `StateError: No element`。
//   真相：除非 100% 确定列表非空，否则一律使用 `fold(initialValue, ...)`。
//
// 误区 2：忘记在 `firstWhere` 里提供 `orElse`，找不到元素时直接崩溃抛 `StateError`。
//   真相：如果允许找不到并返回 `null`，要么写循环、要么使用 `package:collection` 中的
//   `firstWhereOrNull(...)`，或使用 `where(...).firstOrNull`（Dart 3.0+ 在 `Iterable` 上
//   可通过 `package:collection` 扩展，或 `where(...).take(1)` 处理）。
//
// 误区 3：把 `list.map(...)` 的返回值直接当成 `List` 反复访问 `.length` 或下标。
//   真相：`map()` / `where()` 返回的是惰性 `Iterable`，既不支持 `[0]` 下标访问，多次遍历
//   还会重复计算！在 Flutter 中传给 `Column(children: items.map(...).toList())` 时也必须 `.toList()`。
//
// 误区 4：忽略空集合上 `every(...)` 返回 `true`（全称量词的空真性 Vacuous Truth）。
//   真相：`[].every((e) => e > 0)` 为 `true`，`[].any((e) => e > 0)` 为 `false`，与 Java 一致。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   给定 `List<int> prices = [19, 120, 45, 230, 88];`，用一条链式调用筛选出大于 50 的价格，
//   统一打 8 折，最后用 `fold` 计算折后总价。
//
// 练习 2（理解题）：
//   构造一个带 `print` 日志的 `where` 管道 `final lazy = [1, 2, 3, 4].where((n) { print('check $n'); return n.isEven; });`，
//   在不调用 `.toList()` 的情况下连续打印 `lazy.length` 和 `lazy.first`，观察日志打印次数；
//   然后对比调用 `.toList()` 后的差异。
//
// 练习 3（实战题）：
//   给定一个嵌套结构 `List<({String team, List<String> members})>`，使用 `expand`、`where`、
//   `map` 和 `toSet()` 提取所有名字长度 >= 4 且转为大写的唯一成员集合。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - 数据列表转 Widget 列表：
//   `Column(children: tabs.where((t) => t.visible).map((t) => TabItem(t)).toList())`
//   （也可以用下一节的集合 `for` 写得更直观）。
// - 购物车汇总计算：`cartItems.fold<double>(0, (sum, item) => sum + item.price * item.qty)`
//   与全选判断 `cartItems.isNotEmpty && cartItems.every((item) => item.selected)`。
