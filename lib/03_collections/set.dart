// ============================================================================
// 模块 03 - 集合：Set（LinkedHashSet 保持插入顺序、交并差集、`{}` 空 Map 陷阱）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// `Set<T>` 是不包含重复元素的集合。Dart 的 `Set` 字面量使用花括号 `{'a', 'b', 'c'}`。
// 两个对 Java 开发者来说极其重要的核心特性：
// 1) **默认保持插入顺序**：Dart 的默认 `Set` 字面量底层实现是 `LinkedHashSet`（不是无序的
//    `HashSet`！），因此遍历顺序严格等于元素首次插入的顺序。
// 2) **空花括号 `{}` 陷阱**：单独的 `{}` 在没有类型上下文时，会被解析为 **`Map<dynamic, dynamic>`**，
//    而不是 `Set`！创建空 Set 必须写 `<String>{}` 或 `final Set<String> s = {};`。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 最常用的 HashSet 是无序的；想保序必须显式 new LinkedHashSet<>()
// Set<String> tags = new LinkedHashSet<>();
// tags.add("java");
// tags.add("dart");
//
// // Java 求交集/并集/差集默认是“原地修改”当前集合（retainAll/addAll/removeAll），
// // 想要不破坏原集合必须先手动拷贝一份 new HashSet<>(a)！
// Set<String> intersection = new HashSet<>(setA);
// intersection.retainAll(setB);
// ```
//
// 【Dart 写法】
// ```dart
// // 字面量默认就是 LinkedHashSet，天然保持插入顺序
// final Set<String> tags = {'java', 'dart'};
//
// // 原生提供纯函数式集合运算：intersection / union / difference，绝不修改原集合！
// final Set<String> intersection = setA.intersection(setB);
// final Set<String> union = setA.union(setB);
// final Set<String> diff = setA.difference(setB);
// ```
//
// 【底层差异分析】
// - 集合判重机制与 Java 完全一致：依赖元素的 `hashCode` 和 `operator ==`。自定义类放入
//   `Set` 时，如果不重写 `==` 和 `hashCode`，两个字段完全相同的新实例会被视为不同元素。
// - Dart 也提供 `HashSet`（无序、极致查找性能）和 `SplayTreeSet`（基于伸展树的有序集合，
//   类似 Java 的 `TreeSet`），均位于 `dart:collection` 库中。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 创建空 Set 的正确姿势：
//   * `final Set<String> empty1 = {};`（左侧有 `Set<String>` 类型声明，右侧 `{}` 推断为 Set）
//   * `final empty2 = <String>{};`（字面量带单个类型参数）
//   * 错误写法：`final empty = {};` -> 这是 `Map`！
// - `Set.add(value)` 返回 `bool`：`true` 表示新增成功，`false` 表示元素已存在。
// - `lookup(Object? object)`：在集合中查找与 `object` 相等的实际存储元素（类似规范化查表）。
// - 列表快速去重并保留原顺序：`list.toSet().toList()`（得益于 `LinkedHashSet` 保序特性）。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示 Dart Set 的保序特性、交并差集运算、快速去重与 `{}` 陷阱。
void runSetDemo() {
  print('=== 03_collections / set.dart ===');

  // 1) 空 Set 与空 Map 的类型差异
  final Set<String> emptySet = <String>{};
  final Map<String, Object?> emptyMap = <String, Object?>{};
  print('emptySet 类型: ${emptySet.runtimeType}');
  print('emptyMap 类型: ${emptyMap.runtimeType}');

  // 2) 默认 LinkedHashSet 保持插入顺序 + add 返回值
  final Set<String> skills = {'Java', 'Spring', 'Dart'};
  final bool addedFirst = skills.add('Flutter');
  final bool addedDup = skills.add('Java');
  print('skills (保持插入顺序): $skills');
  print('添加 Flutter 成功? $addedFirst | 重复添加 Java 成功? $addedDup');

  // 3) 集合交集 / 并集 / 差集（纯函数，不破坏原集合）
  const Set<String> backendSkills = {'Java', 'SQL', 'Docker', 'Dart'};
  const Set<String> mobileSkills = {'Dart', 'Flutter', 'Swift', 'Kotlin'};

  print('交集 (intersection): ${backendSkills.intersection(mobileSkills)}');
  print('并集 (union): ${backendSkills.union(mobileSkills)}');
  print('差集 (backend - mobile): ${backendSkills.difference(mobileSkills)}');

  // 4) 一行实现 List 去重且严格保留原顺序
  const List<String> rawTags = [
    'dart',
    'flutter',
    'java',
    'dart',
    'mobile',
    'java',
  ];
  final List<String> uniqueTags = rawTags.toSet().toList();
  print('原列表: $rawTags');
  print('保序去重后: $uniqueTags');
}

void main() => runSetDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：写 `final visited = {};` 以为创建了一个空 `Set`。
//   真相：在 Dart 中，`Map` 语法早于 `Set` 字面量引入，因此不带类型标注的 `{}` 永远是 `Map`！
//   务必写成 `final visited = <int>{};` 或 `final Set<int> visited = {};`。
//
// 误区 2：以为 `Set` 不能通过索引访问就尝试写 `mySet[0]`。
//   真相：`Set` 没有 `operator []`，按位置读取应使用 `mySet.elementAt(0)`（时间复杂度 $O(n)$），
//   或直接用 `for-in` 遍历。
//
// 误区 3：在 `Set` 字面量里直接写重复常量 `{'a', 'b', 'a'}`。
//   真相：Dart 分析器会直接报 `equal_elements_in_set` 警告。如果数据源可能有重复，
//   应先放在 `List` 中再调用 `.toSet()` 或 `Set.of(list)`。
//
// 误区 4：自定义对象放入 `Set` 却未重写 `operator ==` 和 `hashCode`。
//   真相：默认按引用地址判等，会导致相同业务 ID 的对象无法去重。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   给定两个权限集合 `userPermissions` 和 `requiredPermissions`，使用 `containsAll` 和
//   `difference` 判断用户是否拥有全部所需权限，若缺少权限则打印出具体缺少了哪些权限。
//
// 练习 2（理解题）：
//   定义一个 `Product` 类（字段 `final String sku` 和 `final String name`），只按 `sku`
//   重写 `operator ==` 和 `hashCode`。将两个 `sku` 相同但 `name` 不同的 `Product` 依次
//   `add` 进 `Set<Product>`，观察保留的是先加入的还是后加入的，并解释原因。
//
// 练习 3（实战题）：
//   实现一个“多选标签管理器”函数 `Set<String> toggleSelection(Set<String> current, String item)`：
//   如果 `item` 已选中则取消选中，未选中则加入选中，要求不修改原集合 `current`，返回新 `Set`。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - 多选状态管理：在批量删除列表、筛选条件 Chips（`FilterChip`）、`SegmentedButton`
//   （Flutter Material 3 的 `SegmentedButton<T>` 的 `selected` 参数类型正是 `Set<T>`！）中，
//   使用 `Set<String>` 存储选中项 ID，查询 `selectedIds.contains(id)` 仅需 $O(1)$ 时间。
// - 表单校验/权限控制：快速校验用户角色集合与页面所需角色集合的交集。
