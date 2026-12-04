// ============================================================================
// 05_advanced / typedef.dart
// 主题：类型别名（typedef）：函数类型别名与泛型类型别名
// ============================================================================
//
// 【1. 知识点说明】
// `typedef` 用于给复杂类型起一个语义清晰、简短易读的别名（Type Alias）。
// 在 Dart 2.13+ 之前，`typedef` 只能给函数类型起别名；
// 从 Dart 2.13 开始（Non-function type aliases），`typedef` 可以为**任意类型**
// （如 `Map<String, Object?>`、Record、泛型集合、复杂函数签名）定义别名。
// 注意：`typedef` 不会创建新类型，在编译器眼中别名与原类型完全等价、可无缝互换。
//
// 【2. Java 对照】
// ┌──────────────────────────────────────┬──────────────────────────────────────┐
// │ Java                                 │ Dart                                 │
// ├──────────────────────────────────────┼──────────────────────────────────────┤
// │ `@FunctionalInterface` 接口           │ 函数 `typedef`（一等公民函数类型）    │
// │ `Function<T, R>` / `Predicate<T>`    │ `typedef Predicate<T> = bool Function(T);` │
// │ `BiFunction<A, B, R>`                │ `typedef Combiner<A, B, R> = R Function(A, B);` │
// │ 无通用类型别名（无法简化复杂嵌套 Map）│ `typedef JsonMap = Map<String, Object?>;` │
// └──────────────────────────────────────┴──────────────────────────────────────┘
// Java 需要定义一个具名接口并用 Lambda 实现它；Dart 函数本身就是一等类型，
// `typedef` 只是给函数签名或复杂数据结构贴上一个更具可读性的业务标签。
//
// 【3. 重点语法讲解】
// 1) 函数类型别名：
//    `typedef VoidCallback = void Function();`
//    `typedef ValueChanged<T> = void Function(T value);`
//    `typedef Comparator<T> = int Function(T a, T b);`
// 2) 泛型与非函数类型别名：
//    `typedef JsonMap = Map<String, Object?>;`
//    `typedef Mapper<T, R> = R Function(T input);`
//    `typedef AsyncTask<T> = Future<T> Function();`
// 3) 与新类型（Extension Type）的区别：
//    `typedef UserId = int;` 只是别名，任何 `int` 都能直接赋给 `UserId`；
//    如果需要零开销的强类型隔离，应使用 Dart 3.3+ 的 `extension type`。

typedef _JsonMap = Map<String, Object?>;
typedef _Predicate<T> = bool Function(T item);
typedef _Mapper<T, R> = R Function(T input);
typedef _RetryHook = void Function(int attempt, String reason);

/// 使用泛型函数别名实现通用管道处理函数
List<R> _filterAndMap<T, R>({
  required List<T> source,
  required _Predicate<T> where,
  required _Mapper<T, R> select,
}) {
  final List<R> result = <R>[];
  for (final T item in source) {
    if (where(item)) {
      result.add(select(item));
    }
  }
  return result;
}

/// 模拟带回调钩子的执行器
void _executeWithHook({required int maxAttempts, required _RetryHook onRetry}) {
  for (int i = 1; i <= maxAttempts; i++) {
    onRetry(i, '模拟第 $i 次重试');
  }
}

/// 【4. 完整运行示例】
void runTypedefDemo() {
  print('=== 05_advanced / typedef.dart ===\n');

  // 1. 非函数类型别名：极大简化 JSON Map 签名
  final List<_JsonMap> users = <_JsonMap>[
    <String, Object?>{'name': 'Alice', 'age': 28, 'active': true},
    <String, Object?>{'name': 'Bob', 'age': 17, 'active': true},
    <String, Object?>{'name': 'Charlie', 'age': 35, 'active': false},
  ];

  // 2. 泛型函数类型别名：复用筛选与映射逻辑
  bool isAdultAndActive(_JsonMap u) {
    final Object? age = u['age'];
    final Object? active = u['active'];
    return age is int && age >= 18 && active == true;
  }

  String toDisplayName(_JsonMap u) => '${u['name']}（${u['age']}岁）';

  final _Predicate<_JsonMap> filterFn = isAdultAndActive;
  final _Mapper<_JsonMap, String> mapperFn = toDisplayName;

  final List<String> qualified = _filterAndMap<_JsonMap, String>(
    source: users,
    where: filterFn,
    select: mapperFn,
  );
  print('1. 泛型 typedef 过滤映射结果：$qualified');

  // 3. 类型别名与原类型完全等价
  final Map<String, Object?> rawMap = users.first;
  final _JsonMap aliasMap = rawMap; // 零转换成本
  print(
    '2. 别名等价性：rawMap.runtimeType == aliasMap.runtimeType -> '
    '${rawMap.runtimeType == aliasMap.runtimeType}',
  );

  // 4. 回调钩子 typedef
  print('3. 回调 typedef 执行：');
  _executeWithHook(
    maxAttempts: 2,
    onRetry: (int attempt, String reason) {
      print('   [RetryHook] 第 $attempt 次：$reason');
    },
  );
}

void main() => runTypedefDemo();

// 【5. 容易犯错的地方】
// 1) 误以为 `typedef UserId = int;` 具备类型隔离能力：
//    `UserId` 与 `int` 是同一类型，把 `orderId` 传给 `UserId` 参数编译器完全不会报错！
// 2) 仍在编写旧式函数 typedef 语法：
//    旧写法 `typedef int Compare(Object a, Object b);` 已被更统一的 `=` 写法取代，
//    现代 Dart 推荐统一写 `typedef Compare = int Function(Object a, Object b);`。
// 3) 函数 typedef 忽略参数名：
//    写 `typedef OnProgress = void Function(int, int);` 虽然合法，但调用方在 IDE 补全时
//    看不到语义；强烈建议写上参数名 `void Function(int current, int total)`。
//
// 【6. 动手练习（不含答案）】
// 1) 定义泛型别名 `typedef JsonParser<T> = T Function(Map<String, Object?> json);`，
//    编写一个通用函数 `List<T> parseJsonList<T>(List<Map<String, Object?>> rawList, JsonParser<T> parser)`。
// 2) 定义一个别名 `typedef Validator = String? Function(String? value);`（仿 Flutter `FormFieldValidator`），
//    编写组合函数 `Validator combineValidators(List<Validator> validators)`，按顺序校验并返回第一个错误。
// 3) 使用 `typedef` 给一个命名 Record `({int code, String message, T? data})` 起别名 `ApiResult<T>`，
//    并编写工厂函数构造成功与失败结果。
//
// 【7. Flutter 应用场景】
// Flutter 框架内部大量使用 `typedef` 提升回调签名可读性：
// - `VoidCallback = void Function()`（按钮 `onPressed`）
// - `ValueChanged<T> = void Function(T value)`（`Switch.onChanged`、`TextField.onChanged`）
// - `WidgetBuilder = Widget Function(BuildContext context)`（路由构建器、Dialog 构建器）
// - `IndexedWidgetBuilder = Widget Function(BuildContext context, int index)`（`ListView.builder` 的 `itemBuilder`）
