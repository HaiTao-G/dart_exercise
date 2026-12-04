# Dart vs Java 20 项核心特性深度对比

> 本文面向资深 Java 工程师，逐条深入对比 **20 项** Dart 与 Java 在语法设计、类型系统、面向对象、集合、异步并发与模块化方面的核心差异。每一项均包含 **Java 代码示例 + Dart 代码示例 + 底层思想与实际开发差异**。

---

## 目录

1. [Dart 的 `var`、`final`、`const` 与 Java 的变量声明](#1-dart-的-varfinalconst-与-java-的变量声明)
2. [Dart 的 `dynamic`、`Object`、`Object?` 与 Java `Object`](#2-dart-的-dynamicobjectobject-与-java-object)
3. [Dart 的空安全机制与 Java 的 `null`](#3-dart-的空安全机制与-java-的-null)
4. [Dart 的命名参数、可选参数与 Java 方法重载](#4-dart-的命名参数可选参数与-java-方法重载)
5. [Dart 的工厂构造函数与 Java 构造函数](#5-dart-的工厂构造函数与-java-构造函数)
6. [Dart 的 `implements`、`extends` 与 Java 的 `implements`、`extends`](#6-dart-的-implementsextends-与-java-的-implementsextends)
7. [Dart 的 `Mixin` 与 Java 接口默认方法](#7-dart-的-mixin-与-java-接口默认方法)
8. [Dart 的 `Extension` 与 Java 工具类](#8-dart-的-extension-与-java-工具类)
9. [Dart 的 `List`、`Set`、`Map` 与 Java 集合](#9-dart-的-listsetmap-与-java-集合)
10. [Dart 的集合扩展方法与 Java `Stream`](#10-dart-的集合扩展方法与-java-stream)
11. [Dart 的 `Future` 与 Java `CompletableFuture`](#11-dart-的-future-与-java-completablefuture)
12. [Dart 的 `Stream` 与 Java `Stream`、Reactive Streams](#12-dart-的-stream-与-java-streamreactive-streams)
13. [Dart 的 `async/await` 与 Java 异步编程](#13-dart-的-asyncawait-与-java-异步编程)
14. [Dart 的 `Isolate` 与 Java `Thread`](#14-dart-的-isolate-与-java-thread)
15. [Dart 的泛型与 Java 泛型](#15-dart-的泛型与-java-泛型)
16. [Dart 的 `Records`、`Patterns`、`Sealed Class` 与 Java 相关特性](#16-dart-的-recordspatternssealed-class-与-java-相关特性)
17. [Dart 的级联运算符与 Java 链式调用](#17-dart-的级联运算符与-java-链式调用)
18. [Dart 的函数类型与 Java Lambda](#18-dart-的函数类型与-java-lambda)
19. [Dart 的命名构造函数与 Java 多构造器](#19-dart-的命名构造函数与-java-多构造器)
20. [Dart 的库、`import/export` 与 Java `package/import`](#20-dart-的库importexport-与-java-packageimport)

---

## 1. Dart 的 `var`、`final`、`const` 与 Java 的变量声明

### Java 代码示例
```java
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

public class VariableDemo {
    // 编译期常量：通常配合 static final，仅限于基本类型和 String
    public static final double TAX_RATE = 0.13;

    public void run() {
        var count = 10; // Java 10+ 局部变量类型推断，仍可变
        count = 20;

        final Instant createdAt = Instant.now(); // 运行时单次赋值
        final List<String> tags = new ArrayList<>();
        tags.add("java"); // 引用不可变，但集合内容仍可变
    }
}
```

### Dart 代码示例
```dart
class VariableDemo {
  // 类级编译期常量必须配合 static const
  static const double taxRate = 0.13;

  void run() {
    var count = 10; // 编译期推断为 int，后续不可赋值为 String
    count = 20;

    final createdAt = DateTime.now(); // 运行时单次赋值
    final tags = <String>['dart'];
    tags.add('flutter'); // 允许：final 仅保证引用不变

    // const 声明编译期深度不可变常量，且相同值会规范化（Canonicalized）为同一实例
    const fixedTags = ['dart', 'flutter'];
    // fixedTags.add('web'); // 运行时抛 UnsupportedError
    print('$count, $createdAt, $tags, $fixedTags');
  }
}
```

### 底层思想与实际开发差异
- **深度不可变 + 实例规范化**：Java 的 `static final` 只能保证基本类型/String 是编译期常量；Dart 的 `const` 可以作用于集合、甚至自定义对象（只要类有 `const` 构造函数），编译期直接生成不可变常量池对象，内存复用率极高。
- **Flutter 性能关键**：在 Flutter 中大量使用 `const SizedBox(height: 16)` 能让框架跳过子树重建与 Diff，这是 Java 生态没有的优化手段。
- **最佳实践**：默认优先 `final`，编译期已知且需复用的写 `const`，需要重新赋值才写 `var` 或显式类型。

---

## 2. Dart 的 `dynamic`、`Object`、`Object?` 与 Java `Object`

### Java 代码示例
```java
public class TopTypeDemo {
    public void handle(Object value) {
        // Java 的 Object 允许为 null，但调用非 Object 方法必须先强转
        if (value != null) {
            System.out.println(value.toString());
        }
        if (value instanceof String text) {
            System.out.println(text.length());
        }
    }
}
```

### Dart 代码示例
```dart
void handleObject(Object value) {
  // Object 是所有【非空】类型的超类，绝对不可能为 null
  print(value.hashCode);
  // value.length; // 编译报错：Object 上没有 length
}

void handleNullableObject(Object? value) {
  // Object? 才是 Dart 类型系统的真正顶层类型（等价于 Java 可空的 Object）
  if (value is String) {
    print(value.length); // 自动类型提升为非空 String
  }
}

void handleDynamic(dynamic value) {
  // dynamic 会关闭静态类型检查！以下调用编译期不报错，运行时若无该方法直接崩溃
  print(value.nonExistentMethod()); // 运行时抛出 NoSuchMethodError
}
```

### 底层思想与实际开发差异
- **类型层次结构**：在 Dart 空安全体系下，`Object?` 是所有类型的根节点，它由非空根 `Object` 和空类型 `Null` 共同组成。
- **`dynamic` 不是 `Object`**：Java 没有 `dynamic`（最接近的是 Groovy 的 `def` 或反射）。在 Dart 中遇到未知类型（如 JSON `Map<String, Object?>`），**强烈推荐优先用 `Object?` 而非 `dynamic`**，强制调用方先做 `is` 类型检查，把风险拦在编译期。

---

## 3. Dart 的空安全机制与 Java 的 `null`

### Java 代码示例
```java
import java.util.Optional;

public class NullSafetyDemo {
    public int getDisplayLength(String nickname) {
        // Java 的 null 是隐式的，编译器无法阻止 NPE，通常靠 Optional 或 @Nullable 注解辅助
        return Optional.ofNullable(nickname)
                .map(String::trim)
                .map(String::length)
                .orElse(0);
    }
}
```

### Dart 代码示例
```dart
int getDisplayLength(String? nickname) {
  // 默认 String 不可为 null；只有显式加 ? 的 String? 才可为空
  // ?. 空安全调用 + ?? 空合并运算符，零包装对象开销
  return nickname?.trim().length ?? 0;
}

void typePromotionDemo(String? input) {
  if (input == null) return;
  // 编译器通过流分析（Flow Analysis）自动将局部变量 input 提升为非空 String
  print(input.toUpperCase());
}
```

### 底层思想与实际开发差异
- **健全空安全（Sound Null Safety）**：Java 的 `Optional` 是运行时的包装类（存在额外堆分配且容易混用 `null`）；Dart 将空安全直接融入类型系统本身，**编译期即可保证非空变量永远不为 `null`**，且 AOT 编译器借此消除大量空指针检查指令，带来体积更小、执行更快的机器码。
- **避免滥用 `!`**：非空断言操作符 `value!` 等价于主动放弃空安全检查，仅在你能 100% 证明非空时使用。

---

## 4. Dart 的命名参数、可选参数与 Java 方法重载

### Java 代码示例
```java
public class HttpClient {
    // Java 必须通过多个同名方法重载来提供默认参数
    public void request(String url) {
        request(url, "GET", 5000, false);
    }

    public void request(String url, String method) {
        request(url, method, 5000, false);
    }

    public void request(String url, String method, int timeoutMs, boolean retry) {
        System.out.printf("%s %s (timeout=%d, retry=%b)%n", method, url, timeoutMs, retry);
    }
}
```

### Dart 代码示例
```dart
class HttpClient {
  // Dart 不支持方法重载！改用【命名参数 {} + required + 默认值】一步到位
  void request(
    String url, {
    String method = 'GET',
    int timeoutMs = 5000,
    bool retry = false,
  }) {
    print('$method $url (timeout=$timeoutMs, retry=$retry)');
  }

  // 可选位置参数 []：适合参数极少且顺序直观的场景
  String formatTag(String name, [String prefix = '#']) => '$prefix$name';
}

void demo() {
  final client = HttpClient();
  // 调用方按需传参，语义自解释，彻底告别布尔参数地狱
  client.request('https://api.example.com', retry: true, timeoutMs: 3000);
}
```

### 底层思想与实际开发差异
- **消除组合爆炸**：Java 如果有 4 个可选参数，重载方法可能膨胀成 $2^4$ 个或被迫写 Builder 类；Dart 用一个带命名参数的方法即可覆盖所有组合，这也是 Flutter Widget 构造函数动辄十几项配置依然清晰易读的根本原因。
- **何时用 `{}` vs `[]`**：超过 1 个可选参数，几乎一律用命名参数 `{}`；只有极简辅助函数才用可选位置参数 `[]`。

---

## 5. Dart 的工厂构造函数与 Java 构造函数

### Java 代码示例
```java
import java.util.HashMap;
import java.util.Map;

public class Logger {
    private static final Map<String, Logger> CACHE = new HashMap<>();
    private final String name;

    // Java 构造函数必须总是创建当前类的新实例，要缓存或返回子类必须改用静态工厂方法
    private Logger(String name) {
        this.name = name;
    }

    public static Logger of(String name) {
        return CACHE.computeIfAbsent(name, Logger::new);
    }
}
```

### Dart 代码示例
```dart
class Logger {
  static final Map<String, Logger> _cache = {};
  final String name;

  // 私有命名构造函数，仅内部创建真实实例
  Logger._internal(this.name);

  // factory 构造函数：调用方式与普通构造函数完全一致，但可返回缓存实例或子类实例
  factory Logger(String name) {
    return _cache.putIfAbsent(name, () => Logger._internal(name));
  }
}

void demo() {
  final a = Logger('network');
  final b = Logger('network');
  print(identical(a, b)); // true，调用方无需知道底层做了缓存
}
```

### 底层思想与实际开发差异
- **构造契约解耦**：Java 的 `new Logger()` 语义上强制分配新对象，一旦后来想改成单例/享元/返回子类，就必须破坏所有调用方改为 `Logger.of()`；Dart 的 `factory` 允许在**不改变调用语法**的前提下，透明地切换对象创建策略（对象池、单例、JSON 多态反序列化）。
- 注意：`factory` 内部不能访问 `this`，因为它本身负责决定返回哪个对象。

---

## 6. Dart 的 `implements`、`extends` 与 Java 的 `implements`、`extends`

### Java 代码示例
```java
interface Cacheable {
    void invalidate();
}

class BaseRepository {
    public String query(String id) {
        return "row:" + id;
    }
}

// Java 只能 implements 接口，不能 implements 普通类
class UserRepository extends BaseRepository implements Cacheable {
    @Override
    public void invalidate() {}
}
```

### Dart 代码示例
```dart
class BaseRepository {
  final String tableName = 'users';

  String query(String id) => '$tableName:$id';
}

// 1. extends：单继承，复用父类的字段与方法实现
class UserRepository extends BaseRepository {
  @override
  String query(String id) => 'cached->${super.query(id)}';
}

// 2. implements：Dart 中【每个类都是隐式接口】！
// 可以直接 implements 普通类，但必须重写它的全部公开方法与字段 getter/setter
class MockRepository implements BaseRepository {
  @override
  String get tableName => 'mock_users';

  @override
  String query(String id) => 'mock:$id';
}
```

### 底层思想与实际开发差异
- **隐式接口设计**：在 Dart 中不需要为了方便单元测试 Mock 而强行给每个 `UserService` 都配一个 `IUserService` 接口（Java 常见的 `Impl` 爆炸），测试时直接 `class FakeUserService implements UserService` 即可。
- **Dart 3 精细控制**：如果你希望像 Java 一样明确限制一个类只能被实现或只能被继承，Dart 3 引入了类修饰符：`abstract interface class`（纯接口）、`base class`（仅允许继承）、`final class`（禁止外部继承与实现）。

---

## 7. Dart 的 `Mixin` 与 Java 接口默认方法

### Java 代码示例
```java
interface Auditable {
    // Java 接口不能拥有实例字段（状态），只能写无状态的 default 方法
    default void audit(String action) {
        System.out.println("[AUDIT] " + action);
    }
}

class OrderService implements Auditable {
    public void pay() {
        audit("pay");
    }
}
```

### Dart 代码示例
```dart
// Dart 的 mixin 可以拥有【实例字段状态】和完整方法实现，还可以用 on 约束宿主类型
mixin Timestamped {
  DateTime? lastUpdatedAt; // 拥有独立实例状态！

  void touch() {
    lastUpdatedAt = DateTime.now();
  }
}

mixin Loggable {
  void log(String message) => print('[LOG] $message');
}

// 通过 with 线性化组合多个能力，靠后的 mixin 覆盖靠前的同名方法
class OrderService with Timestamped, Loggable {
  void pay() {
    touch();
    log('Order paid at $lastUpdatedAt');
  }
}
```

### 底层思想与实际开发差异
- **带状态的横向复用**：Java 的 `default` 方法无法声明实例字段，遇到需要保存状态（如 Flutter 里的 `SingleTickerProviderStateMixin` 维护动画控制器状态）时无能为力；Dart 的 `mixin` 既支持状态又避免了 C++ 多重继承的菱形歧义（通过严格线性化顺序解决冲突）。
- **`on` 关键字**：`mixin Validator on BaseModel` 表示该 Mixin 只能混入 `BaseModel` 的子类，并可在内部安全调用 `super` 的父类方法。

---

## 8. Dart 的 `Extension` 与 Java 工具类

### Java 代码示例
```java
// Java 无法给 String 或第三方类添加方法，只能写静态 XxxUtils 工具类
public final class StringUtils {
    private StringUtils() {}

    public static boolean isBlank(String text) {
        return text == null || text.trim().isEmpty();
    }
}

// 调用方式：StringUtils.isBlank(name)
```

### Dart 代码示例
```dart
// 静态扩展方法：直接为 String? 添加成员方法和 getter，无需修改原类源码
extension NullableStringX on String? {
  bool get isBlank => this == null || this!.trim().isEmpty;

  String orDefault(String fallback) => isBlank ? fallback : this!;
}

void demo() {
  String? name;
  // 自然面向对象点号调用，且 IDE 自动补全极其友好
  print(name.isBlank); // true
  print(name.orDefault('Guest')); // Guest
}
```

### 底层思想与实际开发差异
- **编译期静态分发**：Dart 的 `extension` 不是动态给原型打猴子补丁（Monkey Patch），而是**编译期静态解析**的语法糖，零运行时性能损耗。
- **注意点**：因为是静态分发，如果把变量声明为 `dynamic`，扩展方法将无法生效；在 Flutter 开发中，给 `BuildContext` 写 `context.theme`、`context.mediaQuery` 扩展是标配工程技巧。

---

## 9. Dart 的 `List`、`Set`、`Map` 与 Java 集合

### Java 代码示例
```java
import java.util.*;

public class CollectionDemo {
    public void run() {
        List<String> list = new ArrayList<>(List.of("a", "b"));
        Set<Integer> set = new HashSet<>(Set.of(1, 2));
        Map<String, Integer> map = new HashMap<>(Map.of("k1", 1));

        // Java 没有集合字面量和集合内 if/for 语法
        boolean includeC = true;
        if (includeC) {
            list.add("c");
        }
    }
}
```

### Dart 代码示例
```dart
void run() {
  final includeC = true;
  final extra = ['d', 'e'];

  // 一等公民字面量 + 集合内 if / for / 展开运算符 ...
  final list = <String>[
    'a',
    'b',
    if (includeC) 'c',
    ...extra,
    for (var i = 1; i <= 2; i++) 'item_$i',
  ];

  final set = <int>{1, 2, 3}; // 注意：空 Set 必须写 <int>{}，单独 {} 是 Map！
  final map = <String, int>{'k1': 1, 'k2': 2};

  print('$list | $set | $map');
}
```

### 底层思想与实际开发差异
- **极简字面量与声明式构建**：Dart 默认的 `[]`、`{}`、`{k: v}` 字面量直接创建可增长的 `List`、保持插入顺序的 `LinkedHashSet` 与 `LinkedHashMap`（而 Java 默认 `HashMap`/`HashSet` 不保序）。
- **集合 `if` / `for` / `...`**：专门为声明式构建树形结构（尤其是 Flutter 的 `children: [...]`）而设计，大幅减少临时可变集合的命令式 `add()` 代码。

---

## 10. Dart 的集合扩展方法与 Java `Stream`

### Java 代码示例
```java
import java.util.List;

public class StreamCompare {
    public List<String> activeNames(List<String> raw) {
        // Java 需要显式 .stream() 开启流水线，最后 .toList() 终止
        return raw.stream()
                .filter(name -> !name.isBlank())
                .map(String::toUpperCase)
                .toList();
    }
}
```

### Dart 代码示例
```dart
List<String> activeNames(List<String> raw) {
  // Dart 的 Iterable 直接自带 where / map / expand / fold / any / every
  // 注意：where 和 map 返回的都是【惰性 Iterable】，调用 .toList() 才物化
  return raw
      .where((name) => name.trim().isNotEmpty)
      .map((name) => name.toUpperCase())
      .toList();
}
```

### 底层思想与实际开发差异
- **零 `.stream()` 样板噪音**：Dart 的集合方法直接定义在 `Iterable` 上，且保留了与 Java Stream 类似的**惰性求值**特性（避免产生中间临时列表）。
- **高频陷阱对比**：Java `Stream` 消费一次就关闭（再遍历抛异常）；Dart 的惰性 `Iterable` **每次遍历都会重新执行一遍 `map`/`where` 回调**，若回调开销大或有副作用，务必尽早 `.toList()` 物化结果。

---

## 11. Dart 的 `Future` 与 Java `CompletableFuture`

### Java 代码示例
```java
import java.util.concurrent.CompletableFuture;

public class FutureCompare {
    public CompletableFuture<String> loadProfile(String userId) {
        return CompletableFuture.supplyAsync(() -> "User:" + userId)
                .thenApply(name -> name.toUpperCase())
                .exceptionally(ex -> "FALLBACK");
    }
}
```

### Dart 代码示例
```dart
Future<String> loadProfile(String userId) {
  return Future.delayed(const Duration(milliseconds: 50), () => 'User:$userId')
      .then((name) => name.toUpperCase())
      .catchError((Object error) => 'FALLBACK');
}

// 并行等待多个 Future（对标 CompletableFuture.allOf）
Future<void> parallelDemo() async {
  final results = await Future.wait([
    loadProfile('1'),
    loadProfile('2'),
  ]);
  print(results);
}
```

### 底层思想与实际开发差异
- **执行线程截然不同**：Java 的 `supplyAsync` 默认把任务丢进 `ForkJoinPool.commonPool()` 多线程执行；Dart 的 `Future` 默认在**当前 Isolate 的单线程事件循环**中调度，不创建系统线程、无上下文切换开销、无共享内存竞态。
- **Dart 3 并发元组**：除了 `Future.wait`（要求元素同类型或退化为 `Object`），Dart 3 提供了 `(futureA, futureB).wait` 扩展，可以直接返回强类型 Record `(A, B)`！

---

## 12. Dart 的 `Stream` 与 Java `Stream`、Reactive Streams

### Java 代码示例
```java
// 注意：Java 的 java.util.stream.Stream 是同步集合流水线（对标 Dart Iterable）
// 与 Dart Stream 真正对标的是 Reactive Streams（如 Project Reactor 的 Flux）
/*
Flux<Integer> ticks = Flux.interval(Duration.ofMillis(100))
    .take(3)
    .map(n -> n.intValue() * 10);
ticks.subscribe(System.out::println);
*/
```

### Dart 代码示例
```dart
// Dart Stream 是语言原生的【异步事件流】，支持 async* 生成器语法
Stream<int> tickStream(int count) async* {
  for (var i = 1; i <= count; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    yield i * 10; // 逐个发射异步事件
  }
}

Future<void> demo() async {
  // 像遍历普通列表一样使用 await for 消费异步流
  await for (final value in tickStream(3)) {
    print('Received: $value');
  }
}
```

### 底层思想与实际开发差异
- **切勿望文生义**：Java `java.util.stream.Stream` = Dart `Iterable`（同步拉取）；Dart `Stream` = Reactor `Flux` / RxJava `Observable`（异步推送，0 到 N 个事件）。
- **单订阅 vs 广播**：Dart `Stream` 默认是**单订阅流（Single-subscription）**，只能被 `listen` 一次（适合文件流、HTTP 响应）；需要多监听者（如事件总线、状态流）时需使用 `StreamController.broadcast()` 或 `.asBroadcastStream()`。

---

## 13. Dart 的 `async/await` 与 Java 异步编程

### Java 代码示例
```java
import java.util.concurrent.CompletableFuture;

public class AsyncCompare {
    // 传统 Java 异步靠回调链编排，容易嵌套；或需 Java 21+ 虚拟线程同步阻塞风格
    public CompletableFuture<String> fetchSummary(String id) {
        return fetchUser(id)
                .thenCompose(user -> fetchOrders(user))
                .thenApply(orders -> "Summary: " + orders);
    }

    private CompletableFuture<String> fetchUser(String id) {
        return CompletableFuture.completedFuture("Alice");
    }

    private CompletableFuture<String> fetchOrders(String user) {
        return CompletableFuture.completedFuture(user + "-3-orders");
    }
}
```

### Dart 代码示例
```dart
// Dart 原生支持 async/await，用同步的直觉写异步代码，支持标准 try/catch/finally
Future<String> fetchSummary(String id) async {
  try {
    final user = await _fetchUser(id);
    final orders = await _fetchOrders(user);
    return 'Summary: $orders';
  } catch (error, stackTrace) {
    print('Failed: $error\n$stackTrace');
    rethrow;
  }
}

Future<String> _fetchUser(String id) async => 'Alice';
Future<String> _fetchOrders(String user) async => '$user-3-orders';
```

### 底层思想与实际开发差异
- **状态机编译**：`async/await` 本质上是编译器把函数拆分成状态机挂起与恢复，不会阻塞操作系统线程，在 `await` 等待网络 I/O 时，事件循环会继续渲染 UI 帧和处理用户点击。
- **异常处理统一**：`try/catch` 直接捕获异步链路中的所有异常，不再像 Java 回调链那样需要在 `handle`/`exceptionally` 里处理被包成 `CompletionException` 的异常。

---

## 14. Dart 的 `Isolate` 与 Java `Thread`

### Java 代码示例
```java
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;

public class ThreadDemo {
    public int heavySum() throws Exception {
        // Java 线程共享堆内存，需要自行保证线程安全
        try (ExecutorService pool = Executors.newSingleThreadExecutor()) {
            Future<Integer> future = pool.submit(() -> {
                int sum = 0;
                for (int i = 0; i < 1_000_000; i++) sum += i;
                return sum;
            });
            return future.get();
        }
    }
}
```

### Dart 代码示例
```dart
import 'dart:isolate';

// Dart Isolate 拥有完全独立的堆内存和事件循环，不共享任何可变状态
Future<int> heavySum() {
  // Dart 2.19+ 提供的 Isolate.run：一键在后台 Isolate 执行计算并自动回收
  return Isolate.run(() {
    var sum = 0;
    for (var i = 0; i < 1000000; i++) {
      sum += i;
    }
    return sum;
  });
}
```

### 底层思想与实际开发差异
- **Actor 模型（不通过共享内存通信，而通过通信共享内存）**：Isolate 之间无法直接读写彼此的变量，因此根本不存在 `volatile`、`synchronized`、死锁或可见性问题。
- **何时用 `Isolate`**：网络请求、文件读写等 I/O 操作不需要开 Isolate，直接 `async/await` 即可；只有单次耗时超过 **16ms（一帧预算）** 的纯 CPU 计算（大 JSON 解析、加密、图像处理）才需要 `Isolate.run()`。

---

## 15. Dart 的泛型与 Java 泛型

### Java 代码示例
```java
import java.util.ArrayList;
import java.util.List;

public class GenericDemo {
    public void run() {
        List<String> list = new ArrayList<>();
        // Java 泛型在编译期被【类型擦除】为原始类型 List
        // System.out.println(list instanceof List<String>); // 编译报错！
        System.out.println(list instanceof List<?>);
    }
}
```

### Dart 代码示例
```dart
class Box<T> {
  final T value;
  const Box(this.value);

  // Dart 泛型在运行时完整保留（Reified Generics）！
  bool isSameType(Object? other) => other is T;
  Type get innerType => T;
}

void run() {
  final list = <String>['dart'];
  print(list is List<String>); // true！运行时精确判断
  print(list is List<int>);    // false！

  const box = Box<int>(42);
  print(box.innerType);        // int
  print(box.isSameType(100));  // true
}
```

### 底层思想与实际开发差异
- **真泛型 vs 类型擦除**：Java 为兼容 JDK 1.4 采用了类型擦除，导致反射时必须传 `Class<T>` 或 `TypeReference<T>`；Dart 从诞生起就是真泛型，运行时可以精确拿到 `T`，让依赖注入容器和状态管理 API 极为简洁。
- **重要差异——集合默认协变**：Java 中 `List<Dog>` 不是 `List<Animal>` 的子类型（不变性，需用 `? extends Animal`）；而 Dart 中 **`List<Dog>` 是 `List<Animal>` 的子类型（协变）**，虽然方便，但往被当成 `List<Animal>` 引用的 `List<Dog>` 里 `add(Cat())` 会在运行时抛出 `TypeError`！

---

## 16. Dart 的 `Records`、`Patterns`、`Sealed Class` 与 Java 相关特性

### Java 代码示例
```java
// Java 17/21 同样引入了 sealed interface、record 和 switch 模式匹配
sealed interface LoadState permits Loading, Loaded, Failed {}
record Loading() implements LoadState {}
record Loaded(String data) implements LoadState {}
record Failed(String reason) implements LoadState {}

public class PatternDemo {
    public String render(LoadState state) {
        return switch (state) {
            case Loading() -> "Loading...";
            case Loaded(var data) -> "Data: " + data;
            case Failed(var reason) -> "Error: " + reason;
        };
    }
}
```

### Dart 代码示例
```dart
// Dart 3：sealed class + 模式匹配 + 匿名轻量级 Record（无需预先定义类！）
sealed class LoadState {
  const LoadState();
}

final class Loading extends LoadState {
  const Loading();
}

final class Loaded extends LoadState {
  final String data;
  const Loaded(this.data);
}

final class Failed extends LoadState {
  final String reason;
  const Failed(this.reason);
}

// Record：零类定义直接返回多个命名/位置值
({int statusCode, String body}) fetchRaw() => (statusCode: 200, body: 'OK');

String render(LoadState state) {
  // 穷尽式 switch 表达式：漏写任何子类直接编译报错，无需 default
  return switch (state) {
    Loading() => 'Loading...',
    Loaded(:final data) => 'Data: $data',
    Failed(reason: final msg) => 'Error: $msg',
  };
}
```

### 底层思想与实际开发差异
- **Java `record` vs Dart `Record`**：Java `record` 本质上仍是**具名类**（Nominally Typed），必须先声明类名；Dart `Record` 是**结构化类型（Structurally Typed）的匿名元组**，如 `(int, String)` 或 `({int x, int y})`，自带值相等 `==` 与 `hashCode`，特别适合多返回值和临时复合键。
- **`sealed class` 穷尽检查**：两者思想高度一致，都是代数数据类型（ADT）的最佳实践，在 Flutter 状态建模中极为常用。

---

## 17. Dart 的级联运算符与 Java 链式调用

### Java 代码示例
```java
public class PaintConfig {
    private String color;
    private double strokeWidth;

    // Java 必须让每个 setter 显式 return this 才能链式调用
    public PaintConfig setColor(String color) {
        this.color = color;
        return this;
    }

    public PaintConfig setStrokeWidth(double strokeWidth) {
        this.strokeWidth = strokeWidth;
        return this;
    }
}
```

### Dart 代码示例
```dart
class PaintConfig {
  String color = 'black';
  double strokeWidth = 1.0;

  void apply() => print('Paint($color, $strokeWidth)');
}

void demo() {
  // 级联运算符 .. 返回的是【原对象本身】，而不是方法返回值！
  // 即使原类是第三方库且方法返回 void，也能优雅链式配置
  final config = PaintConfig()
    ..color = 'blue'
    ..strokeWidth = 2.5
    ..apply();

  // 空安全级联 ?..：仅当对象非空时才执行后续链式操作
  PaintConfig? optionalConfig;
  optionalConfig
    ?..color = 'red'
    ..apply();

  print(config.color);
}
```

### 底层思想与实际开发差异
- **不侵入类设计**：Java 的链式调用要求类作者提前设计 `return this` 或单独写 Builder；Dart 的 `..` 由语言语法保证，任何对象（包括 `List` 的 `..add(1)..sort()`）都能立刻链式操作。

---

## 18. Dart 的函数类型与 Java Lambda

### Java 代码示例
```java
import java.util.function.BiFunction;
import java.util.function.Function;

public class FunctionDemo {
    public void run() {
        // Java 的 Lambda 必须依附于某个 @FunctionalInterface（如 Function / BiFunction）
        Function<Integer, Integer> doubler = x -> x * 2;
        BiFunction<Integer, Integer, Integer> adder = Integer::sum;
        System.out.println(adder.apply(doubler.apply(3), 4));
    }
}
```

### Dart 代码示例
```dart
// Dart 中函数是一等公民（Function 对象），无需包装为单方法接口
typedef IntMapper = int Function(int value);

int applyTwice(int value, IntMapper mapper) => mapper(mapper(value));

void run() {
  // 匿名函数与箭头函数 =>
  int doubler(int x) => x * 2;

  // 支持词法闭包，且可直接引用局部可变变量（Java 要求 effectively final！）
  var callCount = 0;
  final trackedDoubler = (int x) {
    callCount++;
    return doubler(x);
  };

  print(applyTwice(3, trackedDoubler)); // 12
  print('Called $callCount times');     // 2
}
```

### 底层思想与实际开发差异
- **闭包捕获能力**：Java Lambda 只能捕获 `final` 或 `effectively final` 的局部变量（因为担心多线程竞态）；Dart 闭包可以自由读写外层作用域的可变局部变量。
- **Tear-off（方法撕裂）**：类似 Java 的 `System.out::println`，Dart 直接写 `list.forEach(print)` 或 `names.map(User.fromName)` 即可把函数/构造函数作为参数传递。

---

## 19. Dart 的命名构造函数与 Java 多构造器

### Java 代码示例
```java
public class Point {
    private final double x;
    private final double y;

    // Java 构造器必须与类名同名，当参数类型相同时（如笛卡尔坐标 vs 极坐标）无法重载！
    public Point(double x, double y) {
        this.x = x;
        this.y = y;
    }

    // 只能退而求其次写成静态工厂方法
    public static Point fromPolar(double radius, double angle) {
        return new Point(radius * Math.cos(angle), radius * Math.sin(angle));
    }
}
```

### Dart 代码示例
```dart
import 'dart:math' as math;

class Point {
  final double x;
  final double y;

  // 默认构造函数
  const Point(this.x, this.y);

  // 命名构造函数 1：原点（重定向构造函数）
  const Point.origin() : this(0, 0);

  // 命名构造函数 2：极坐标（使用初始化列表计算 final 字段）
  Point.fromPolar(double radius, double angle)
      : x = radius * math.cos(angle),
        y = radius * math.sin(angle);

  // 命名构造函数 3：JSON 反序列化（Dart 社区绝对主流惯例）
  Point.fromJson(Map<String, Object?> json)
      : x = (json['x'] as num).toDouble(),
        y = (json['y'] as num).toDouble();
}
```

### 底层思想与实际开发差异
- **语义自解释 + 消除参数签名冲突**：命名构造函数（`ClassName.identifier`）既保留了构造函数的身份（可用于初始化列表、`const` 构造、子类 `super.named()` 调用），又拥有静态工厂方法的可读性。
- 在 Flutter 中随处可见：`EdgeInsets.all(16)`、`EdgeInsets.symmetric(horizontal: 8)`、`ListView.builder(...)` 全都是命名构造函数。

---

## 20. Dart 的库、`import/export` 与 Java `package/import`

### Java 代码示例
```java
package com.example.order;

import com.example.user.User;
// Java 同名类冲突时，其中一个必须写冗长的全限定类名
// import com.example.legacy.User; // 冲突！
```

### Dart 代码示例
```dart
// 1. 无需在文件顶部声明 package 路径，目录结构即路径
// 2. 支持按需导入 show、排除导入 hide、别名导入 as 解决命名冲突
import 'package:dart_exercise/01_basic/variables.dart' as basic_vars;
import 'dart:math' show max, min;
import 'dart:convert' hide latin1;

// 3. export 桶文件（Barrel File）：聚合导出对外公开 API
// export 'src/order_model.dart';
// export 'src/order_service.dart' show OrderService;

// 4. 库级私有：下划线 _ 开头仅在当前库（文件）可见，跨库不可访问
class _InternalHelper {
  static int compute() => max(1, min(5, 3));
}

void demo() {
  print(_InternalHelper.compute());
  print(basic_vars.runtimeType);
}
```

### 底层思想与实际开发差异
- **告别命名冲突噩梦**：Java 中遇到两个同名 `User` 或 `Date` 类时非常痛苦；Dart 通过 `import '...' as alias;` 一行解决。
- **隐藏内部实现**：Dart 包的规范约定是把内部实现放在 `lib/src/` 下，然后在 `lib/my_package.dart` 中通过 `export` 精选对外暴露的公共 API，相当于轻量化的 Java JPMS（`module-info.java`）。
