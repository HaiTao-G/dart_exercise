// ============================================================================
// 模块 03 - 集合：List（字面量、固定长度/不可变列表与 Java ArrayList/List.of 对比）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// Dart 中没有单独的原始数组（`T[]`），**`List<T>` 同时承担了 Java 中数组与 `ArrayList` 的角色**。
// 按可变性与长度特征，Dart 的 `List` 分为三类：
// 1) **可变增长列表（Growable List）**：默认字面量 `[1, 2, 3]` 或 `List.generate(..., growable: true)`，
//    等价于 Java 的 `ArrayList<T>`。
// 2) **固定长度列表（Fixed-length List）**：`List<int>.filled(5, 0)`（默认 `growable: false`），
//    可以修改已有索引的元素 `list[0] = 99`，但不能 `add`/`remove`，等价于 Java 的 `int[]` 或 `Arrays.asList(...)`。
// 3) **不可变列表（Unmodifiable List）**：`const [1, 2, 3]` 或 `List<int>.unmodifiable(source)`，
//    既不能改变长度，也不能修改任意索引的值，等价于 Java 9+ 的 `List.of(...)` / `Collections.unmodifiableList(...)`。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // 可变列表
// List<String> fruits = new ArrayList<>(Arrays.asList("apple", "banana"));
// fruits.add("cherry");
// String first = fruits.get(0);
// fruits.set(0, "apricot");
//
// // 固定长度（可改元素不可增删）
// int[] fixed = new int[5];
//
// // 不可变列表（Java 9+）
// List<String> immutable = List.of("A", "B", "C");
// ```
//
// 【Dart 写法】
// ```dart
// // 可变列表：直接字面量 + 下标运算符 []
// final List<String> fruits = ['apple', 'banana'];
// fruits.add('cherry');
// final String first = fruits[0];
// fruits[0] = 'apricot';
//
// // 固定长度列表
// final List<int> fixed = List<int>.filled(5, 0);
// fixed[0] = 42;
//
// // 不可变列表（编译期 const 或运行期 List.unmodifiable）
// const List<String> immutable = ['A', 'B', 'C'];
// ```
//
// 【底层差异分析】
// - 下标操作符重载：Dart 的 `List` 重载了 `[]` 和 `[]=` 运算符，彻底告别 Java `list.get(i)`
//   和 `list.set(i, v)` 的繁琐调用。
// - 空列表类型推断：在开启 `strict-inference: true` 时，直接写 `final list = [];` 会被
//   推断为 `List<dynamic>` 并触发严格类型告警；必须显式声明类型 `final List<String> list = [];`
//   或使用带类型参数的字面量 `final list = <String>[];`。
// - `List.filled(length, fill)` 的引用共享陷阱：如果 `fill` 是一个可变对象（如 `[]`），
//   所有槽位都会指向**同一个**列表对象！需要为每个槽位生成独立对象时必须使用 `List.generate`。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 常用属性：`length`、`isEmpty`、`isNotEmpty`、`first`、`last`、`reversed`（返回惰性 Iterable）。
// - 常用增删改查：`add`、`addAll`、`insert`、`remove`、`removeAt`、`removeWhere`、`clear`、
//   `indexOf`、`contains`、`sublist`、`sort`、`join`。
// - `List.of(iterable)` vs `List.from(iterable)`：
//   * `List.of` 要求参数静态类型匹配（类型更安全，优先使用）。
//   * `List.from` 接受任意 `Iterable<dynamic>`，在运行期逐个检查元素类型（常用于 JSON 反序列化）。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示 Dart List 的三种形态（可变、固定长度、不可变）及常用操作。
void runListDemo() {
  print('=== 03_collections / list.dart ===');

  // 1) 可变增长列表（Growable List）
  final List<String> langs = ['Java', 'Kotlin'];
  langs
    ..add('Dart')
    ..insert(0, 'C++');
  langs[1] = 'Java 21';
  print('可变列表: $langs (first=${langs.first}, last=${langs.last})');

  // 2) 固定长度列表（Fixed-length List）
  final List<int> fixed = List<int>.filled(4, 0);
  fixed[2] = 99;
  print('固定长度列表: $fixed');
  try {
    fixed.add(100);
  } on UnsupportedError catch (e) {
    print('  [预期异常] 固定长度列表调用 add(): $e');
  }

  // 3) 不可变列表（const 与 List.unmodifiable）
  const List<String> constRoles = ['ADMIN', 'EDITOR', 'VIEWER'];
  final List<String> runtimeUnmodifiable = List<String>.unmodifiable(langs);
  print('constRoles: $constRoles');
  print('runtimeUnmodifiable: $runtimeUnmodifiable');

  // 4) List.generate：避免 List.filled 共享同一个可变对象引用的陷阱
  final List<List<int>> matrix = List<List<int>>.generate(
    3,
    (int row) => List<int>.generate(3, (int col) => row * 3 + col + 1),
  );
  print('3x3 独立二维矩阵: $matrix');

  // 5) 排序与条件删除
  final List<int> scores = [72, 95, 48, 88, 60];
  scores
    ..removeWhere((int s) => s < 60)
    ..sort((int a, int b) => b.compareTo(a)); // 降序
  print('过滤并降序排序后的分数: $scores');
}

void main() => runListDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：用 `List.filled(3, <int>[])` 创建二维数组。
//   真相：3 行指向的是内存里的**同一个** `<int>[]`！修改 `grid[0].add(1)` 会导致
//   3 行同时出现 `1`。创建包含可变对象的列表请一律使用 `List.generate(3, (_) => <int>[])`。
//
// 误区 2：以为 `list.sort()` 会返回一个排好序的新列表。
//   真相：`sort()` 是原地修改（in-place），返回值为 `void`！
//   若不想破坏原列表（如 Flutter 不可变状态中），应先拷贝：`[...list]..sort()`。
//
// 误区 3：在空列表上直接访问 `list.first` 或 `list.last`。
//   真相：会直接抛出 `StateError: No element`。不确定是否非空时，请先判断 `isNotEmpty`，
//   或使用 Dart 3 标准库新增的 `list.firstOrNull` / `list.lastOrNull`（位于 `package:collection`
//   或自行判断）。
//
// 误区 4：用 `list.length == 0` 判断空列表。
//   真相：官方 lint 推荐始终使用 `list.isEmpty` / `list.isNotEmpty`（对惰性 `Iterable`
//   更是 $O(1)$ 与 $O(n)$ 的性能天壤之别）。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   创建一个包含 5 个任务名称的可变 `List<String>`，依次执行：末尾追加、索引 0 插入、
//   删除包含 `'temp'` 的元素，并打印最终长度与倒序视图（`reversed.toList()`）。
//
// 练习 2（理解题）：
//   分别用 `List.filled(3, <int>[])` 和 `List.generate(3, (_) => <int>[])` 创建两个二维列表，
//   向各自的 `[0]` 行添加元素 `99`，打印两个二维列表并解释为何结果截然不同。
//
// 练习 3（实战题）：
//   编写一个纯函数 `List<T> replaceAt<T>(List<T> source, int index, T newValue)`，
//   要求**不修改**传入的 `source` 列表，返回一个替换了指定索引元素的新不可变列表
//   （`List.unmodifiable`），并对越界索引抛出 `RangeError`。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - `ListView.builder(itemCount: items.length, itemBuilder: ...)`：几乎所有移动端信息流、
//   聊天记录、商品列表的底层数据源都是 `List<Model>`。
// - 状态管理不可变更新：在 Riverpod / Bloc / Provider 中，直接 `state.add(item)` 往往不会
//   触发 UI 刷新（因为引用未变），标准做法是返回新列表 `[...state, item]` 或 `List.unmodifiable(...)`。
