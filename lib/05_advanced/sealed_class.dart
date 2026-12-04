// ============================================================================
// 05_advanced / sealed_class.dart
// 主题：密封类（sealed class，Dart 3.0+）与穷尽式 switch 状态建模
// ============================================================================
//
// 【1. 知识点说明】
// `sealed class` 是 **Dart 3.0** 引入的代数数据类型（ADT / Sum Type）核心机制：
//   - `sealed` 类隐式为 `abstract`，不能被直接实例化；
//   - 它的直接子类型只能定义在**同一个库（同一个文件 / library）**中，外部无法随意继承或实现；
//   - 因为编译器在编译期就能知道它的**全部有限子类型集合**，所以在 `switch` 语句或表达式中，
//     编译器会自动执行**穷尽性检查（Exhaustiveness Checking）**——一旦漏掉某个子类，编译直接报错！
//
// 【2. Java 对照】
// ┌──────────────────────────────────────────┬────────────────────────────────────────┐
// │ Java (17 / 21)                           │ Dart (3.0+)                            │
// ├──────────────────────────────────────────┼────────────────────────────────────────┤
// │ `sealed interface UiState permits A, B`  │ `sealed class UiState<T>`（同库即封闭） │
// │ 子类需显式写 `final`/`non-sealed`/`sealed`│ 同库内直接 `final class A extends ...` │
// │ Java 21 `switch` 模式匹配穷尽检查         │ Dart 3.0 `switch` 表达式原生穷尽检查    │
// │ 常与 `record` 组合表达状态                │ 常与 `final class` + 对象模式组合       │
// └──────────────────────────────────────────┴────────────────────────────────────────┘
//
// 【3. 重点语法讲解】
// 1) 声明密封族：
//    `sealed class AsyncState<T> { const AsyncState(); }`
//    同文件内声明 `final class Loading<T> extends AsyncState<T>`、
//    `final class Success<T> extends AsyncState<T>`、`final class Failure<T> extends AsyncState<T>`。
// 2) 穷尽式 `switch` 表达式：
//    不需要写 `default:` 或 `_ =>`，未来如果新增一个 `Empty<T>` 子类，
//    项目里所有 `switch (state)` 都会立刻报编译错误，强迫你把每个 UI 页面都补全，杜绝遗漏！
// 3) 与 `enum` 的区别：
//    `enum` 适合有限的固定常量；`sealed class` 的每个子类型可以携带**完全不同结构的独立数据字段**
//    （如 `Success` 携带 `T data`，`Failure` 携带 `Object error` 与 `bool retryable`）。

/// Flutter 中最经典的异步页面状态建模：Loading / Success / Empty / Failure
sealed class _UiState<T> {
  const _UiState();
}

final class _Loading<T> extends _UiState<T> {
  const _Loading({this.progress});
  final double? progress;
}

final class _Success<T> extends _UiState<T> {
  const _Success(this.data, {required this.fromCache});
  final T data;
  final bool fromCache;
}

final class _Empty<T> extends _UiState<T> {
  const _Empty(this.hint);
  final String hint;
}

final class _Failure<T> extends _UiState<T> {
  const _Failure(this.message, {required this.retryable});
  final String message;
  final bool retryable;
}

/// 模拟 Flutter Widget 的 build 渲染逻辑：穷尽式 switch（无需 default 分支）
String _renderUserPage(_UiState<List<String>> state) => switch (state) {
  _Loading<List<String>>(progress: final double p) =>
    '[UI] 加载中... ${(p * 100).toStringAsFixed(0)}%',
  _Loading<List<String>>() => '[UI] 加载中（转圈动画）...',
  _Success<List<String>>(:final List<String> data, :final bool fromCache) =>
    '[UI] 渲染列表(${data.length} 条${fromCache ? '，缓存命中' : ''})：${data.join(', ')}',
  _Empty<List<String>>(:final String hint) => '[UI] 空状态占位图：$hint',
  _Failure<List<String>>(:final String message, retryable: true) =>
    '[UI] 错误提示：$message [显示“重试”按钮]',
  _Failure<List<String>>(:final String message, retryable: false) =>
    '[UI] 致命错误：$message [仅显示“返回”按钮]',
};

/// 【4. 完整运行示例】
void runSealedClassDemo() {
  print('=== 05_advanced / sealed_class.dart ===\n');

  final List<_UiState<List<String>>> timeline = <_UiState<List<String>>>[
    const _Loading<List<String>>(),
    const _Loading<List<String>>(progress: 0.65),
    const _Success<List<String>>(<String>[
      '订单 #101',
      '订单 #102',
    ], fromCache: true),
    const _Empty<List<String>>('当前筛选条件下暂无订单'),
    const _Failure<List<String>>('网络连接超时', retryable: true),
    const _Failure<List<String>>('账号权限不足', retryable: false),
  ];

  for (int i = 0; i < timeline.length; i++) {
    print('状态 ${i + 1}: ${_renderUserPage(timeline[i])}');
  }
}

void main() => runSealedClassDemo();

// 【5. 容易犯错的地方】
// 1) 在穷尽式 `switch` 里顺手加上 `_ => ...` 兜底分支：
//    千万别加！一旦写了 `_ =>`，你就主动放弃了编译器的穷尽性检查——以后新增子类时编译器不会提醒你！
// 2) 试图把 `sealed class` 的子类拆到另一个独立 `.dart` 文件中：
//    `sealed` 的封闭边界是“库（library）”。如果必须拆文件，只能用 `part` / `part of` 归属同一库。
// 3) 忘记给子类型加上 `final` 或 `base` 修饰符：
//    虽然 `sealed` 限制了直接子类的库边界，但如果直接子类本身没加 `final`，外部库仍可继承该子类。
//    实战中通常给叶子状态类加上 `final class` 以彻底封口。
//
// 【6. 动手练习（不含答案）】
// 1) 定义一个支付结果的密封类 `PaymentResult`，包含 `PaymentSuccess(String txId, double amount)`、
//    `PaymentCancelled()` 和 `PaymentDeclined(String reason, int code)`，编写穷尽式 `switch` 返回提示文案。
// 2) 使用 `sealed class AuthEvent` 建模登录模块事件：`LoginSubmitted`、`LogoutRequested`、`TokenExpired`，
//    并编写事件处理函数输出对应的状态转移日志。
// 3) 在练习 1 的 `PaymentResult` 中新增一个子类 `PaymentPending(DateTime estimatedTime)`，
//    运行 `dart analyze` 亲自体验编译器立刻精准定位所有未处理分支的威力。
//
// 【7. Flutter 应用场景】
// - **BLoC / Cubit / Riverpod 状态管理**：将页面状态建模为 `sealed class HomeState`（Loading / Loaded / Error），
//   在 `BlocBuilder` 中直接 `return switch (state) { ... };`，彻底杜绝 `isLoading == true && error != null` 这类非法状态组合。
// - **事件驱动架构**：建模 `BlocEvent`、导航 `AppRoute`、WebSocket 推送消息协议 `WsMessage`。
