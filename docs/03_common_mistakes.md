# Java 工程师转 Dart / Flutter 最容易踩的 16 个真实深坑

> 经验越丰富的 Java 工程师，在写 Dart 时越容易被“肌肉记忆”反噬。本文精选 **16 个真实项目中最高频的踩坑场景**，每条均给出 **错误写法 -> 原因剖析 -> 正确写法**，建议编码前通读，踩坑时速查。

---

## 坑 1：类字段（实例变量）无法自动空安全类型提升

### 错误写法
```dart
class UserProfile {
  String? nickname; // 可变或公开的实例字段

  void printUpper() {
    if (nickname != null) {
      // 编译报错：The property 'toUpperCase' can't be unconditionally accessed
      // print(nickname.toUpperCase());
    }
  }
}
```

### 原因剖析
Java 开发者习惯判空后直接使用成员变量。但在 Dart 中，公开字段（非私有 `final` 字段）可能被子类用自定义 `getter` 重写，导致两次读取返回不同的值（第一次非空，第二次返回 `null`），因此编译器**禁止对非私有/非 `final` 字段做空安全类型提升**。

### 正确写法
```dart
class UserProfile {
  String? nickname;

  void printUpper() {
    // 最佳实践：先拷贝到局部变量，再判空触发类型提升
    final currentName = nickname;
    if (currentName != null) {
      print(currentName.toUpperCase());
    }
  }
}
// 注：Dart 3.2+ 已支持【私有 final 字段】的类型提升（如 final String? _nickname;）
```

---

## 坑 2：`{}` 空花括号是 `Map`，不是 `Set`

### 错误写法
```dart
void demo() {
  final visited = {}; // 推断类型为 Map<dynamic, dynamic>，不是 Set！
  // visited.add('home'); // 运行时报错：NoSuchMethodError: 'add' not found on _Map
}
```

### 原因剖析
Dart 早期先引入了 `Map` 字面量 `{}`，后来才引入 `Set` 字面量。为了向下兼容，没有任何类型参数和元素的 `{}` 永远被解析为 `Map<dynamic, dynamic>`。

### 正确写法
```dart
void demo() {
  final visited = <String>{};      // 方式 1：指定泛型参数（推荐）
  final Set<String> visited2 = {}; // 方式 2：左侧显式声明 Set 类型
  visited.add('home');
  visited2.add('profile');
}
```

---

## 坑 3：惰性 `Iterable` 多次遍历导致重复计算与副作用

### 错误写法
```dart
void demo() {
  final ids = [1, 2, 3];
  final mapped = ids.map((id) {
    print('Expensive call for $id'); // 每次遍历都会重新执行！
    return id * 10;
  });

  print('Length: ${mapped.length}'); // 触发第 1 遍计算
  print('First: ${mapped.first}');   // 触发第 2 遍计算
  print('List: ${mapped.toList()}'); // 触发第 3 遍计算
}
```

### 原因剖析
Java `Stream` 是一次性管道，重复消费会抛 `IllegalStateException`；Dart 的 `map`/`where` 返回的是惰性 `Iterable`，**每次迭代都会从头重算**。如果在回调里发请求或构造对象，会产生难以察觉的重复执行 Bug。

### 正确写法
```dart
void demo() {
  final ids = [1, 2, 3];
  // 需要多次访问或包含重计算/副作用时，立即调用 .toList() 物化
  final mapped = ids.map((id) => id * 10).toList();

  print('Length: ${mapped.length}');
  print('First: ${mapped.first}');
}
```

---

## 坑 4：忘记 `await` 导致异步异常逃逸与时序错乱

### 错误写法
```dart
Future<void> saveOrder() async {
  // 忘记写 await！函数会立刻返回，外层 try/catch 根本抓不到 _writeDb 抛出的异常
  _writeDb();
  print('Order saved!'); // 实际上数据库还没写完就打印了成功
}

Future<void> _writeDb() async {
  await Future<void>.delayed(const Duration(milliseconds: 50));
  throw StateError('DB timeout');
}
```

### 原因剖析
在 Java 中同步调用方法必然按顺序执行；而在 Dart 中，调用一个返回 `Future` 的函数如果不写 `await`，它只会把任务排进事件队列然后立即继续下一行，变成“游离异步任务（Unawaited Future）”。

### 正确写法
```dart
Future<void> saveOrder() async {
  await _writeDb(); // 明确等待完成并纳入当前 try/catch 作用域
  print('Order saved!');
}
// 工程建议：在 analysis_options.yaml 中开启 unawaited_futures 规则让编译器强制检查
```

---

## 坑 5：集合协变导致运行时 `TypeError`

### 错误写法
```dart
class Animal {}
class Dog extends Animal {}
class Cat extends Animal {}

void demo() {
  final List<Dog> dogs = [Dog()];
  final List<Animal> animals = dogs; // Dart 允许协变赋值，编译通过！
  animals.add(Cat()); // 运行时崩溃：TypeError: Instance of 'Cat': type 'Cat' is not a subtype of type 'Dog'
}
```

### 原因剖析
Java 的泛型集合是**不变的**（`List<Dog>` 不能赋值给 `List<Animal>`），在编译期就堵死了这个问题；Dart 为简化语法设计为**协变**，但因为 Dart 泛型运行时不擦除，底层真实对象仍是 `List<Dog>`，写入 `Cat` 时运行时立即崩溃。

### 正确写法
```dart
void demo() {
  final List<Dog> dogs = [Dog()];
  // 若需要作为宽类型集合并修改，创建新拷贝（显式指定宽泛型类型）
  final List<Animal> animals = List<Animal>.of(dogs);
  animals.add(Cat()); // 安全！

  // 或者对外只暴露不可修改视图 Iterable<Animal>
  final Iterable<Animal> readOnlyAnimals = dogs;
  print(readOnlyAnimals.length);
}
```

---

## 坑 6：把 `late` 当成“绕过空安全”的捷径

### 错误写法
```dart
class AuthController {
  late String token; // 以为像 Java 字段一样可以先不初始化

  bool get isLoggedIn => token.isNotEmpty; // 未赋值前访问直接抛出 LateInitializationError！
}
```

### 原因剖析
Java 习惯把字段先留空（默认 `null`），等 `init()` 再赋值。在 Dart 中，滥用 `late` 等于向编译器签下“我保证在读取前一定会赋值”的军令状，一旦某个分支忘了初始化，线上直接崩溃且连 `if (token != null)` 都写不了。

### 正确写法
```dart
class AuthController {
  String? _token; // 允许未登录状态就老老实实用可空类型 String?

  bool get isLoggedIn => (_token ?? '').isNotEmpty;

  void login(String token) => _token = token;
}
// 仅在 100% 确定生命周期内先赋值后读取（如 Flutter State.initState 中的 Controller）或懒加载 final 字段时才用 late
```

---

## 坑 7：把 `==` 当成 Java 的引用地址比较

### 错误写法
```dart
void demo() {
  final a = 'hello';
  final b = String.fromCharCodes('hello'.codeUnits);
  // Java 开发者常担心 == 比较地址而去寻找 .equals() 方法（Dart 根本没有 .equals()）
  // 或者反过来以为两个对象的 == 一定比较内存地址
  print(a == b); // true（String 重写了 == 比较值）
}
```

### 原因剖析
在 Java 中，`==` 永远比较对象引用地址，值相等靠 `.equals()`；在 Dart 中，**`==` 是可重载操作符**（默认比较引用，但 `String`、数字、Record 及自定义值对象都会重写 `==` 做值比较）。

### 正确写法
```dart
void demo() {
  final a = 'hello';
  final b = String.fromCharCodes('hello'.codeUnits);

  print(a == b);          // 比较值相等 -> true
  print(identical(a, b)); // 真正比较是否为同一内存引用（对标 Java ==）
}
```

---

## 坑 8：忘记关闭 `StreamController` 或取消 `StreamSubscription`

### 错误写法
```dart
import 'dart:async';

class PriceTicker {
  final _controller = StreamController<double>.broadcast();
  Stream<double> get stream => _controller.stream;

  void startListening() {
    // 没有保存 StreamSubscription，也没有在销毁时 cancel 和 close -> 内存泄漏！
    stream.listen((price) => print(price));
  }
}
```

### 原因剖析
在 Flutter 页面频繁创建与销毁的场景下，未取消的广播流订阅会一直持有页面（`State`）的闭包引用，导致页面销毁后仍收到回调甚至触发 `setState() called after dispose()` 崩溃。

### 正确写法
```dart
import 'dart:async';

class PriceTicker {
  final _controller = StreamController<double>.broadcast();
  StreamSubscription<double>? _subscription;

  Stream<double> get stream => _controller.stream;

  void startListening() {
    _subscription = stream.listen((price) => print(price));
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }
}
```

---

## 坑 9：误以为 `final` 集合不可变，或把运行时值赋给 `const`

### 错误写法
```dart
void demo() {
  // 错误 1：DateTime.now() 是运行时计算，不能用 const
  // const now = DateTime.now();

  // 错误 2：以为 final list 不能被外部修改
  final permissions = ['read'];
  permissions.add('admin'); // 竟然修改成功了！
}
```

### 原因剖析
`final` 只锁定变量引用本身，不锁定对象内部状态；`const` 要求所有参与构造的字段在编译期就是常量。

### 正确写法
```dart
void demo() {
  final now = DateTime.now(); // 运行时常量用 final
  const defaultPermissions = ['read']; // 编译期真不可变集合用 const

  // 运行时生成的集合若要禁止修改，使用 List.unmodifiable
  final runtimeReadOnly = List<String>.unmodifiable(['read', now.year.toString()]);
  print('$defaultPermissions | $runtimeReadOnly');
}
```

---

## 坑 10：在 `forEach` 中写 `async` 回调，以为会顺序等待

### 错误写法
```dart
Future<void> processAll(List<int> ids) async {
  // 灾难！forEach 不会 await 返回的 Future，所有任务会瞬间并发发出，且函数提前结束
  ids.forEach((id) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    print('Done $id');
  });
  print('All finished!'); // 会在所有 Done 之前先打印！
}
```

### 原因剖析
`Iterable.forEach` 的签名是 `void forEach(void Function(E) action)`，它直接丢弃回调返回的 `Future`，根本不知道回调是异步的。

### 正确写法
```dart
// 场景 A：需要严格顺序执行 -> 使用标准 for-in 循环
Future<void> processSequentially(List<int> ids) async {
  for (final id in ids) {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    print('Done $id');
  }
  print('All finished!');
}

// 场景 B：需要并发执行并等待全部完成 -> 使用 Future.wait
Future<void> processConcurrently(List<int> ids) async {
  await Future.wait(ids.map((id) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    print('Done $id');
  }));
  print('All finished!');
}
```

---

## 坑 11：整数除法 `/` 返回 `double` 而非 `int`

### 错误写法
```dart
void demo() {
  final int a = 5;
  final int b = 2;
  // 编译报错：A value of type 'double' can't be assigned to a variable of type 'int'
  // int half = a / b;
}
```

### 原因剖析
在 Java 中 `5 / 2` 的结果是整数 `2`（截断小数）；在 Dart 中 `/` **永远执行浮点除法**，返回 `double`（`2.5`）。

### 正确写法
```dart
void demo() {
  const a = 5;
  const b = 2;
  final double exact = a / b;  // 2.5
  final int truncated = a ~/ b; // 2（使用 ~/ 整除运算符）
  print('$exact, $truncated');
}
```

---

## 坑 12：JSON 反序列化后直接 `as List<String>` 强转失败

### 错误写法
```dart
import 'dart:convert';

void demo() {
  final raw = jsonDecode('{"tags": ["dart", "flutter"]}') as Map<String, dynamic>;
  // 运行时报错：type 'List<dynamic>' is not a subtype of type 'List<String>' in type cast
  final tags = raw['tags'] as List<String>;
  print(tags);
}
```

### 原因剖析
`jsonDecode` 在运行时无法预知列表元素类型，生成的永远是 `List<dynamic>`。由于 Dart 是**真泛型（不擦除）**，`List<dynamic>` 不是 `List<String>` 的子类型，直接 `as` 强转必挂。

### 正确写法
```dart
import 'dart:convert';

void demo() {
  final raw = jsonDecode('{"tags": ["dart", "flutter"]}') as Map<String, Object?>;
  // 使用 List<String>.from() 或 map 显式转换
  final tags = (raw['tags'] as List<Object?>).cast<String>().toList();
  // 或者更安全的写法：
  final safeTags = List<String>.from(raw['tags'] as List<Object?>);
  print('$tags | $safeTags');
}
```

---

## 坑 13：`implements` 普通类时遗漏隐式字段的 getter/setter

### 错误写法
```dart
class Config {
  int timeout = 30;
}

// 编译报错：Missing concrete implementations of 'getter Config.timeout' and 'setter Config.timeout'
// class MockConfig implements Config {}
```

### 原因剖析
Java 中字段不是接口的一部分；但在 Dart 中，每个公开实例字段都隐式生成了对应的 `getter`（非 `final` 字段还有 `setter`），`implements` 一个类必须把所有隐式访问器全部实现。

### 正确写法
```dart
class Config {
  int timeout = 30;
}

class MockConfig implements Config {
  @override
  int timeout = 5; // 用字段直接同时满足 getter 和 setter 契约
}
```

---

## 坑 14：误把 `_private` 当成 Java 的类级私有

### 错误写法（认知误区）
```dart
// 在同一个文件 account.dart 中：
class Account {
  int _balance = 100;
}

class Hacker {
  void steal(Account acc) {
    acc._balance = 0; // 竟然能编译通过！因为它们在同一个 Library 中
  }
}
```

### 原因剖析
Dart 没有类级私有，`_` 下划线表示的是**库级私有（Library-private）**。同一文件内的所有类都可以互访 `_` 成员。

### 正确写法
- 需要严格封装隔离的模块，请拆分为不同的 `.dart` 文件（不同 Library）。
- 同一文件内保持高内聚（通常只放一个主类及其紧密协作的私有辅助类）。

---

## 坑 15：捕获异常时丢弃 `StackTrace` 或用 `catch (e)` 吞掉程序级 `Error`

### 错误写法
```dart
void risky() {
  try {
    throw StateError('Invalid state');
  } catch (e) {
    // 1. 既抓了 Exception 又抓了 Error（如 NullCheckError/RangeError），掩盖了真实代码 Bug
    // 2. 重新抛出时用 throw e 会截断原始调用栈！
    print(e);
    throw e;
  }
}
```

### 原因剖析
Dart 区分 `Exception`（可预期的业务/I/O 异常）与 `Error`（程序逻辑错误，通常不应静默吞掉）。另外 `throw e` 会重置堆栈，排查线上问题极其困难。

### 正确写法
```dart
void risky() {
  try {
    throw const FormatException('Bad payload');
  } on FormatException catch (e, stackTrace) {
    // 使用 on 精准捕获特定异常，并同时拿到 stackTrace
    print('Format error: $e\n$stackTrace');
    rethrow; // 保留原始完整堆栈重新抛出
  }
}
```

---

## 坑 16：重写 `==` 却忘记同时重写 `hashCode`（或包含可变字段）

### 错误写法
```dart
class UserKey {
  final String id;
  const UserKey(this.id);

  @override
  bool operator ==(Object other) => other is UserKey && other.id == id;
  // 忘记重写 hashCode！放入 Set / Map 后根本查不到！
}
```

### 原因剖析
与 Java 规则完全相同，但 Dart 开发者在手写状态类时更容易漏写 `hashCode`，导致 `Set` 去重失效或 Flutter/Riverpod 状态比对误判。

### 正确写法
```dart
class UserKey {
  final String id;
  const UserKey(this.id);

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is UserKey && other.id == id);

  @override
  int get hashCode => Object.hash(runtimeType, id); // 推荐使用 Object.hash / Object.hashAll
}
```
