/// 中级练习参考答案与解析（I01 ~ I30）。
///
/// 每道题均包含：完整可运行实现、中文核心解析、Java 对照说明。
library;

import 'dart:math' as math;

import '../exercise_models.dart';

// ============================================================================
// Part 1：集合与函数式管道（I01 ~ I10）
// ============================================================================

/// I01 参考答案
///
/// 解析：Dart 允许直接在列表字面量中嵌入 `...?`（空感知展开）和 `if (...)` 条件元素，这在 Flutter `Column(children: [...])` 中无处不在。
/// Java 对照：Java 必须先创建 `ArrayList`，再用多个 `if` 语句调用 `add` / `addAll`。
List<String> solI01BuildMenu({
  required bool isAdmin,
  List<String>? extraItems,
}) {
  return <String>['Home', ...?extraItems, if (isAdmin) 'AdminPanel', 'Logout'];
}

/// I02 参考答案
///
/// 解析：Collection-for 支持与 Collection-if 组合，直接声明式生成新列表。
/// Java 对照：Java 需要 `numbers.stream().filter(n -> n % 2 == 0).map(n -> String.valueOf(n * 10)).toList()`。
List<String> solI02EvenTimesTenStrings(List<int> numbers) {
  return <String>[
    for (final int n in numbers)
      if (n.isEven) '${n * 10}',
  ];
}

/// I03 参考答案
///
/// 解析：先将 `b` 转为 `Set<String>` 以实现 O(1) 查找，再用 `Set<String>` 记录已见元素保持 `a` 的首次出现顺序。
/// Java 对照：类似 `new LinkedHashSet<>(a)` 后调用 `removeAll(b)`（Dart 默认 `Set` 字面量本身就是 `LinkedHashSet`）。
List<String> solI03UniqueDiff(List<String> a, List<String> b) {
  final Set<String> excluded = b.toSet();
  final Set<String> seen = <String>{};
  return <String>[
    for (final String item in a)
      if (!excluded.contains(item) && seen.add(item)) item,
  ];
}

/// I04 参考答案
///
/// 解析：使用 `Map.update(key, (v) => v + 1, ifAbsent: () => 1)` 优雅统计频次。
/// Java 对照：对标 Java `map.merge(word, 1, Integer::sum)`。
Map<String, int> solI04WordFrequency(List<String> words) {
  final Map<String, int> counts = <String, int>{};
  for (final String raw in words) {
    final String normalized = raw.trim().toLowerCase();
    if (normalized.isEmpty) {
      continue;
    }
    counts.update(normalized, (int v) => v + 1, ifAbsent: () => 1);
  }
  return counts;
}

/// I05 参考答案
///
/// 解析：`where` 惰性过滤后转列表并就地 `sort`，再用 `map` 提取名称。
/// Java 对照：对标 `products.stream().filter(...).sorted(Comparator.comparingDouble(...).thenComparing(...)).map(Product::getName).toList()`。
List<String> solI05FilterAndSortProductNames(
  List<Product> products,
  double maxPrice,
) {
  final List<Product> matched =
      products.where((Product p) => p.inStock && p.price <= maxPrice).toList()
        ..sort((Product a, Product b) {
          final int priceCmp = a.price.compareTo(b.price);
          return priceCmp != 0 ? priceCmp : a.name.compareTo(b.name);
        });
  return matched.map((Product p) => p.name).toList();
}

/// I06 参考答案
///
/// 解析：`fold<double>(0.0, ...)` 允许指定初始值且空集合安全，不会像 `reduce` 在空集合上抛出 `StateError`。
/// Java 对照：对标 `Stream.reduce(0.0, Double::sum)`。
double solI06TotalInStockPrice(List<Product> products) {
  return products
      .where((Product p) => p.inStock)
      .fold<double>(0.0, (double acc, Product p) => acc + p.price);
}

/// I07 参考答案
///
/// 解析：`putIfAbsent(key, () => <String>[])` 在键不存在时初始化列表，然后直接 `add`。
/// Java 对照：对标 `Collectors.groupingBy(Product::getCategory, Collectors.mapping(Product::getName, Collectors.toList()))`。
Map<String, List<String>> solI07GroupProductNamesByCategory(
  List<Product> products,
) {
  final Map<String, List<String>> grouped = <String, List<String>>{};
  for (final Product product in products) {
    grouped.putIfAbsent(product.category, () => <String>[]).add(product.name);
  }
  return grouped;
}

/// I08 参考答案
///
/// 解析：`Iterable.expand` 等价于 `flatMap`，转 `Set` 去重后再转 `List` 并升序排序。
/// Java 对照：对标 `matrix.stream().flatMap(Collection::stream).distinct().sorted().toList()`。
List<int> solI08FlattenUniqueSorted(List<List<int>> matrix) {
  final List<int> unique =
      matrix.expand((List<int> row) => row).toSet().toList()..sort();
  return unique;
}

/// I09 参考答案
///
/// 解析：Map 展开运算符 `{...base, ...override}` 创建新 Map 且后者覆盖前者，再通过 `removeWhere` 剔除空值。
/// Java 对照：Java 需 `new HashMap<>(base); merged.putAll(override); merged.values().removeIf(String::isEmpty);`。
Map<String, String> solI09MergeConfig(
  Map<String, String> base,
  Map<String, String> override,
) {
  final Map<String, String> merged = <String, String>{...base, ...override};
  merged.removeWhere((String _, String value) => value.isEmpty);
  return merged;
}

/// I10 参考答案
///
/// 解析：`every` 对应全称量词（空集恒为 `true`），`any` 对应存在量词（空集恒为 `false`）。
/// Java 对照：分别对应 Java Stream 的 `allMatch` 和 `anyMatch`。
Map<String, bool> solI10CheckInventoryFlags(List<Product> products) {
  return <String, bool>{
    'allInStock': products.every((Product p) => p.inStock),
    'hasExpensive': products.any((Product p) => p.price >= 100),
  };
}

// ============================================================================
// Part 2：面向对象、Mixin、Factory、Getter/Setter、增强枚举与 Extension（I11 ~ I20）
// ============================================================================

/// I11 辅助类：演示命名构造器。
class _Person {
  _Person(this.name, this.age);

  factory _Person.parse(String raw) {
    final List<String> parts = raw.split(':');
    if (parts.length != 2) {
      throw const FormatException('需要 name:age 格式');
    }
    final String name = parts[0].trim();
    final int? age = int.tryParse(parts[1].trim());
    if (name.isEmpty || age == null || age < 0) {
      throw const FormatException('姓名或年龄非法');
    }
    return _Person(name, age);
  }

  final String name;
  final int age;

  String toLabel() => '$name ($age)';
}

/// I11 参考答案
///
/// 解析：使用命名工厂构造器 `_Person.parse(raw)` 封装解析校验逻辑，外部调用清晰可读。
/// Java 对照：Java 不支持命名构造器，通常使用静态工厂方法 `Person.parse(raw)` 实现。
String solI11ParsePersonLabel(String raw) {
  try {
    return _Person.parse(raw).toLabel();
  } on FormatException {
    return 'INVALID';
  }
}

/// I12 辅助类：演示初始化列表。
class _Rect {
  _Rect(this.width, this.height)
    : area = width * height,
      perimeter = 2 * (width + height) {
    if (width <= 0 || height <= 0) {
      throw ArgumentError('宽和高必须为正整数');
    }
  }

  final int width;
  final int height;
  final int area;
  final int perimeter;
}

/// I12 参考答案
///
/// 解析：初始化列表（`: area = ..., perimeter = ...`）在构造体执行前完成 `final` 字段初始化。
/// Java 对照：Java 无初始化列表语法，需在构造器函数体内依次给 `final` 字段赋值。
String solI12RectangleMetrics(int width, int height) {
  final _Rect rect = _Rect(width, height);
  return 'area=${rect.area},perimeter=${rect.perimeter}';
}

/// I13 辅助类层次：演示 `extends` 与 Dart 3 `super.` 参数转发。
abstract class _Employee {
  const _Employee(this.baseSalary);
  final double baseSalary;
  double monthlyPay();
}

class _FullTimeEmployee extends _Employee {
  const _FullTimeEmployee(super.baseSalary, this.bonus);
  final double bonus;

  @override
  double monthlyPay() => baseSalary + bonus;
}

class _ContractorEmployee extends _Employee {
  const _ContractorEmployee(super.baseSalary, this.hours);
  final int hours;

  @override
  double monthlyPay() => baseSalary * hours;
}

/// I13 参考答案
///
/// 解析：Dart 2.17+ 支持 `super.baseSalary` 直接将构造参数转发给父类，极大减少样板代码。
/// Java 对照：Java 子类必须显式声明参数并调用 `super(baseSalary);`。
double solI13CalculatePayroll({
  required String type,
  required double baseSalary,
  double bonus = 0,
  int hours = 0,
}) {
  final _Employee employee = switch (type) {
    'fulltime' => _FullTimeEmployee(baseSalary, bonus),
    'contractor' => _ContractorEmployee(baseSalary, hours),
    _ => throw ArgumentError.value(type, 'type', '不支持的员工类型'),
  };
  return employee.monthlyPay();
}

/// I14 辅助抽象类：演示抽象类多态分发。
abstract class _Notifier {
  const _Notifier();
  String get tag;
  String send(String target, String message) => '[$tag] to $target: $message';
}

class _EmailNotifier extends _Notifier {
  const _EmailNotifier();
  @override
  String get tag => 'EMAIL';
}

class _SmsNotifier extends _Notifier {
  const _SmsNotifier();
  @override
  String get tag => 'SMS';
}

class _PushNotifier extends _Notifier {
  const _PushNotifier();
  @override
  String get tag => 'PUSH';
}

/// I14 参考答案
///
/// 解析：通过抽象基类定义模板方法 `send` 与抽象属性 `tag`，各子类只需提供自身渠道标识。
/// Java 对照：与 Java `abstract class` 模板方法模式一致，Dart 支持用 getter 替代无参抽象方法。
String solI14SendNotification(String channel, String target, String message) {
  final _Notifier notifier = switch (channel) {
    'email' => const _EmailNotifier(),
    'sms' => const _SmsNotifier(),
    'push' => const _PushNotifier(),
    _ => throw UnsupportedError('不支持的通知渠道: $channel'),
  };
  return notifier.send(target, message);
}

/// I15 辅助接口与实现：演示隐式接口 `implements`。
abstract interface class _TextStrategy {
  String apply(String text);
}

class _UpperStrategy implements _TextStrategy {
  @override
  String apply(String text) => text.toUpperCase();
}

class _ReverseStrategy implements _TextStrategy {
  @override
  String apply(String text) => text.split('').reversed.join();
}

class _BracketsStrategy implements _TextStrategy {
  @override
  String apply(String text) => '[$text]';
}

class _IdentityStrategy implements _TextStrategy {
  @override
  String apply(String text) => text;
}

/// I15 参考答案
///
/// 解析：Dart 中每个类都隐式定义了接口，Dart 3 更可用 `abstract interface class` 显式约束纯接口。
/// Java 对照：对应 Java 的 `interface TextStrategy` + `implements`。
String solI15ApplyTextStrategy(String text, String strategy) {
  final _TextStrategy impl = switch (strategy) {
    'upper' => _UpperStrategy(),
    'reverse' => _ReverseStrategy(),
    'brackets' => _BracketsStrategy(),
    _ => _IdentityStrategy(),
  };
  return impl.apply(text);
}

/// I16 辅助 Mixin：演示 `mixin` 多能力组合。
mixin _TimestampCapability {
  String get timestampPrefix => '[TS]';
}

mixin _AuditCapability {
  String get auditPrefix => '[AUDIT]';
}

class _LogFormatter with _TimestampCapability, _AuditCapability {
  String format(String message, List<String> enabled) {
    final StringBuffer prefix = StringBuffer();
    for (final String tag in enabled) {
      if (tag == 'timestamp') {
        prefix.write(timestampPrefix);
      } else if (tag == 'audit') {
        prefix.write(auditPrefix);
      }
    }
    if (prefix.isEmpty) {
      return message;
    }
    return '$prefix $message';
  }
}

/// I16 参考答案
///
/// 解析：`mixin` 允许在不引入多重继承菱形问题的前提下水平复用状态与方法，广泛用于 Flutter `SingleTickerProviderStateMixin` 等场景。
/// Java 对照：Java 只能靠 `interface` 的 `default` 方法（不能包含实例字段），无法像 Dart Mixin 一样混入状态。
String solI16ComposeWithMixins(String message, List<String> mixins) {
  return _LogFormatter().format(message, mixins);
}

/// I17 辅助类：演示 `factory` 缓存享元模式。
class _CachedLogger {
  _CachedLogger._internal(this.name);

  factory _CachedLogger.fromPool(Map<String, _CachedLogger> pool, String name) {
    return pool.putIfAbsent(name, () => _CachedLogger._internal(name));
  }

  final String name;
}

/// I17 参考答案
///
/// 解析：`factory` 构造器不必每次都创建新实例，可从缓存池中复用已有对象（此处传入局部池以保证每次调用无全局状态污染）。
/// Java 对照：Java 的构造器永远返回新对象，实现享元缓存必须把构造器设为 `private` 并额外写静态方法 `getInstance()`。
int solI17CountCachedLoggers(List<String> names) {
  final Map<String, _CachedLogger> pool = <String, _CachedLogger>{};
  final Set<_CachedLogger> instances = <_CachedLogger>{};
  for (final String name in names) {
    instances.add(_CachedLogger.fromPool(pool, name));
  }
  return instances.length;
}

/// I18 辅助类：演示库级私有字段 `_balance` 与 Getter / Setter。
class _BankAccount {
  _BankAccount(double initialBalance)
    : _balance = initialBalance < 0 ? 0.0 : initialBalance;

  double _balance;

  double get balance => _balance;

  set balance(double nextValue) {
    if (nextValue >= 0) {
      _balance = nextValue;
    }
  }
}

/// I18 参考答案
///
/// 解析：Dart 没有 `private` 关键字，下划线 `_` 前缀即库级私有；通过 `get` / `set` 对外暴露属性语法并在 setter 中守卫不变式。
/// Java 对照：Java 需要写 `private double balance;`、`getBalance()` 和 `setBalance(double)`，无法用赋值语法触发校验。
double solI18SimulateAccount(double initialBalance, List<double> deltas) {
  final _BankAccount account = _BankAccount(initialBalance);
  for (final double delta in deltas) {
    account.balance = account.balance + delta;
  }
  return account.balance;
}

/// I19 参考答案
///
/// 解析：Dart 2.17+ 增强枚举支持构造器、字段与计算属性，通过遍历 `HttpStatus.values` 查找匹配项。
/// Java 对照：与 Java 的增强 `enum`（带私有构造器与字段）非常相似，且 Dart 枚举可以直接配合 `switch` 穷举检查。
String solI19DescribeHttpStatus(int statusCode) {
  for (final HttpStatus status in HttpStatus.values) {
    if (status.code == statusCode) {
      final String category = status.isSuccess
          ? 'SUCCESS'
          : status.isClientError
          ? 'CLIENT_ERROR'
          : 'SERVER_ERROR';
      return '${status.code} ${status.reason} ($category)';
    }
  }
  return 'UNKNOWN';
}

/// I20 辅助 Extension：为 String 添加标题化扩展方法。
extension _TitleCaseStringExtension on String {
  String toTitleCase() {
    final String trimmed = trim();
    if (trimmed.isEmpty) {
      return '';
    }
    final List<String> words = trimmed.split(RegExp(r'\s+'));
    return words
        .map((String w) => w[0].toUpperCase() + w.substring(1).toLowerCase())
        .join(' ');
  }
}

/// I20 参考答案
///
/// 解析：`extension ... on String` 无需修改源码或继承即可给现有类型添加实例方法，调用处如同原生 API。
/// Java 对照：Java 不支持扩展方法，只能写静态工具类 `StringUtils.toTitleCase(sentence)`。
String solI20ToTitleCase(String sentence) => sentence.toTitleCase();

// ============================================================================
// Part 3：泛型、Record、Pattern、Sealed、级联、异常、Future 与 Stream（I21 ~ I30）
// ============================================================================

/// I21 参考答案
///
/// 解析：Dart 泛型是真泛型（Reified），运行时保留 `T` 的真实类型信息；通过 `sublist` 安全切片构建 `PageResult<T>`。
/// Java 对照：Java 泛型采用类型擦除（Type Erasure），运行时 `List<String>` 与 `List<Integer>` 均擦除为 `List`。
PageResult<T> solI21Paginate<T>(
  List<T> allItems, {
  required int page,
  required int pageSize,
}) {
  if (page < 1 || pageSize <= 0) {
    throw ArgumentError('page 必须 >= 1 且 pageSize 必须 > 0');
  }
  final int start = (page - 1) * pageSize;
  if (start >= allItems.length) {
    return PageResult<T>(
      items: <T>[],
      page: page,
      pageSize: pageSize,
      total: allItems.length,
    );
  }
  final int end = math.min(start + pageSize, allItems.length);
  return PageResult<T>(
    items: allItems.sublist(start, end),
    page: page,
    pageSize: pageSize,
    total: allItems.length,
  );
}

/// I22 参考答案
///
/// 解析：通过 `<T extends Comparable<Object>>` 约束类型参数具备可比较能力，空列表返回 `null`。
/// Java 对照：对标 `<T extends Comparable<? super T>> Optional<T> findMax(List<T> items)`。
T? solI22FindMax<T extends Comparable<Object>>(List<T> items) {
  if (items.isEmpty) {
    return null;
  }
  T best = items.first;
  for (int i = 1; i < items.length; i++) {
    if (items[i].compareTo(best) > 0) {
      best = items[i];
    }
  }
  return best;
}

/// I23 参考答案
///
/// 解析：Dart 3 Record 支持匿名轻量多值返回且自动实现结构相等（`==` 与 `hashCode`），无需单独定义一个 Stats 类。
/// Java 对照：Java 必须先声明一个 `record Stats(int min, int max, double avg) {}` 才能返回多值。
({int min, int max, double avg}) solI23ComputeStats(List<int> numbers) {
  if (numbers.isEmpty) {
    throw ArgumentError('列表不能为空');
  }
  int minVal = numbers.first;
  int maxVal = numbers.first;
  int sum = 0;
  for (final int n in numbers) {
    if (n < minVal) minVal = n;
    if (n > maxVal) maxVal = n;
    sum += n;
  }
  return (min: minVal, max: maxVal, avg: sum / numbers.length);
}

/// I24 参考答案
///
/// 解析：使用 Map Pattern 直接解构键值并校验类型，同时通过 `when` 守卫（Guard）完成区间判定。
/// Java 对照：Java 不支持 Map 解构模式匹配，只能逐一 `get`、`instanceof` 强转和 `if-else` 判断。
String solI24MatchUserRole(Map<String, Object?> payload) {
  return switch (payload) {
    {'role': 'admin', 'name': final String name} => 'ADMIN:$name',
    {'role': 'user', 'name': final String name, 'age': final int age}
        when age >= 18 =>
      'ADULT:$name',
    {'role': 'user', 'name': final String name, 'age': final int age}
        when age < 18 =>
      'MINOR:$name',
    _ => 'UNKNOWN',
  };
}

/// I25 参考答案
///
/// 解析：`Shape` 为 `sealed class`，编译器在 `switch` 表达式中自动强制穷举所有子类型，漏写分支会直接编译报错。
/// Java 对照：对标 Java 17+ `sealed interface Shape permits Circle, Rectangle, Triangle` + Java 21 `switch` 模式匹配。
double solI25ShapeArea(Shape shape) {
  return switch (shape) {
    Circle(:final double radius) => math.pi * radius * radius,
    Rectangle(:final double width, :final double height) => width * height,
    Triangle(:final double base, :final double height) => 0.5 * base * height,
  };
}

/// I26 参考答案
///
/// 解析：级联运算符 `..` 对同一对象连续调用方法并返回原对象引用（适合 `sort()`、配置 `StringBuffer` 等无返回值方法）。
/// Java 对照：Java 必须把 `keys.sort(...)` 单独写成一行，无法在表达式中级联 `void` 方法。
String solI26BuildQueryString(Map<String, String> params) {
  final List<String> keys = params.keys.toList()..sort();
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < keys.length; i++) {
    final String key = keys[i];
    if (i > 0) {
      buffer.write('&');
    }
    buffer
      ..write(key)
      ..write('=')
      ..write(params[key]);
  }
  return buffer.toString();
}

/// I27 参考答案
///
/// 解析：Dart 使用 `on SpecificType catch (e)` 按精确类型捕获异常，最后用 `catch (_)` 兜底；且 Dart 所有异常均为非受检异常。
/// Java 对照：对应 Java `catch (AppException e)` / `catch (Exception e)`，但 Dart 无需在方法签名写 `throws`。
String solI27SafeExecute(String Function() action) {
  try {
    return action();
  } on AppException catch (e) {
    return 'APP_ERR:${e.code}';
  } on FormatException {
    return 'FORMAT_ERR';
  } catch (_) {
    return 'UNKNOWN_ERR';
  }
}

/// I28 参考答案
///
/// 解析：`async / await` 以同步的书写风格串行等待多个 `Future`，天然可读且支持 `try/catch`。
/// Java 对照：Java `CompletableFuture` 需要 `.thenCompose(...)` 链式回调，可读性远不如 `async/await`。
Future<String> solI28LoadUserSummary(
  Future<String> Function() fetchName,
  Future<int> Function(String name) fetchPoints,
) async {
  final String name = await fetchName();
  final int points = await fetchPoints(name);
  return '$name:$points';
}

/// I29 参考答案
///
/// 解析：`async*` 声明异步生成器函数，`yield` 逐个向订阅者推送事件，支持按需异步延迟。
/// Java 对照：Java 标准库无 `async*` 语法，类似场景需引入 Project Reactor（`Flux.create`）或 RxJava。
Stream<int> solI29CountdownStream(
  int start, {
  Duration delay = Duration.zero,
}) async* {
  for (int i = start; i >= 1; i--) {
    yield i;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
  }
}

/// I30 参考答案
///
/// 解析：`Stream` 原生支持 `where`、`map`、`fold` 等响应式操作符，适合处理异步数据流。
/// Java 对照：类似 Java `Stream` API 的声明式风格，但 Dart `Stream` 是异步推模型（对标 RxJava `Observable`）。
Future<int> solI30SumDoubledPositiveEvens(Stream<int> source) {
  return source
      .where((int n) => n > 0 && n.isEven)
      .map((int n) => n * 2)
      .fold<int>(0, (int sum, int n) => sum + n);
}
