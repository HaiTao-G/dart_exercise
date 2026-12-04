// ============================================================================
// 06_async / stream_transform.dart
// 主题：Stream 转换管道：`where`/`map`/`asyncMap`/`distinct`/`take` 与 `StreamTransformer`
// ============================================================================
//
// 【1. 知识点说明】
// `Stream<T>` 的真正威力在于**声明式响应式管道（Reactive Pipeline）**：
// 你可以像搭乐高一样，把原始事件流依次经过过滤（`where`）、去重（`distinct`）、
// 同步映射（`map`）、异步映射（`asyncMap`）、限流截断（`take`）以及可复用的
// 自定义转换器（`StreamTransformer`），组合成清晰且高度解耦的数据处理链。
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java Reactor `Flux` / RxJava           │ Dart `Stream<T>`                     │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ `filter(predicate)`                    │ `where(test)`                        │
// │ `map(fn)`                              │ `map(convert)`                       │
// │ `concatMap(fn)`（保序异步映射）         │ `asyncMap(convert)`（严格保序等待）   │
// │ `distinctUntilChanged()`               │ `distinct([equals])`（相邻去重！）    │
// │ `take(n)`                              │ `take(count)`（取前 n 个后自动关闭）  │
// │ `transform(Function<Flux, Flux>)`      │ `transform(StreamTransformer<S, T>)` │
// └────────────────────────────────────────┴──────────────────────────────────────┘
// 特别注意：Dart `Stream.distinct()` 等价于 RxJava 的 `distinctUntilChanged()`——
// 它只过滤**连续相邻重复**的元素，而不是全局去重！
//
// 【3. 重点语法讲解】
// 1) `where` / `map` / `distinct` / `take`：
//    全部是惰性管道操作符，返回新的 `Stream`，只有在最终被监听时才驱动数据流动。
// 2) `asyncMap<E>(FutureOr<E> Function(T event) convert)`：
//    对每个事件执行一个异步 `Future`（如按关键词发搜索请求），并**严格按照上游事件顺序**输出结果。
// 3) 自定义 `StreamTransformer<S, T>.fromHandlers(...)`：
//    将一组复杂的清洗、解析、错误转换或状态累加逻辑封装成独立可复用的转换器对象，
//    通过 `sourceStream.transform(myTransformer)` 一键复用。

import 'dart:async';

/// 模拟异步搜索接口（15ms）
Future<String> _searchRemote(String keyword) async {
  await Future<void>.delayed(const Duration(milliseconds: 15));
  return '搜索结果[$keyword]（命中 ${keyword.length * 10} 条）';
}

/// 自定义可复用 StreamTransformer：
/// 清洗输入（去首尾空白 + 转小写），忽略空字符串，并在检测到敏感词时抛出流内异常
StreamTransformer<String, String> _createSanitizeTransformer() {
  return StreamTransformer<String, String>.fromHandlers(
    handleData: (String raw, EventSink<String> sink) {
      final String cleaned = raw.trim().toLowerCase();
      if (cleaned.isEmpty) {
        return; // 丢弃空白输入
      }
      if (cleaned == 'forbidden') {
        sink.addError(ArgumentError('包含禁止词：$cleaned'));
        return;
      }
      sink.add(cleaned);
    },
    handleError: (Object error, StackTrace stackTrace, EventSink<String> sink) {
      sink.addError(error, stackTrace);
    },
    handleDone: (EventSink<String> sink) {
      sink.close();
    },
  );
}

/// 模拟用户搜索框实时输入事件流
Stream<String> _mockSearchInputStream() async* {
  final List<String> rawInputs = <String>[
    '   ', // 空白 -> 被 Transformer 丢弃
    'Dart',
    '  dart  ', // 清洗后与上一条连续重复 -> 被 distinct() 去重
    'a', // 长度不足 2 -> 被 where() 过滤
    'Flutter',
    'Isolate',
    'Stream', // 超过 take(2) 限额 -> 自动截断不再消费
  ];
  for (final String text in rawInputs) {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    yield text;
  }
}

/// 【4. 完整运行示例】
Future<void> runStreamTransformDemo() async {
  print('=== 06_async / stream_transform.dart ===\n');

  // 1. 组合完整响应式管道：transform -> distinct -> where -> take -> asyncMap
  print('1. 响应式搜索框处理管道：');
  final Stream<String> searchPipeline = _mockSearchInputStream()
      .transform<String>(_createSanitizeTransformer()) // 清洗空白并统一小写
      .distinct() // 相邻去重（过滤重复的 'dart'）
      .where((String q) => q.length >= 2) // 过滤过短关键词（过滤 'a'）
      .take(2) // 只取前 2 个有效搜索词（'dart', 'flutter'）
      .asyncMap<String>(_searchRemote); // 保序异步调用搜索接口

  await for (final String result in searchPipeline) {
    print('   -> $result');
  }

  // 2. 演示自定义 StreamTransformer 的错误传播与 handleError 恢复
  print('\n2. StreamTransformer 错误处理与 handleError 降级：');
  final Stream<String> errorStream =
      Stream<String>.fromIterable(<String>[
            'ok_item',
            'forbidden',
            'after_error',
          ])
          .transform<String>(_createSanitizeTransformer())
          .handleError((Object error) {
            print('   [handleError 拦截] $error');
          });

  final List<String> survived = await errorStream.toList();
  print('   最终幸存事件：$survived');
}

Future<void> main() async => await runStreamTransformDemo();

// 【5. 容易犯错的地方】
// 1) 误把 `Stream.distinct()` 当作全局去重（类似 `Set`）：
//    对 `[1, 2, 1]` 调用 `.distinct()` 输出依然是 `[1, 2, 1]`！它只比较“当前元素与上一个元素”。
// 2) `asyncMap` 在高频流下的积压风险：
//    `asyncMap` 会严格等待前一个 Future 完成再处理下一个事件。对于搜索框联想等场景，
//    若希望“新输入到来时丢弃旧请求”，标准库本身不含 `switchMap`，通常引入 `rxdart` 或 `stream_transform` 包。
// 3) 编写 `StreamTransformer.fromHandlers` 时在 `handleDone` 中漏掉 `sink.close()`：
//    会导致下游的 `await for` 或 `.toList()` 永远等不到流结束而死等！
//
// 【6. 动手练习（不含答案）】
// 1) 编写一个 `StreamTransformer<int, int>` 实现“滑动累加和（runningSum）”：
//    输入 `[1, 2, 3, 4]`，依次输出 `[1, 3, 6, 10]`。
// 2) 使用 `Stream.fromIterable` 构造一组订单金额流，串联 `where`（过滤 `<= 0`）、
//    `map`（打 9 折）、`take(3)`，并用 `fold<double>(0.0, (sum, v) => sum + v)` 求出总价。
// 3) 使用 `asyncExpand`（类似 RxJava `flatMap`/`concatMap` 返回子流）实现：
//    每收到一个分类名，就异步展开输出该分类下的 2 个商品名称。
//
// 【7. Flutter 应用场景】
// - **搜索框防抖与联想**：输入流 -> `debounce`（`stream_transform` / `rxdart`）-> `distinct()` -> `where(len >= 2)` -> 异步查询。
// - **网络字节流解码**：`httpResponse.transform(utf8.decoder).transform(const LineSplitter())`
//   是 Dart/Flutter 解析 SSE（Server-Sent Events，如 AI 流式打字机回复）的标准官方写法！
