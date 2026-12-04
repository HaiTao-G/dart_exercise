// ============================================================================
// 模块 02 - 函数：命名参数（Named Parameters `{required ..., default}` 与 Flutter 构造）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// 命名参数（Named Parameters）是 Dart 最具代表性、也是 Flutter 声明式 UI 的基石特性！
// 用花括号 `{...}` 包裹参数后，调用方必须显式写出参数名 `paramName: value`，并且：
// - 参数传递顺序完全自由（不受声明顺序限制）。
// - 可选参数可以任意跳过，只传你关心的那几个。
// - 配合 `required` 关键字可以声明“必填的命名参数”。
// - 自带极佳的自文档化效果，彻底消灭 Java 中“Builder 模式样板代码”和“布尔参数猜谜”。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 为了避免 10 个参数的构造器地狱，不得不手写（或 Lombok 生成）Builder 模式：
// HttpClientConfig config = HttpClientConfig.builder()
//     .baseUrl("https://api.example.com")
//     .connectTimeoutMs(5000)
//     .enableLogging(true)
//     .maxRetries(3)
//     .build();
// // 缺点：代码量大、必填字段容易漏设（直到 build() 才在运行期抛异常）
// ```
//
// 【Dart 写法】
// ```dart
// // 无需 Builder 类！命名参数 + required 在编译期就强制检查必填项
// const HttpClientConfig config = HttpClientConfig(
//   baseUrl: 'https://api.example.com',
//   connectTimeoutMs: 5000,
//   enableLogging: true,
//   maxRetries: 3,
// );
// ```
//
// 【底层差异分析】
// - Java 的 Builder 模式本质上是对“语言不支持命名参数和默认参数”的架构级补丁，并且
//   无法在编译期轻松保证所有必填字段都已设置（除非写极其复杂的 Step Builder）。
// - Dart 原生命名参数 + `required` + `const` 构造函数：
//   1) 编译期强制校验所有 `required` 参数，漏传直接报错；
//   2) 未传的可选参数自动取默认值或 `null`；
//   3) 甚至支持 `const` 编译期常量构造（Builder 模式永远做不到）。
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// 命名参数在空安全下的三种合法写法：
// 1) **必填非空**：`required String title`（调用方必须传，且不能传 `null`）。
// 2) **必填但允许传 null**：`required String? subtitle`（调用方必须显式写 `subtitle: null` 或具体值）。
// 3) **可选带默认值**：`int maxRetries = 3`（不传时使用默认值，默认值须为编译期常量）。
// 4) **可选可空**：`String? proxyUrl`（不传时默认为 `null`）。
//
// 位置参数与命名参数可以组合使用：位置参数在前，命名参数在后，例如：
// `void showToast(String message, {int durationMs = 2000, bool isError = false})`
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

/// 模仿 Flutter 风格的配置/组件类：命名参数 + `required` + `const` 构造。
class _HttpClientConfig {
  final String baseUrl;
  final int connectTimeoutMs;
  final int maxRetries;
  final bool enableLogging;
  final String? proxyUrl;

  const _HttpClientConfig({
    required this.baseUrl,
    this.connectTimeoutMs = 3000,
    this.maxRetries = 2,
    this.enableLogging = false,
    this.proxyUrl,
  });

  @override
  String toString() =>
      '_HttpClientConfig(baseUrl: $baseUrl, timeout: ${connectTimeoutMs}ms, '
      'retries: $maxRetries, log: $enableLogging, proxy: ${proxyUrl ?? 'none'})';
}

/// 混合使用必填位置参数 + 命名参数（非常类似 Flutter 的 `Text(data, {style, maxLines})`）。
String _buildButtonDesc(
  String label, {
  required void Function() onTap,
  bool enabled = true,
  String? tooltip,
}) {
  final String status = enabled ? '可点击' : '已禁用';
  final String tipText = tooltip != null ? ' | 提示: $tooltip' : '';
  // 这里仅演示回调类型，不实际触发
  final String callbackType = onTap.runtimeType.toString();
  return 'Button("$label", 状态: $status$tipText, callback: $callbackType)';
}

/// 演示 Dart 命名参数、`required`、默认值及其替代 Java Builder 的威力。
void runNamedParametersDemo() {
  print('=== 02_functions / named_parameters.dart ===');

  // 1) 只传必填参数，其余自动使用默认值
  const _HttpClientConfig minimalConfig = _HttpClientConfig(
    baseUrl: 'https://api.example.com',
  );
  print('最小配置: $minimalConfig');

  // 2) 任意顺序传入关心的可选命名参数
  const _HttpClientConfig fullConfig = _HttpClientConfig(
    enableLogging: true,
    proxyUrl: 'http://127.0.0.1:7890',
    baseUrl: 'https://staging.example.com',
    connectTimeoutMs: 5000,
    maxRetries: 5,
  );
  print('完整配置: $fullConfig');

  // 3) 位置参数 + 命名参数组合（贴近 Flutter Widget 风格）
  final String desc1 = _buildButtonDesc(
    '提交订单',
    onTap: () => print('提交中...'),
    tooltip: '点击后进入支付页',
  );
  final String desc2 = _buildButtonDesc('删除账号', enabled: false, onTap: () {});
  print(desc1);
  print(desc2);
}

void main() => runNamedParametersDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：写 `{String title}` 既不加 `?`，也不加 `required`，也不给默认值。
//   真相：空安全编译报错！因为不传参时它没有合法的非空值。
//   必须三选一：`required String title` / `String? title` / `String title = ''`。
//
// 误区 2：给私有字段直接写 `this._name` 作为命名参数（旧版 Dart 禁止，Dart 3.x 也极少用）。
//   真相：命名参数是对外 API，通常写成公开参数名 `required String name`，再在初始化列表中
//   赋值给私有字段 `: _name = name;`。
//
// 误区 3：忘记写尾逗号（Trailing Comma）。
//   真相：在 Dart / Flutter 中，多行命名参数列表末尾加上逗号 `,` 后，运行 `dart format`
//   会自动按 Flutter 标准的竖排缩进格式化；漏掉尾逗号会让代码挤成一团难以阅读。
//
// 误区 4：在 Dart 里继续照搬 Java 的 `Builder` 类。
//   真相：95% 的 Java Builder 场景在 Dart 中都可以用“命名参数 + `copyWith` 方法”直接替代。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写函数 `String createTag(String text, {String color = 'blue', bool bold = false, String? icon})`，
//   根据传入的命名参数返回格式化描述，测试以不同顺序传参和省略部分参数。
//
// 练习 2（理解题）：
//   设计一个不可变类 `DialogOptions`，包含 `required String title`、`String? content`、
//   `String confirmText = '确定'`、`String cancelText = '取消'`、`bool barrierDismissible = true`，
//   使用 `const` 构造函数，并为其添加一个 `copyWith(...)` 方法。
//
// 练习 3（实战题）：
//   思考你平时在 Java 项目中写过的一个超过 5 个字段的 `@Builder` DTO 类，将其改写为
//   Dart 的 `const` 命名参数类，体验“零样板代码 + 编译期必填校验”。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - **整个 Flutter Widget 树都是命名参数的舞台**！例如：
//   ```dart
//   Container(
//     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//     margin: const EdgeInsets.only(bottom: 12),
//     decoration: BoxDecoration(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(8),
//     ),
//     child: Text(
//       'Hello Flutter',
//       maxLines: 1,
//       overflow: TextOverflow.ellipsis,
//     ),
//   )
//   ```
// - 约定俗成：自定义 Widget 时，通常把 `super.key` 放在第一个命名参数，把 `child` 或
//   `children` 放在最后一个命名参数（对应 lint 规则 `sort_child_properties_last`）。
