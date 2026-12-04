// ============================================================================
// 06_async / future_chaining.dart
// 主题：Future 链式编排：`then`、`catchError`、`whenComplete` 与 `async/await` 对比
// ============================================================================
//
// 【1. 知识点说明】
// 在 `async/await` 出现之前（以及在部分需要函数式组合的场景中），Dart 通过 `Future` 的实例方法进行异步链式编排：
//   - `then<R>(FutureOr<R> Function(T value))`：成功时转换结果或串联下一个 `Future<R>`（自动扁平化，类似 `thenApply` + `thenCompose` 合体）；
//   - `catchError(Function onError, {bool Function(Object error)? test})`：捕获上游链中抛出的异步异常并可返回降级值；
//   - `whenComplete(FutureOr<void> Function() action)`：无论成功或失败都会执行（等价于 `finally`）。
//
// 【2. Java 对照】
// ┌────────────────────────────────────────┬──────────────────────────────────────┐
// │ Java `CompletableFuture`               │ Dart `Future`                        │
// ├────────────────────────────────────────┼──────────────────────────────────────┤
// │ `thenApply(v -> ...)` + `thenCompose`  │ 统一为 `.then((v) => ...)`（自动展平）│
// │ `exceptionally(e -> fallback)`         │ `.catchError((Object e) => fallback)`│
// │ `whenComplete((v, e) -> ...)`          │ `.whenComplete(() => ...)`           │
// └────────────────────────────────────────┴──────────────────────────────────────┘
// 实战建议：90% 业务代码优先使用可读性更高的 `async / await + try / catch / finally`；
// 在构建单行回调、轻量转换或需要给已有 `Future` 附加清理动作时，`.then / .whenComplete` 非常精炼。
//
// 【3. 重点语法讲解】
// 1) `.then()` 自动展平（Flattening）：
//    如果 `.then()` 回调返回普通值 `R`，链的下一步拿到 `R`；
//    如果回调返回一个 `Future<R>`，Dart 会自动等待它完成，下一步拿到的依然是 `R`（不会变成 `Future<Future<R>>`）。
// 2) `.catchError(..., test: (Object e) => e is MyException)`：
//    类似 `on MyException catch (e)`，只拦截满足 `test` 条件的异常，其余异常继续向下游传递。
// 3) `.whenComplete()` 不会吞掉异常：
//    如果上游抛出未处理异常，`whenComplete` 执行完清理逻辑后，原异常仍会继续向外传播。

class _RemoteApiException implements Exception {
  const _RemoteApiException(this.message);
  final String message;

  @override
  String toString() => '_RemoteApiException($message)';
}

Future<int> _queryRawPrice(String sku, {bool fail = false}) async {
  await Future<void>.delayed(const Duration(milliseconds: 20));
  if (fail) {
    throw const _RemoteApiException('库存服务繁忙');
  }
  return sku == 'PRO' ? 199 : 99;
}

Future<String> _formatReceipt(int discountedPrice) async {
  await Future<void>.delayed(const Duration(milliseconds: 15));
  return '实付金额：¥$discountedPrice';
}

/// 方式 A：使用 then / catchError / whenComplete 链式编排
Future<String> _checkoutByChaining(String sku, {bool fail = false}) {
  return _queryRawPrice(sku, fail: fail)
      .then<int>(
        (int rawPrice) => (rawPrice * 0.8).round(),
      ) // 同步转换（类似 thenApply）
      .then<String>(_formatReceipt) // 异步串联（类似 thenCompose，自动展平）
      .catchError(
        (Object error) => '降级文案：暂时无法获取价格（原因：$error）',
        test: (Object error) => error is _RemoteApiException,
      )
      .whenComplete(() {
        print('   [Chaining whenComplete] 结束一次询价链路（sku=$sku）');
      });
}

/// 方式 B：等价的 async / await + try / on / finally 写法（推荐用于复杂流程）
Future<String> _checkoutByAsyncAwait(String sku, {bool fail = false}) async {
  try {
    final int rawPrice = await _queryRawPrice(sku, fail: fail);
    final int discounted = (rawPrice * 0.8).round();
    return await _formatReceipt(discounted);
  } on _RemoteApiException catch (error) {
    return '降级文案：暂时无法获取价格（原因：$error）';
  } finally {
    print('   [AsyncAwait finally] 结束一次询价链路（sku=$sku）');
  }
}

/// 【4. 完整运行示例】
Future<void> runFutureChainingDemo() async {
  print('=== 06_async / future_chaining.dart ===\n');

  print('1. 链式编排（成功路径）：');
  final String chainOk = await _checkoutByChaining('PRO');
  print('   结果：$chainOk\n');

  print('2. 链式编排（异常降级路径）：');
  final String chainFallback = await _checkoutByChaining('PRO', fail: true);
  print('   结果：$chainFallback\n');

  print('3. 等价 async/await 写法对比：');
  final String awaitOk = await _checkoutByAsyncAwait('BASIC');
  print('   结果：$awaitOk');
}

Future<void> main() async => await runFutureChainingDemo();

// 【5. 容易犯错的地方】
// 1) 在 `.then()` 链中漏掉 `return`：
//    如果在 `Future<String> f() { _doA().then(...); }` 中忘记 `return` 这条链，
//    调用方将无法等待它完成，异常也会逃逸。
// 2) 混淆 `.then(onValue, onError: ...)` 与 `.then(onValue).catchError(...)`：
//    `then` 的 `onError` 参数**捕获不到 `onValue` 回调内部自身抛出的异常**！
//    而链式 `.then(onValue).catchError(...)` 可以同时捕获上游和 `onValue` 内部的异常，因此始终优先用 `.catchError()`。
// 3) `catchError` 返回值类型与 `Future<T>` 不匹配：
//    `catchError` 返回的降级值必须是 `T`（或 `Future<T>`），否则运行时会抛 `TypeError`。
//
// 【6. 动手练习（不含答案）】
// 1) 编写一条 3 步 `Future` 链：异步读取字符串 `' 42 '`（15ms）-> `trim()` 并 `int.parse` ->
//    异步乘以 2（15ms）-> 使用 `catchError` 在解析失败时降级返回 `0` -> 使用 `whenComplete` 打印耗时。
// 2) 将练习 1 的代码完整改写为 `async/await` 版本，对比两者在多分支条件下的可读性差异。
// 3) 构造一个测试验证：在 `.then((v) => throw FormatException('boom'), onError: ...)` 中，
//    `onError` 确实抓不到 `boom`，而紧跟的 `.catchError` 可以抓到。
//
// 【7. Flutter 应用场景】
// - `Navigator.push<bool>(context, route).then((confirmed) { ... })`：在非 `async` 回调中轻量处理页面返回值。
// - 缓存清理 / 埋点上报等收尾动作：`saveDraft().whenComplete(() => setState(() => _saving = false))`。
