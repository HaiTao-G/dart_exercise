// ============================================================================
// 模块 02 - 函数：高阶函数（Higher-Order Functions：函数作为参数与返回值、回调模式）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// 满足以下任一条件的函数称为高阶函数（Higher-Order Function）：
// 1) 接受一个或多个函数作为参数（典型代表：回调 Callback、过滤谓词 Predicate、比较器 Comparator）。
// 2) 返回一个函数作为结果（典型代表：函数工厂、装饰器/中间件、柯里化）。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 必须先选择或定义函数式接口（Function, BiPredicate, Consumer, Supplier）
// public static <T> List<T> filterList(List<T> items, Predicate<T> predicate) {
//     List<T> result = new ArrayList<>();
//     for (T item : items) {
//         if (predicate.test(item)) { // 需要记住接口的抽象方法名 test / apply / accept / get
//             result.add(item);
//         }
//     }
//     return result;
// }
// ```
//
// 【Dart 写法】
// ```dart
// // 直接把函数签名作为参数类型，调用时直接写 predicate(item)！
// List<T> filterList<T>(List<T> items, bool Function(T item) predicate) {
//   final List<T> result = <T>[];
//   for (final T item in items) {
//     if (predicate(item)) {
//       result.add(item);
//     }
//   }
//   return result;
// }
// ```
//
// 【底层差异分析】
// - Java 8 提供了 40 多个内置函数式接口（`Function`、`BiFunction`、`IntUnaryOperator`、
//   `ObjIntConsumer` 等），且调用时必须调用不同的方法名（`apply`、`test`、`accept`、`get`）。
// - Dart 中所有函数都统一通过 `fn(args)`（或 `fn.call(args)`）直接调用，无需记忆任何
//   函数式接口名和方法名，而且天然支持可选参数、命名参数和任意数量的参数！
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 使用 `typedef` 提升高阶函数可读性：
//   当函数签名较长或在多处复用时，推荐定义语义化别名，如：
//   `typedef RetryPolicy = bool Function(int attempt, Object error);`
//   `typedef OnProgress = void Function(int current, int total);`
// - 空安全回调调用：`onComplete?.call();`
//   当回调参数是可空类型 `void Function()? onComplete` 时，**不能**写 `onComplete?()`，
//   必须使用 `.call()`：`onComplete?.call()`！这是 Dart 非常经典且高频的语法。
// - 函数组合（Function Composition）与中间件模式：将多个处理步骤串联起来。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

typedef Predicate<T> = bool Function(T item);
typedef OnStepCallback = void Function(int step, String message);
typedef StringMiddleware = String Function(String input);

/// 高阶函数 1：接收函数参数实现通用过滤（展示泛型 + typedef）。
List<T> _customFilter<T>(List<T> items, Predicate<T> test) {
  final List<T> matched = <T>[];
  for (final T item in items) {
    if (test(item)) {
      matched.add(item);
    }
  }
  return matched;
}

/// 高阶函数 2：带可空回调参数的任务执行器（演示 `?.call()`）。
void _runTaskPipeline({
  required List<String> steps,
  OnStepCallback? onStep,
  void Function()? onDone,
}) {
  for (int i = 0; i < steps.length; i++) {
    onStep?.call(i + 1, steps[i]);
  }
  onDone?.call();
}

/// 高阶函数 3：接收函数列表并返回一个组合后的新函数（中间件管道）。
StringMiddleware _compose(List<StringMiddleware> middlewares) {
  return (String input) {
    String current = input;
    for (final StringMiddleware mw in middlewares) {
      current = mw(current);
    }
    return current;
  };
}

/// 演示高阶函数：函数作为参数、可空回调 `?.call()` 与函数组合返回值。
void runHigherOrderFunctionsDemo() {
  print('=== 02_functions / higher_order_functions.dart ===');

  // 1) 函数作为参数（过滤谓词）
  const List<int> scores = [55, 72, 88, 95, 61, 40];
  final List<int> passed = _customFilter<int>(scores, (int s) => s >= 60);
  print('及格分数: $passed');

  // 2) 可空回调模式（带进度回调与完成回调）
  _runTaskPipeline(
    steps: const ['校验参数', '写入缓存', '发送通知'],
    onStep: (int step, String msg) => print('  [Step $step] $msg'),
    onDone: () => print('  [Done] 所有步骤执行完毕'),
  );

  // 3) 函数作为返回值：文本清洗管道组合
  final StringMiddleware sanitizeUsername = _compose(<StringMiddleware>[
    (String s) => s.trim(),
    (String s) => s.toLowerCase(),
    (String s) => s.replaceAll(' ', '_'),
  ]);
  print('管道清洗结果: "${sanitizeUsername('  Alice Wang  ')}"');
}

void main() => runHigherOrderFunctionsDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：尝试直接调用可空函数 `onTap?()`。
//   真相：语法报错！Dart 中调用可空函数必须通过 `.call` 方法：`onTap?.call()` 或
//   `onChanged?.call(newValue)`。
//
// 误区 2：高阶函数参数写裸 `Function` 导致丧失类型安全。
//   真相：写成 `void run(Function cb)` 时，传错参数数量或类型只能在运行期崩溃；
//   务必写全签名 `void run(void Function(String) cb)`。
//
// 误区 3：回调嵌套过深形成“回调地狱（Callback Hell）”。
//   真相：异步连续流程不要层层嵌套回调，在 Dart 中请使用 `Future` + `async`/`await`
//   （后续异步模块会专门展开）。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写高阶函数 `void measureTime(String label, void Function() action)`，
//   使用 `Stopwatch` 记录并打印 `action` 的执行耗时（毫秒/微秒）。
//
// 练习 2（理解题）：
//   编写高阶函数 `T retry<T>(T Function() task, {int maxAttempts = 3, void Function(int attempt, Object error)? onError})`，
//   当 `task()` 抛出异常时自动重试，最多重试 `maxAttempts` 次，每次失败通过 `onError?.call(...)` 通知调用方。
//
// 练习 3（实战题）：
//   编写一个通用排序比较器构造器 `int Function(T, T) compareBy<T, K extends Comparable<K>>(K Function(T) keySelector, {bool descending = false})`，
//   用它对一组用户对象分别按年龄升序、按姓名字母降序排序（对比 Java 的 `Comparator.comparing`）。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - **无处不在的 Builder 模式**：Flutter 中大量组件接收高阶函数作为子组件构造器：
//   * `ListView.builder(itemBuilder: (BuildContext context, int index) => ...)`
//   * `FutureBuilder(builder: (context, snapshot) => ...)`
//   * `LayoutBuilder(builder: (context, constraints) => ...)`
// - **父子组件通信回调**：子组件暴露 `final ValueChanged<String>? onSubmitted;`，
//   内部触发时写 `widget.onSubmitted?.call(text);`，实现单向数据流（数据向下、事件向上）。
