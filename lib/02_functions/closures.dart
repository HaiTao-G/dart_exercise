// ============================================================================
// 模块 02 - 函数：词法闭包（Lexical Closures vs Java effectively final 限制）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// 闭包（Closure）是一个**函数对象**，即使该函数在它原本的词法作用域（Lexical Scope）之外
// 被调用，它依然能够访问并**读写**其定义时外层作用域中的局部变量。
// Dart 是纯粹的词法作用域语言：变量的作用域在代码写下来的那一刻就由花括号嵌套层级静态决定。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java Lambda 捕获外部局部变量有著名的 "effectively final" 限制：
// int count = 0;
// Runnable inc = () -> {
//     // count++; // 编译报错！Variable used in lambda expression should be final or effectively final
// };
//
// // Java 开发者被迫用 AtomicInteger 或长度 1 的数组绕过限制：
// AtomicInteger counter = new AtomicInteger(0);
// IntSupplier next = () -> counter.incrementAndGet();
// ```
//
// 【Dart 写法】
// ```dart
// // Dart 闭包直接捕获变量的引用（heap-allocated box），允许自由修改外部局部变量！
// int Function() makeCounter({int start = 0}) {
//   int count = start;
//   return () {
//     count++; // 完全合法！每次调用都会递增同一个被捕获的 count
//     return count;
//   };
// }
// ```
//
// 【底层差异分析】
// - **为什么 Java 禁止修改局部变量，而 Dart 允许？**
//   1) Java 的局部基本类型变量分配在线程栈帧（Stack Frame）上，方法返回后栈帧销毁；
//      Java 选择“值拷贝”给 Lambda，并且考虑到多线程共享局部变量的并发安全问题，直接禁止修改。
//   2) Dart 编译器在分析到某个局部变量被内部闭包捕获时，会自动将该变量“提升（box）”到
//      堆内存中分配一个上下文对象（Context Object）。即使外层函数已经返回，只要闭包还存活，
//      被捕获的变量就一直存活，且同一个作用域内的多个闭包共享这份变量。
//   3) Dart 是单线程事件循环（Isolate 之间内存不共享），不存在多线程竞态修改栈帧的问题。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 状态封装：利用闭包可以不定义类就实现私有状态（类似前端的模块模式 / Hooks）。
// - 多个闭包共享同一份词法状态：例如一个工厂函数返回 `(increment, decrement, getValue)`
//   三个函数（Dart 3 Record），它们共同读写同一个外部局部变量。
// - 循环中的闭包捕获：
//   在 Dart 中，`for (int i = 0; i < 3; i++)` 的**每次迭代都会为 `i` 创建一份全新的绑定**，
//   不会出现早期 JavaScript `var i` 那样所有闭包都打印 `3` 的经典 bug！
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 闭包工厂：每次调用都创建一份相互独立的私有 `count` 状态。
int Function() _makeCounter({int start = 0, int step = 1}) {
  int count = start;
  return () {
    count += step;
    return count;
  };
}

/// 多个闭包共享同一份私有状态（使用 Dart 3 Record 返回多个操作函数）。
({void Function() inc, void Function() dec, int Function() value})
_createStateBox(int initial) {
  int current = initial;
  return (inc: () => current++, dec: () => current--, value: () => current);
}

/// 演示词法闭包捕获并修改外部局部变量、状态隔离与循环捕获。
void runClosuresDemo() {
  print('=== 02_functions / closures.dart ===');

  // 1) 捕获并修改外部局部变量（无需 Java 的 AtomicInteger / int[1] 技巧）
  final int Function() counterA = _makeCounter(start: 0, step: 1);
  final int Function() counterB = _makeCounter(start: 100, step: 10);

  print('counterA: ${counterA()}, ${counterA()}, ${counterA()}'); // 1, 2, 3
  print('counterB (独立状态): ${counterB()}, ${counterB()}'); // 110, 120

  // 2) 多个闭包共享同一个外层局部变量
  final box = _createStateBox(10);
  box.inc();
  box.inc();
  box.dec();
  print('共享状态盒当前值: ${box.value()}'); // 11

  // 3) 闭包用于累计计算（同样可直接修改外层局部 sum）
  int sum = 0;
  const List<int> prices = [12, 25, 38];
  void addPrice(int p) {
    sum += p;
  }

  for (final int price in prices) {
    addPrice(price);
  }
  print('通过闭包直接累加外部局部变量 sum = $sum');

  // 4) for 循环中每次迭代独立绑定循环变量
  final List<int Function()> tasks = <int Function()>[];
  for (int i = 0; i < 3; i++) {
    tasks.add(() => i * 10);
  }
  final List<int> taskResults = tasks.map((int Function() fn) => fn()).toList();
  print('for 循环闭包捕获结果（各自独立）: $taskResults'); // [0, 10, 20]
}

void main() => runClosuresDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在长生命周期回调中意外捕获了大对象或已销毁的 `BuildContext`，引发内存泄漏。
//   真相：只要闭包还在被监听器（如 `StreamSubscription`、`ChangeNotifier`）持有，
//   它捕获的所有外部对象都无法被 GC 回收！在 Flutter `State.dispose()` 中必须取消订阅/监听。
//
// 误区 2：以为把局部计数器放进闭包就绝对安全，忽略了“引用共享”的副作用。
//   真相：如果在循环外声明了 `int x = 0;`，循环里修改 `x` 并被多个闭包捕获，它们看到的
//   是同一个 `x` 的最终值；只有循环头 `for (int i = 0; ...)` 声明的变量才会每轮独立绑定。
//
// 误区 3：本应使用 `fold`/`reduce` 做纯函数聚合，却习惯性用外部可变变量 + `forEach` 闭包。
//   真相：虽然 Dart 允许在闭包里修改外部变量，但在集合聚合场景下 `fold` 更具声明性、
//   无副作用、更易阅读和测试。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写一个函数 `int Function(int) makeAdder(int base)`，返回一个闭包，
//   调用 `final add5 = makeAdder(5);` 后，`add5(10)` 返回 `15`。
//
// 练习 2（理解题）：
//   编写一个限流/一次性执行包装器 `void Function() once(void Function() action)`，
//   利用闭包捕获一个 `bool hasRun = false;`，确保无论返回的函数被调用多少次，
//   `action` 只会真正执行一次。
//
// 练习 3（实战题）：
//   编写一个简单的记忆化缓存装饰器 `R Function(T) memoize<T, R>(R Function(T) fn)`，
//   在闭包内部捕获一个 `Map<T, R> cache = {}`，命中缓存直接返回，未命中则计算并写入缓存，
//   用一个带 `print` 日志的平方或斐波那契计算验证缓存命中效果。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - 列表项点击回调捕获当前项：
//   `ListView.builder(itemBuilder: (context, index) { final item = items[index]; return ListTile(onTap: () => onSelect(item)); })`
//   闭包自然捕获了每一项对应的 `item` 和 `index`。
// - `setState(() { _count++; })`：传给 `setState` 的就是一个闭包，它直接捕获并修改当前
//   `State` 实例的状态字段。
// - 防抖（Debounce）/ 节流（Throttle）工具函数：在搜索框 `onChanged` 中，通常用闭包
//   持有 `Timer? _debounceTimer`，避免频繁发网络请求。
