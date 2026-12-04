// ============================================================================
// 05_advanced / generics.dart
// 主题：泛型（Generics）、运行时真泛型（Reified Generics）与协变陷阱
// ============================================================================
//
// 【1. 知识点说明】
// Dart 的泛型（Generics）用于编写类型安全且可复用的类、接口、方法和类型别名。
// 与 Java 最大的本质区别在于：
//   - Java 采用“类型擦除（Type Erasure）”，编译后 `List<String>` 与 `List<Integer>`
//     在 JVM 运行时都是原始类型 `List`，无法在运行时做 `obj instanceof List<String>`。
//   - Dart 采用“运行时真泛型（Reified Generics）”，泛型实参在运行时完整保留，
//     可直接通过 `list is List<String>` 或 `runtimeType` 精确判断类型。
//
// 【2. Java 对照】
// ┌──────────────────────────┬───────────────────────────────────────────────┐
// │ Java                     │ Dart                                          │
// ├──────────────────────────┼───────────────────────────────────────────────┤
// │ 类型擦除（编译期检查）     │ 真泛型 Reified（编译期 + 运行时均保留类型参数） │
// │ obj instanceof List<?>   │ obj is List<String>（可直接检查具体泛型实参）   │
// │ <T extends Comparable<T>>│ <T extends Comparable<T>>（上界约束语法一致）  │
// │ List<? extends Animal>   │ Dart 泛型默认协变（无通配符 ? extends / ? super）│
// │ new T[] 非法（擦除导致）   │ 泛型集合字面量 <T>[] 合法且在运行时携带 T        │
// └──────────────────────────┴───────────────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) 泛型类与泛型方法：
//    `class Box<T>`、`T firstOrDefault<T>(List<T> items, T fallback)`。
// 2) 泛型约束（上界）：
//    `<T extends Comparable<T>>` 限制 `T` 必须实现 `Comparable<T>`；
//    注意：默认上界是 `Object?`（允许可空类型），如果要求非空，需写 `<T extends Object>`。
// 3) 运行时真泛型（Reified Generics）：
//    `final names = <String>['Alice'];` 在运行时 `names is List<String>` 为 `true`，
//    `names is List<int>` 为 `false`。
// 4) 协变（Covariance）与运行时 `TypeError` 陷阱：
//    Dart 中所有泛型类的类型参数默认都是**协变**的：
//    `List<Dog>` 是 `List<Animal>` 的子类型（而在 Java 中 `List<Dog>` 不是 `List<Animal>` 的子类型）。
//    好处是无需写繁琐的 `? extends Animal`；
//    代价是：如果把 `List<Dog>` 当作 `List<Animal>` 传入并尝试写入一只 `Cat`，
//    编译期不会报错，但**运行时会立刻抛出 `TypeError`**（靠真泛型兜底保证堆不污染）。
//    Dart 没有声明处逆变（in/super），方法参数若需打破类型系统收窄，有 `covariant` 关键字（慎用）。

class _Animal {
  const _Animal(this.name);
  final String name;

  @override
  String toString() => '$runtimeType($name)';
}

class _Dog extends _Animal {
  const _Dog(super.name);
}

class _Cat extends _Animal {
  const _Cat(super.name);
}

/// 泛型类示例：通用分页结果容器（类似 Java Spring Data 的 `Page<T>`）
class _PageResult<T extends Object> {
  const _PageResult({
    required this.items,
    required this.total,
    required this.page,
  });

  final List<T> items;
  final int total;
  final int page;

  /// 泛型方法：将当前页数据映射为另一种类型 R
  _PageResult<R> map<R extends Object>(R Function(T item) converter) {
    return _PageResult<R>(
      items: items.map(converter).toList(),
      total: total,
      page: page,
    );
  }
}

/// 泛型约束示例：求非空列表中的最大值
T _findMax<T extends Comparable<T>>(List<T> items) {
  if (items.isEmpty) {
    throw ArgumentError('列表不能为空');
  }
  T currentMax = items.first;
  for (final T item in items.skip(1)) {
    if (item.compareTo(currentMax) > 0) {
      currentMax = item;
    }
  }
  return currentMax;
}

/// 演示真泛型在运行时的类型判定能力
String _inspectCollection(Object value) {
  if (value is List<String>) {
    return '运行时识别为 List<String>，元素数=${value.length}';
  }
  if (value is List<int>) {
    return '运行时识别为 List<int>，元素数=${value.length}';
  }
  if (value is Map<String, Object?>) {
    return '运行时识别为 Map<String, Object?>，键数=${value.length}';
  }
  return '其他类型：${value.runtimeType}';
}

/// 【4. 完整运行示例】
void runGenericsDemo() {
  print('=== 05_advanced / generics.dart ===\n');

  // 1. 泛型类与泛型方法
  final _PageResult<int> numberPage = const _PageResult<int>(
    items: <int>[10, 20, 30],
    total: 3,
    page: 1,
  );
  final _PageResult<String> labelPage = numberPage.map<String>(
    (int n) => '#$n',
  );
  print('1. 泛型类与方法映射结果：${labelPage.items}（total=${labelPage.total}）');

  // 2. 泛型约束 <T extends Comparable<T>>
  // 注意：Dart 中 int 继承自 num，而 num implements Comparable<num>（并非 Comparable<int>），
  // 因此传入 num 或 String 可直接满足 <T extends Comparable<T>>。
  final num maxScore = _findMax<num>(<num>[88, 95, 72, 99, 91]);
  final String maxWord = _findMax<String>(<String>['dart', 'java', 'flutter']);
  print('2. 泛型约束求最大值：maxScore=$maxScore, maxWord=$maxWord');

  // 3. 运行时真泛型（Reified Generics）vs Java 类型擦除
  final Object strList = <String>['Dart', 'Flutter'];
  final Object intList = <int>[1, 2, 3];
  final Object jsonMap = <String, Object?>{'id': 1, 'name': 'Alice'};
  print('3. 真泛型运行时检查：');
  print('   - ${_inspectCollection(strList)}');
  print('   - ${_inspectCollection(intList)}');
  print('   - ${_inspectCollection(jsonMap)}');

  // 4. 协变（Covariance）与运行时 TypeError 陷阱
  final List<_Dog> dogs = <_Dog>[const _Dog('旺财')];
  // Dart 允许将 List<_Dog> 直接赋值给 List<_Animal>（默认协变）
  final List<_Animal> animals = dogs;
  print('4. 协变读取安全：animals.first = ${animals.first}');

  try {
    // 编译期通过，但底层真实类型是 List<_Dog>，写入 _Cat 会在运行时立刻抛出 TypeError
    animals.add(const _Cat('咪咪'));
  } on TypeError catch (e) {
    print('   协变写入触发运行时 TypeError（真泛型兜底保护）：$e');
  }
}

void main() => runGenericsDemo();

// 【5. 容易犯错的地方】
// 1) 在 `strict-raw-types: true` 下写出裸泛型 `List`、`Map`、`Future`：
//    Dart 会直接报错或产生隐式 `dynamic`，必须写明类型参数，如 `List<Object?>`、`Map<String, Object?>`。
// 2) 误以为 `<T>` 默认是非空的：
//    在 Dart 空安全中，`class Box<T>` 等价于 `class Box<T extends Object?>`，`T` 可以是 `String?`。
//    若希望禁止传入可空类型，务必显式约束为 `<T extends Object>`。
// 3) 把只读协变集合当成可写集合传递：
//    若方法只需遍历 `List<Animal>`，建议参数类型声明为 `Iterable<Animal>`，从 API 层面禁止 `.add()`，
//    避免调用方传入 `List<Dog>` 后在运行时踩中 `TypeError` 陷阱。
// 4) 用 `List.from` 丢失精确泛型或导致运行时类型转换异常：
//    优先使用类型安全的 `List<T>.of(iterable)` 或 `iterable.cast<T>()`。
//
// 【6. 动手练习（不含答案）】
// 1) 编写一个泛型缓存类 `MemoryCache<K extends Object, V extends Object>`，
//    支持 `put(K key, V value)`、`get(K key)`（返回 `V?`）以及 `getOrPut(K key, V Function() loader)`。
// 2) 编写一个泛型函数 `T? parseAs<T>(Object? raw)`，利用 Dart 运行时真泛型判断 `raw is T`，
//    如果是则返回 `raw`，否则返回 `null`，并用 `int`、`List<String>` 验证与 Java 的差异。
// 3) 设计一个函数 `void feedAll(Iterable<Animal> animals)` 与 `void addPet(List<Animal> animals, Animal pet)`，
//    分别传入 `List<Dog>`，观察为何使用 `Iterable<Animal>` 能从根源规避协变写入的 `TypeError`。
//
// 【7. Flutter 应用场景】
// - `StatefulWidget` 与 `State<T extends StatefulWidget>`：通过泛型约束强绑定组件与其状态类。
// - `FutureBuilder<T>` / `StreamBuilder<T>` / `ValueListenableBuilder<T>`：精确推导 `AsyncSnapshot<T>.data` 的类型。
// - `InheritedWidget` / `Provider.of<T>(context)` / `BlocProvider.of<T>(context)`：
//   依赖 Dart 的**运行时真泛型**，Flutter 才能在运行时直接用 `Type` 作为 Map 的 Key 精准查找 `Provider<UserBloc>`，
//   而无需像 Java 那样额外传一个 `UserBloc.class` 参数！
