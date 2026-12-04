// ============================================================================
// 模块 03 - 集合：展开运算符（`...` 与 `...?` 及不可变列表拷贝更新）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// 展开运算符（Spread Operator）用于将一个已有的 `Iterable` 或 `Map` 中的全部元素
// “平铺展开”到另一个集合字面量中：
// - `...collection`：展开非空集合的所有元素。
// - `...?nullableCollection`：空安全展开运算符——如果右侧集合为 `null`，则安全忽略（展开 0 个元素），
//   不会抛出空指针异常。
// 展开运算符同时支持 **`List`、`Set` 和 `Map`**！
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 合并多个列表并做不可变拷贝，通常需要多次 addAll 或 Stream.concat
// List<String> combined = new ArrayList<>();
// combined.add("Header");
// combined.addAll(primaryItems);
// if (extraItems != null) {
//     combined.addAll(extraItems);
// }
// combined.add("Footer");
// List<String> immutable = List.copyOf(combined);
// ```
//
// 【Dart 写法】
// ```dart
// // 一条声明式表达式完成拼接、空安全展开与浅拷贝！
// final List<String> combined = <String>[
//   'Header',
//   ...primaryItems,
//   ...?extraItems, // extraItems 为 null 时自动跳过
//   'Footer',
// ];
// ```
//
// 【底层差异分析】
// - 在 Java/Spring 后端中，大家习惯对 `ArrayList` 原地 `add`/`remove`；
//   但在 Flutter 与现代响应式状态管理（Riverpod / Bloc / Redux 风格）中，**不可变状态更新**
//   是核心范式：每次修改状态都返回一个新的列表/Map 实例，以便通过引用比较（`old != new`）
//   高效地通知监听者重建 UI。
// - `[...oldList, newItem]`、`{...oldMap, 'key': newVal}` 正是不可变更新最简洁的惯用写法。
// - 注意：展开运算符执行的是**浅拷贝（Shallow Copy）**，外层集合是全新的，但集合内部对象的
//   引用与原集合相同（若元素本身是不可变模型类，则完全安全）。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 与集合 `if` 黄金搭档：当一个条件需要插入多个元素时：
//   `if (showActions) ...['编辑', '分享', '删除']`
// - 在 `Map` 中合并与覆盖：
//   `final merged = {...defaultConfig, ...userConfig};`
//   后面的 key 会自动覆盖前面同名的 key（非常类似 JavaScript 的 `{ ...a, ...b }`）。
// - 在 `Set` 中合并去重：
//   `final allRoles = {...baseRoles, ...?extraRoles};`
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示 `...`、`...?` 以及 `if (cond) ...[...]` 组合用法。
List<String> _composeFeed({
  required List<String> pinned,
  required List<String> articles,
  List<String>? sponsored,
  required bool showFooterActions,
}) {
  return <String>[
    ...pinned,
    ...?sponsored,
    ...articles,
    if (showFooterActions) ...<String>['加载更多', '回到顶部'],
  ];
}

/// 演示不可变列表更新（追加、删除、替换），全程不修改原列表。
void _demoImmutableListUpdates() {
  const List<String> origin = ['Task-1', 'Task-2', 'Task-3'];

  // 1) 不可变追加
  final List<String> appended = <String>[...origin, 'Task-4'];

  // 2) 不可变前置插入
  final List<String> prepended = <String>['Task-0', ...origin];

  // 3) 不可变删除指定元素
  final List<String> removed = <String>[
    for (final String t in origin)
      if (t != 'Task-2') t,
  ];

  // 4) 不可变替换指定元素
  final List<String> updated = <String>[
    for (final String t in origin) t == 'Task-2' ? 'Task-2(已完成)' : t,
  ];

  print('原列表 (未变): $origin');
  print('不可变追加: $appended');
  print('不可变前置: $prepended');
  print('不可变删除: $removed');
  print('不可变替换: $updated');
}

/// 演示展开运算符在 List / Set / Map 与不可变更新中的应用。
void runSpreadOperatorDemo() {
  print('=== 03_collections / spread_operator.dart ===');

  // 1) List 展开 + 空安全展开 `...?` + `if (...) ...[...]`
  final List<String> feed1 = _composeFeed(
    pinned: const ['[置顶] Dart 3 指南'],
    articles: const ['文章 A', '文章 B'],
    sponsored: null,
    showFooterActions: true,
  );
  final List<String> feed2 = _composeFeed(
    pinned: const ['[置顶] Dart 3 指南'],
    articles: const ['文章 A'],
    sponsored: const ['[推广] Flutter 实战'],
    showFooterActions: false,
  );
  print('Feed 1 (无推广, 带页脚): $feed1');
  print('Feed 2 (有推广, 无页脚): $feed2');

  // 2) Map 展开合并（后覆盖前）
  const Map<String, Object> defaultTheme = {
    'mode': 'light',
    'fontSize': 14,
    'primaryColor': 'blue',
  };
  const Map<String, Object> userOverride = {'mode': 'dark', 'fontSize': 16};
  final Map<String, Object> effectiveTheme = <String, Object>{
    ...defaultTheme,
    ...userOverride,
  };
  print('合并后的主题配置: $effectiveTheme');

  // 3) 不可变列表更新全套演示
  _demoImmutableListUpdates();
}

void main() => runSpreadOperatorDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在非空集合上习惯性写 `...?nonNullList`。
//   真相：分析器会直接报 `invalid_null_aware_operator` / `dead_null_aware_expression` 警告！
//   只有集合本身是可空类型（`List<T>?`）时才用 `...?`，非空集合直接用 `...`。
//
// 误区 2：以为 `[...list]` 是深拷贝（Deep Copy）。
//   真相：它是浅拷贝。如果 `list` 里装的是可变对象（如 `Map` 或非 `final` 字段的类），
//   修改新列表里对象的内部属性，原列表也会跟着变。不可变状态要求元素类自身也设计为不可变。
//
// 误区 3：忘记 `...` 只能用在集合字面量（`[...]`、`{...}`）内部，不能像 JS 那样用于函数实参展开。
//   真相：Dart **不支持** JS 风格的 `fn(...args)` 参数展开调用！
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写函数 `List<String> mergeTags(List<String> requiredTags, List<String>? optionalTags)`，
//   使用 `...` 和 `...?` 合并两份标签并去重（提示：直接展开到 `Set` 再 `.toList()`）。
//
// 练习 2（理解题）：
//   给定一个不可变配置 `Map<String, int> base = {'timeout': 30, 'retries': 3}`，
//   编写函数返回“把 `retries` 改为 `5` 且新增 `maxConnections: 10`”的新 Map，
//   同时验证原 `base` 未被修改。
//
// 练习 3（实战题）：
//   为一个待办清单状态类 `TodoState`（包含 `final List<String> todos`）编写三个纯方法：
//   `TodoState addTodo(String item)`、`TodoState removeTodoAt(int index)`、
//   `TodoState reorderFirstToLast()`，全部使用展开运算符返回新的不可变 `TodoState` 实例。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - **状态管理不可变更新**（Riverpod `Notifier` / Bloc `Cubit`）：
//   `state = [...state, newTodo];` 或 `state = {...state, id: updatedModel};`
//   是最标准的状态发射写法。
// - **多子组件条件组插入**：在 `Column` / `Row` 中需要按条件同时插入标题和分割线时：
//   ```dart
//   Column(
//     children: [
//       if (hasHeader) ...[
//         const SectionHeader(title: '推荐'),
//         const Divider(),
//       ],
//       ...items.map((e) => ItemCard(e)),
//     ],
//   )
//   ```
