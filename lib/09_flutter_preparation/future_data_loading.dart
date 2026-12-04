/// Flutter 迁移准备：Future 异步加载、sealed 三态、泛型 Repository 与 Future.wait 并发聚合
/// （覆盖 Flutter 迁移场景 5、10、11、12）
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 本文件串联 Flutter 页面异步数据加载的 4 大核心支柱：
// - 【场景 5】`Future` 模拟网络请求与异常处理（`async` / `await` / `try-catch`）。
// - 【场景 10】Dart 3 `sealed class AsyncUiState<T>` 精确表达「加载中 / 成功 / 失败」三态，
//   配合 `switch` 表达式由编译器保证穷尽性（Exhaustiveness），绝不会漏掉错误态或加载态 UI！
// - 【场景 11】泛型 Repository 数据访问层，把网络请求封装在 UI 之外。
// - 【场景 12】`Future.wait`（或 Dart 3 Record 并发 `.wait`）并行拉取首屏多接口数据，
//   将串行耗时 `T1 + T2` 优化为并发耗时 `max(T1, T2)`，并模拟 `FutureBuilder` 渲染逻辑。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 场景           | Java                                           | Dart / Flutter                                 |
// |----------------|------------------------------------------------|------------------------------------------------|
// | 异步任务       | `CompletableFuture<T>`                         | `Future<T>` + `async`/`await`                  |
// | 并发聚合       | `CompletableFuture.allOf(f1, f2).join()`       | `Future.wait([...])` 或 `(f1, f2).wait`（强类型）|
// | 三态建模       | Java 17+ `sealed interface UiState<T> permits` | `sealed class AsyncUiState<T>` + `switch` 表达式|
// | UI 异步渲染    | 回调更新 View / 响应式框架                     | `FutureBuilder<T>` 或 Riverpod `AsyncValue<T>` |

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) `sealed class AsyncUiState<T>`：只能在当前库内被继承/实现，编译器完全掌握所有子类型，
//    因此在 `switch (state)` 中无需写 `default:`，新增子状态时编译器会自动标红所有未处理的 UI。
// 2) `Future.wait<T>(Iterable<Future<T>>)` 适合同类型并发请求；
//    当多个并发接口返回**不同类型**数据时（如用户资料 + 推荐列表），Dart 3.0+ 的 Record 扩展
//    `final (profile, banners) = await (fetchProfile(), fetchBanners()).wait;` 类型安全且无需强转！
//    下面示例中我们同时展示经典的 `Future.wait` 列表聚合与强类型组合。

/// 【场景 10】使用 `sealed class` 表达 Flutter 异步 UI 三态（加载中 / 成功 / 失败）。
sealed class AsyncUiState<T> {
  const AsyncUiState();
}

final class AsyncLoading<T> extends AsyncUiState<T> {
  const AsyncLoading();
}

final class AsyncSuccess<T> extends AsyncUiState<T> {
  const AsyncSuccess(this.data);
  final T data;
}

final class AsyncFailure<T> extends AsyncUiState<T> {
  const AsyncFailure(this.message);
  final String message;
}

/// 【场景 11】泛型数据访问层接口。
abstract interface class ReadOnlyRepository<T, ID> {
  Future<T> fetchById(ID id);
}

class DashboardBanner {
  const DashboardBanner(this.title);
  final String title;

  @override
  String toString() => title;
}

class DashboardSummary {
  const DashboardSummary({required this.greeting, required this.banners});

  final String greeting;
  final List<DashboardBanner> banners;
}

/// 【场景 5 & 11】模拟网络请求的泛型 Repository 实现。
class MockBannerRepository
    implements ReadOnlyRepository<DashboardBanner, String> {
  const MockBannerRepository({this.shouldFail = false});

  final bool shouldFail;

  @override
  Future<DashboardBanner> fetchById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (shouldFail) {
      throw Exception('网关超时：无法加载活动横幅 ($id)');
    }
    return DashboardBanner('精选活动 #$id');
  }
}

/// 模拟 Flutter 的 `FutureBuilder` / `AsyncValue.when` 渲染函数。
String renderAsyncScreen(AsyncUiState<DashboardSummary> state) {
  return switch (state) {
    AsyncLoading<DashboardSummary>() =>
      '[UI] 正在加载首屏数据... (CircularProgressIndicator)',
    AsyncSuccess<DashboardSummary>(:final data) =>
      '[UI] 渲染成功 -> ${data.greeting} | 横幅列表: ${data.banners}',
    AsyncFailure<DashboardSummary>(:final message) =>
      '[UI] 加载失败: $message (显示「点击重试」按钮)',
  };
}

/// 【场景 12】使用 `Future.wait` 并发聚合多个异步请求，驱动三态流转。
Future<void> loadDashboardPage({
  required ReadOnlyRepository<DashboardBanner, String> bannerRepo,
  required List<String> bannerIds,
}) async {
  // 1. 初始状态：Loading
  AsyncUiState<DashboardSummary> uiState =
      const AsyncLoading<DashboardSummary>();
  print(renderAsyncScreen(uiState));

  final stopwatch = Stopwatch()..start();
  try {
    // 2. 并发发起 3 个独立请求（总耗时约 80ms，而非串行的 240ms）
    final banners = await Future.wait<DashboardBanner>(
      bannerIds.map(bannerRepo.fetchById),
    );
    stopwatch.stop();

    uiState = AsyncSuccess<DashboardSummary>(
      DashboardSummary(
        greeting: '欢迎回来（并发耗时 ${stopwatch.elapsedMilliseconds}ms）',
        banners: banners,
      ),
    );
  } on Exception catch (e) {
    stopwatch.stop();
    uiState = AsyncFailure<DashboardSummary>(e.toString());
  }

  // 3. 终态渲染：Success 或 Failure
  print(renderAsyncScreen(uiState));
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

Future<void> runFutureDataLoadingDemo() async {
  print('=== 09_flutter_preparation / future_data_loading.dart ===');

  print('-- 场景 A：并发加载成功 --');
  await loadDashboardPage(
    bannerRepo: const MockBannerRepository(),
    bannerIds: const <String>['SPRING', 'DART3', 'FLUTTER'],
  );

  print('-- 场景 B：网络异常触发失败态 --');
  await loadDashboardPage(
    bannerRepo: const MockBannerRepository(shouldFail: true),
    bannerIds: const <String>['SPRING'],
  );
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 在 Flutter `build()` 方法里直接写 `FutureBuilder(future: api.fetchData(), ...)`：
//    每次父组件 rebuild 都会重新发起网络请求！必须把 `Future` 缓存在 `State.initState()`
//    或状态管理层的 Notifier / Provider 中。
// 2) `Future.wait` 默认在任一子 Future 失败时立即抛出异常：
//    若希望「部分接口失败不影响其他模块渲染」，需要在单个子 Future 内部 `.catchError(...)` 兜底降级。
// 3) 忘了在 `async` 回调结束后检查页面是否仍挂载（Flutter 中 `if (!mounted) return;`）。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：为 `AsyncUiState<T>` 新增第 4 个子状态 `AsyncEmpty<T>`（空列表态），观察 `switch`
//         表达式的编译器报错并补全对应的 UI 渲染分支。
// 练习 2：使用 Dart 3 Record 并发语法 `final (user, banners) = await (fetchUser(), fetchBanners()).wait;`
//         合并两个不同返回类型的异步请求。
// 练习 3：给 `loadDashboardPage` 增加单个请求容错策略：当 3 个横幅中有 1 个失败时，
//         仍展示成功拉取的另外 2 个横幅。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `FutureBuilder<T>` 用于轻量级单次异步渲染；中大型项目则广泛使用 Riverpod 的 `AsyncValue<T>`
//   （其本质正是本例中的 `AsyncLoading` / `AsyncData` / `AsyncError` 密封三态）。
// - App 首页/详情页首屏经常同时拉取「用户信息 + 广告位 + 推荐流」，利用 `Future.wait`
//   或 Record `.wait` 并发执行，能显著缩短首屏白屏时间。

Future<void> main() async {
  await runFutureDataLoadingDemo();
}
