// ============================================================================
// 04_oop / 06. 混入（Mixins、on 约束与线性化 MRO）
// ============================================================================
//
// 【1. 知识点说明】
// Dart 是单继承语言，但通过 `mixin` 与 `with` 关键字，可以在**多个不相关的类层级之间复用带有状态和行为的代码**，
// 同时避免了 C++ 多重继承经典的“菱形继承（Diamond Problem）”二义性。
//
// 核心机制：
// 1. `mixin` 定义可复用的能力片段（可包含实例字段/状态、具体方法、抽象方法，但不能声明构造函数）。
// 2. `with` 将一个或多个 mixin 混入宿主类：`class A extends Base with M1, M2`。
// 3. `on` 宿主约束：`mixin Flyable on Animal` 限制该 mixin 只能混入 `Animal` 及其子类，
//    并允许在 mixin 内部通过 `super` 安全调用 `Animal` 的方法或读取其属性。
// 4. 多 Mixin 线性化（Linearization / MRO）：
//    `class D extends Base with M1, M2` 在继承链上等价于 `Base -> Base+M1 -> Base+M1+M2 -> D`，
//    **右侧 Mixin 覆盖左侧 Mixin**（后来者居上），且 `super.foo()` 会沿着这条线性链逐级向左回溯！
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法（Java 8+ 的 `interface default` 方法无法持有实例字段！）：
// ```java
// public interface Loggable {
//     // 编译错误！Java 接口字段默认都是 public static final，不能持有每个对象独立的实例状态！
//     // int logCount = 0; // 这是静态常量，不是实例字段
//
//     default void log(String msg) {
//         System.out.println("[LOG] " + msg);
//     }
// }
// // 如果想要复用“带状态”的能力（例如每个对象独立维护 logCount 或监听器列表），
// // Java 只能靠“组合 + 手写转发样板代码”或“强行抽基类（占掉唯一单继承名额）”。
// ```
//
// Dart 写法（`mixin` 可以直接持有独立的实例状态！）：
// ```dart
// mixin TimestampedLogger {
//   int _logCount = 0; // 每个混入该 mixin 的对象都拥有自己独立的实例字段！
//   int get logCount => _logCount;
//
//   void log(String msg) {
//     _logCount++;
//     print('[#$logCount] $msg');
//   }
// }
//
// class OrderService with TimestampedLogger { ... }
// ```
//
// 底层差异分析：
// - **与 Java `interface default` 的本质差异**：
//   1. **实例状态（Instance State）**：Java 接口不能有非静态实例字段，因此 `default` 方法只能是无状态的，
//      或者被迫要求实现类再额外写 getter/setter 来托管状态；Dart 的 `mixin` 可以直接声明可变或不可变实例字段，
//      混入后直接成为宿主对象内存布局的一部分。
//   2. **冲突解决机制**：Java 中若实现两个接口包含同名 `default` 方法，编译直接报错，强制子类手动覆写解决；
//      Dart 采用确定性的线性化继承链（Mixin Application），右侧 Mixin 自动覆盖左侧同名方法，
//      并且右侧 Mixin 内部调用 `super.method()` 会精准链式调用到左侧 Mixin 的实现（装饰器链效果）！
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 声明顺序固定：`class Sub extends Super with M1, M2 implements I1, I2`
//    记住口诀：**先 `extends`，再 `with`，最后 `implements`**。
// 2. `mixin` 不能有构造函数：
//    因为它不是独立实例化的类；若需要在运行时初始化状态，可在字段声明处赋初值或用 `late`。
// 3. `mixin class`（Dart 3.0+）：
//    如果一个类型既想被当作普通类实例化/`extends`，又想被当作 `mixin` 用 `with` 混入，
//    Dart 3.0 要求显式声明为 `mixin class`（纯 `class` 不能再被 `with`）。
// 4. `on` 约束的威力：
//    `mixin Cacheable on Repository` 不仅限制了使用范围，还让 mixin 可以直接调用 `super.fetch()`
//    来拦截并增强父类方法（类似 AOP 切面编程）。
// ============================================================================

/// 1. 带实例状态的 Mixin（Java interface default 做不到这一点）
mixin ExecutionTracker {
  int _runCount = 0;
  final List<String> _history = <String>[];

  int get runCount => _runCount;
  List<String> get history => List<String>.unmodifiable(_history);

  void recordExecution(String action) {
    _runCount++;
    _history.add('#$_runCount: $action');
  }
}

/// 2. 演示 `on` 宿主约束与多 Mixin 线性化（MRO）链式拦截
abstract class DataFetcher {
  String fetch(String key);
}

class NetworkFetcher extends DataFetcher {
  @override
  String fetch(String key) {
    print('    [NetworkFetcher] 发起真实网络请求 key=$key');
    return 'payload($key)';
  }
}

/// 约束：只能混入 DataFetcher 的子类，因此可以安全调用 `super.fetch(key)`
mixin LoggingFetcher on DataFetcher {
  @override
  String fetch(String key) {
    print('  [LoggingFetcher] 开始拉取 -> $key');
    final String result = super.fetch(key); // 调用线性化链中的前一个实现
    print('  [LoggingFetcher] 拉取完成 <- $result');
    return result;
  }
}

/// 带状态（本地缓存 Map）的缓存 Mixin，同样限定在 DataFetcher 上
mixin CachingFetcher on DataFetcher {
  final Map<String, String> _cache = <String, String>{};

  @override
  String fetch(String key) {
    if (_cache.containsKey(key)) {
      print('  [CachingFetcher] 命中内存缓存 key=$key');
      return _cache[key]!;
    }
    print('  [CachingFetcher] 缓存未命中，透传给 super.fetch');
    final String value = super.fetch(key);
    _cache[key] = value;
    return value;
  }
}

/// 线性化顺序（MRO）：
/// Object -> DataFetcher -> NetworkFetcher -> +LoggingFetcher -> +CachingFetcher -> SmartFetcher
/// 调用 `smart.fetch()` 时，从最右侧 `CachingFetcher` 开始执行！
class SmartFetcher extends NetworkFetcher
    with ExecutionTracker, LoggingFetcher, CachingFetcher {
  String loadUser(String userId) {
    recordExecution('loadUser($userId)');
    return fetch('user:$userId');
  }
}

/// 调换 Mixin 顺序：LoggingFetcher 在最右侧，即使命中缓存也会记录外层日志
class VerboseSmartFetcher extends NetworkFetcher
    with CachingFetcher, LoggingFetcher {}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runMixinsDemo() {
  print('=== 06. 混入（Mixins、on 约束与线性化 MRO）===');

  // 1. 顺序：with LoggingFetcher, CachingFetcher（右侧 CachingFetcher 先拦截）
  print('-- 场景 A: CachingFetcher 在右侧（命中缓存时短路掉 Logging 和 Network）--');
  final SmartFetcher smart = SmartFetcher();
  print('第 1 次读取: ${smart.loadUser('42')}');
  print('第 2 次读取: ${smart.loadUser('42')}');
  print(
    'ExecutionTracker 独立实例状态: runCount=${smart.runCount}, history=${smart.history}',
  );

  // 2. 调换顺序：with CachingFetcher, LoggingFetcher（右侧 LoggingFetcher 在最外层）
  print('-- 场景 B: LoggingFetcher 在右侧（每次都先打日志再查缓存）--');
  final VerboseSmartFetcher verbose = VerboseSmartFetcher();
  verbose.fetch('order:99');
  verbose.fetch('order:99');

  // 3. 验证实例状态隔离：新建另一个 SmartFetcher，它的计数和缓存完全独立
  final SmartFetcher another = SmartFetcher();
  print('新实例 another.runCount = ${another.runCount}（与 smart 互不干扰）');
}

void main() => runMixinsDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 搞反多 Mixin 的覆盖优先级：
//    `with A, B` 中，是 **B 覆盖 A**（右侧胜出），而不是左侧胜出！
//    如果 B 里写了 `super.foo()`，它会调用 A 的 `foo()`；如果 A 里写了 `super.foo()`，它会调用 `extends` 的父类。
// 2. 在 `mixin` 中写构造函数：
//    `mixin Foo { Foo(); }` 会直接编译报错，因为 mixin 不能拥有生成式构造函数。
// 3. 忽视 `on` 约束的前置条件：
//    如果 `mixin B on A`，那么 `class C with B` 会报错，因为 `C` 没有继承或实现 `A`；
//    必须写成 `class C extends A with B`（或者前面的 mixin 已经提供了 `A` 的实现）。
// 4. Dart 3.0 起试图 `with` 一个普通的 `class`：
//    旧代码常见 `class Foo {}` 然后 `class Bar with Foo {}`，在 Dart 3.0+ 中会报错！
//    如果某类型需要同时当普通类和 mixin 使用，必须显式声明为 `mixin class Foo {}`。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 定义一个 `mixin Retryable on DataFetcher`，内部维护 `int maxRetries = 3;` 状态，
//    覆写 `fetch(String key)`，当 `super.fetch(key)` 抛出异常时自动重试最多 `maxRetries` 次。
// 2. [理解题] 画出 `class X extends Base with M1, M2, M3` 的完整方法解析顺序（MRO），
//    并说明：如果 `M1`、`M2`、`M3` 都覆写了 `greet()` 且各自都调用了 `super.greet()`，
//    最终打印的执行顺序是什么？
// 3. [实战题] 思考你平时在 Java 项目中为了避免多继承而写的“工具委托类（Delegate）”，
//    设计一个 `EventEmitter` mixin（持有私有监听器列表，提供 `on` / `emit` / `clear` 方法），
//    让两个完全不相关的类 `DownloadTask` 和 `ChatRoom` 同时 `with EventEmitter` 获得事件发布能力。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - 动画控制器必备：`SingleTickerProviderStateMixin` 和 `TickerProviderStateMixin`，
//   它们使用 `on State<T>` 约束，只能混入 Flutter 的 `State` 子类，自动绑定生命周期管理帧回调 Ticker。
// - 页面保活：`AutomaticKeepAliveClientMixin` 混入 TabView 子页面的 `State`，防止切换 Tab 时销毁重建。
// - 状态监听：`ChangeNotifier` 在 Flutter 中定义为 `mixin class`，既可以 `extends ChangeNotifier` 也可以 `with ChangeNotifier`。
// ============================================================================
