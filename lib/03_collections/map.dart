// ============================================================================
// 模块 03 - 集合：Map（字面量、putIfAbsent、update、entries 遍历）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// `Map<K, V>` 是键值对集合。与 `Set` 一样，Dart 的默认 `Map` 字面量底层实现是
// **`LinkedHashMap`**，天然保持键的插入顺序！
// 核心特性：
// - 直接使用字面量 `{'key': value}` 创建，下标 `map[key]` 读取、`map[key] = value` 写入。
// - **空安全读取**：`map[key]` 的返回类型永远是 `V?`（因为键可能不存在），配合 `??` 极其优雅。
// - 高频原子式更新方法：`putIfAbsent`、`update`、`updateAll`、`addAll`、`removeWhere`。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// Map<String, Integer> counter = new HashMap<>();
// counter.put("apple", 1);
// int n = counter.getOrDefault("banana", 0);
//
// // Java 8+ 合并/更新计数
// counter.computeIfAbsent("orange", k -> 0);
// counter.merge("apple", 1, Integer::sum);
//
// // 遍历键值对
// for (Map.Entry<String, Integer> entry : counter.entrySet()) {
//     System.out.println(entry.getKey() + "=" + entry.getValue());
// }
// ```
//
// 【Dart 写法】
// ```dart
// final Map<String, int> counter = {'apple': 1};
// final int n = counter['banana'] ?? 0; // 无需 getOrDefault，直接 ?? 即可
//
// // Dart 的 putIfAbsent 与 update
// counter.putIfAbsent('orange', () => 0);
// counter.update('apple', (int v) => v + 1, ifAbsent: () => 1);
//
// // 遍历键值对（结合 Dart 3 解构更简洁）
// for (final MapEntry(:key, :value) in counter.entries) {
//   print('$key=$value');
// }
// ```
//
// 【底层差异分析】
// - `map[key] ?? defaultVal` 完胜 Java 的 `getOrDefault`：如果 `V` 本身是非空类型（如 `int`），
//   `map[key]` 返回 `int?`，`null` 明确代表“键不存在”。注意：如果 `V` 本身是可空类型
//   （如 `Map<String, int?>`），`map[key] == null` 既可能是键不存在，也可能是值为 `null`，
//   此时需用 `map.containsKey(key)` 区分。
// - `update(key, updateFn, ifAbsent: ...)`：如果键存在则调用 `updateFn(oldValue)` 更新；
//   如果键不存在且提供了 `ifAbsent`，则插入 `ifAbsent()` 的值；若未提供 `ifAbsent` 且键不存在，
//   则会抛出 `ArgumentError`！
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - `putIfAbsent(K key, V Function() ifAbsent)`：
//   键不存在时执行回调并存入，返回新值；键已存在时不执行回调，直接返回旧值。
//   非常适用于**分组聚合**（`Map<String, List<Item>>`）和**本地缓存**。
// - `map.entries`：返回 `Iterable<MapEntry<K, V>>`，遍历时推荐用 `for-in`（优于 `forEach`，
//   因为 `for-in` 支持 `break`、`continue`、`return` 和 `await`）。
// - `map.map((k, v) => MapEntry(newK, newV))`：转换生成一个新的 `Map`。
// - `Map.unmodifiable(other)`：创建运行期不可变 Map。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 演示 Dart Map 字面量、putIfAbsent、update、entries 遍历与分组聚合。
void runMapDemo() {
  print('=== 03_collections / map.dart ===');

  // 1) 字面量创建、下标读写与空安全兜底
  final Map<String, int> stock = {'keyboard': 12, 'mouse': 25};
  stock['monitor'] = 8;
  final int headsetCount = stock['headset'] ?? 0;
  print('当前库存: $stock | headset 库存(兜底): $headsetCount');

  // 2) update：词频统计神器（对应 Java Map.merge）
  const List<String> words = [
    'dart',
    'java',
    'dart',
    'flutter',
    'dart',
    'java',
  ];
  final Map<String, int> wordFreq = <String, int>{};
  for (final String w in words) {
    wordFreq.update(w, (int count) => count + 1, ifAbsent: () => 1);
  }
  print('词频统计: $wordFreq');

  // 3) putIfAbsent：按首字母分组（对应 Java Map.computeIfAbsent）
  const List<String> names = ['Alice', 'Alex', 'Bob', 'Bella', 'Charlie'];
  final Map<String, List<String>> grouped = <String, List<String>>{};
  for (final String name in names) {
    final String initial = name[0];
    grouped.putIfAbsent(initial, () => <String>[]).add(name);
  }
  print('按首字母分组: $grouped');

  // 4) 使用 entries + Dart 3 模式解构遍历 Map
  print('遍历 entries:');
  for (final MapEntry<String, int>(:String key, :int value)
      in wordFreq.entries) {
    print('  $key -> 出现 $value 次');
  }

  // 5) Map 转换（生成新 Map）与条件清理
  final Map<String, String> upperReport = wordFreq.map(
    (String k, int v) => MapEntry<String, String>(k.toUpperCase(), '$v次'),
  );
  print('转换后的新 Map: $upperReport');
}

void main() => runMapDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在 `update(key, ...)` 中忘记传 `ifAbsent`，导致键不存在时抛 `ArgumentError`。
//   真相：如果不确定 `key` 是否一定在 Map 中，务必提供 `ifAbsent: () => initialValue`。
//
// 误区 2：以为 `map['k']` 可以直接当作非空值参与运算，如 `map['k'] + 1`。
//   真相：`map['k']` 类型是 `int?`，直接 `+ 1` 编译报错；应写 `(map['k'] ?? 0) + 1` 或使用 `update`。
//
// 误区 3：在 `map.forEach((k, v) async { await ...; })` 中写异步操作。
//   真相：`forEach` 不会等待 `async` 回调完成！需要异步遍历 Map 时，必须使用
//   `for (final entry in map.entries) { await ...; }`。
//
// 误区 4：直接对 `jsonDecode` 返回的 `Map<String, dynamic>` 强转为 `Map<String, String>`。
//   真相：具化泛型下会抛 `TypeError`，正确做法是 `Map<String, String>.from(rawMap)`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   给定一个购物车 `Map<String, int> cart = {'apple': 2, 'milk': 1};`，编写函数
//   `void addToCart(Map<String, int> cart, String item, int qty)`，使用 `update`
//   安全累加数量；再编写 `removeFromCart` 当数量减至 `<= 0` 时将该商品移除。
//
// 练习 2（理解题）：
//   给定一组员工记录 `List<({String name, String dept})>`，使用 `putIfAbsent` 将其
//   按部门 `dept` 分组为 `Map<String, List<String>>`，并打印每个部门的人数与名单。
//
// 练习 3（实战题）：
//   实现一个函数 `Map<String, Object?> mergeConfigs(Map<String, Object?> base, Map<String, Object?> override)`，
//   返回一个合并后的新 Map（不修改原 Map，同名 key 以 `override` 为准），思考如何用
//   展开运算符 `{...base, ...override}` 一行实现。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - JSON 序列化与反序列化：`Map<String, dynamic>` / `Map<String, Object?>` 是 Dart/Flutter
//   处理 REST API JSON 数据的标准中间载体（`fromJson(Map<String, dynamic> json)` 与 `toJson()`）。
// - 路由表与状态索引：`MaterialApp(routes: <String, WidgetBuilder>{'/home': (_) => const HomePage()})`，
//   以及用 `Map<String, Item>` 按 ID 缓存实体，实现 $O(1)$ 局部更新。
