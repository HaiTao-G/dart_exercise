// ============================================================================
// 04_oop / 09. 增强枚举（Enhanced Enums）
// ============================================================================
//
// 【1. 知识点说明】
// 早期的 Dart 枚举非常简陋（只能列举几个常量名），但从 Dart 2.17 起，Dart 推出了
// **增强枚举（Enhanced Enums）**，能力全面对齐甚至在部分语法上超越了 Java `enum`！
//
// Dart 增强枚举支持：
// 1. 声明 `final` 实例字段与 `const` 构造函数（每个枚举值都是在编译期创建的常量实例）。
// 2. 声明实例方法、getter、静态方法，甚至覆写 `toString()` 或运算符。
// 3. 使用 `implements` 实现接口、使用 `with` 混入 Mixin，甚至支持泛型 `enum Box<T>`！
// 4. 自带 `values` 列表、`.index` 下标、`.name` 字符串名，以及 `values.byName('...')` 查找方法。
// 5. 配合 Dart 3 的 `switch` 表达式，拥有**编译期穷尽性检查（Exhaustiveness Checking）**——
//    漏处理任何一个枚举值都会直接编译报错，无需写容易掩盖 Bug 的 `default` 分支！
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法：
// ```java
// public enum HttpStatus {
//     OK(200, "Success"),
//     BAD_REQUEST(400, "Bad Request"),
//     INTERNAL_ERROR(500, "Internal Server Error");
//
//     private final int code;
//     private final String message;
//
//     HttpStatus(int code, String message) {
//         this.code = code;
//         this.message = message;
//     }
//     public int getCode() { return code; }
//     public boolean isSuccess() { return code >= 200 && code < 300; }
// }
// ```
//
// Dart 写法：
// ```dart
// enum HttpStatus implements Comparable<HttpStatus> {
//   ok(200, 'Success'),
//   badRequest(400, 'Bad Request'),
//   internalError(500, 'Internal Server Error'); // 成员列表以分号 ; 结束
//
//   final int code;
//   final String message;
//
//   const HttpStatus(this.code, this.message); // 必须是 const 构造！
//
//   bool get isSuccess => code >= 200 && code < 300;
//
//   @override
//   int compareTo(HttpStatus other) => code.compareTo(other.code);
// }
// ```
//
// 底层差异分析：
// - 命名规范差异：Java 枚举值通常全大写下划线（`BAD_REQUEST`）；
//   Dart 官方风格规范（Effective Dart）推荐枚举值使用**小驼峰命名（`badRequest`）**。
// - 编译期常量：Java 枚举实例是在类加载阶段于堆上初始化的；Dart 枚举的所有实例都强制是
//   编译期 `const` 常量，因此枚举构造器必须标注 `const`，且所有实例字段必须是 `final`。
// - 枚举常量级覆写：Java 允许单个枚举值各自带匿名类体覆写抽象方法（如 `PLUS { double apply(...) {} }`）；
//   Dart 增强枚举不支持单个枚举值带独立类体，而是通过把策略/函数作为字段传入，或在枚举方法中使用
//   穷尽 `switch (this)` 来实现（更简洁且编译器保证不会漏分支）。
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 语法约束（4 条铁律）：
//    - 所有实例字段必须是 `final`；
//    - 所有生成式构造函数必须是 `const`；
//    - `factory` 构造函数只能返回已存在的枚举值之一（不能凭空 new 新实例）；
//    - 不能覆写 `index`、`hashCode` 和 `==`（保证枚举值身份唯一且可靠）。
// 2. 内置实用成员：
//    - `MyEnum.values`：`List<MyEnum>` 常量列表；
//    - `e.name`：枚举值的标识符名称（例如 `HttpStatus.badRequest.name == 'badRequest'`）；
//    - `MyEnum.values.byName('ok')`：按名称查找（找不到会抛 `ArgumentError`）；
//    - `MyEnum.values.asNameMap()`：转成 `Map<String, MyEnum>` 做安全查找（找不到返回 `null`）。
// 3. 结合 `switch (this)` 实现多态行为，享受编译期穷尽检查。
// ============================================================================

/// 契约接口：可描述的业务状态
abstract interface class Describable {
  String get description;
}

/// 增强枚举：带字段、const 构造、getter、实现接口、静态查找工厂
enum OrderStatus implements Describable, Comparable<OrderStatus> {
  pending(0, '待支付', canCancel: true),
  paid(1, '已支付', canCancel: true),
  shipped(2, '已发货', canCancel: false),
  delivered(3, '已签收', canCancel: false),
  cancelled(4, '已取消', canCancel: false);

  final int code;
  final String label;
  final bool canCancel;

  /// 增强枚举的构造函数必须是 const
  const OrderStatus(this.code, this.label, {required this.canCancel});

  /// 工厂构造器：按后端整数状态码安全映射回已有枚举实例
  factory OrderStatus.fromCode(int code) {
    for (final OrderStatus status in OrderStatus.values) {
      if (status.code == code) {
        return status;
      }
    }
    throw ArgumentError.value(code, 'code', '未知的订单状态码');
  }

  /// 计算属性：是否为终态
  bool get isTerminal => this == delivered || this == cancelled;

  /// 使用 Dart 3 穷尽 switch 表达式（类似 Java 单个枚举值覆写方法，且编译期防漏项）
  OrderStatus? get nextStatus => switch (this) {
    OrderStatus.pending => OrderStatus.paid,
    OrderStatus.paid => OrderStatus.shipped,
    OrderStatus.shipped => OrderStatus.delivered,
    OrderStatus.delivered || OrderStatus.cancelled => null,
  };

  @override
  String get description => '[$code:$name] $label (可取消=$canCancel)';

  @override
  int compareTo(OrderStatus other) => code.compareTo(other.code);
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runEnumsDemo() {
  print('=== 09. 增强枚举（Enhanced Enums）===');

  // 1. 遍历所有枚举值与自定义属性/方法
  for (final OrderStatus status in OrderStatus.values) {
    print(
      '  index=${status.index} -> ${status.description}, '
      'next=${status.nextStatus?.label ?? '无(终态)'}',
    );
  }

  // 2. 通过内置 byName 与自定义 factory fromCode 反向解析
  final OrderStatus byName = OrderStatus.values.byName('shipped');
  final OrderStatus byCode = OrderStatus.fromCode(1);
  print('byName("shipped") = ${byName.label}');
  print('fromCode(1)       = ${byCode.label}');

  // 3. 安全按名称查找（避免 byName 抛异常）
  final OrderStatus? unknown = OrderStatus.values.asNameMap()['refunded'];
  print('asNameMap()["refunded"] = $unknown');

  // 4. 接口多态与 Comparable 排序
  final List<OrderStatus> unsorted = <OrderStatus>[
    OrderStatus.delivered,
    OrderStatus.pending,
    OrderStatus.paid,
  ]..sort();
  print('按 code 排序结果: ${unsorted.map((OrderStatus s) => s.label).toList()}');
}

void main() => runEnumsDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 忘记在最后一个枚举值后面加分号 `;`：
//    只要枚举体内包含字段、构造函数或方法，枚举值列表末尾必须以 `;` 结束，否则语法报错。
// 2. 忘记给枚举构造函数加 `const`：
//    `OrderStatus(this.code);` 会直接报错，必须写成 `const OrderStatus(this.code);`。
// 3. 用 `byName()` 解析外部不可信字符串却不处理异常：
//    后端新增枚举值时 `values.byName(raw)` 会直接抛 `ArgumentError`；
//    解析后端 JSON 时建议用 `values.asNameMap()[raw] ?? fallback` 或自定义带兜底的 `fromCode`。
// 4. 在 `switch (status)` 里习惯性写 `default:`：
//    写上 `default:` 反而会关闭 Dart 3 的“枚举穷尽性编译检查”！以后新增一个枚举值时，
//    编译器就无法提醒你哪些 `switch` 漏掉了新状态。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 定义一个增强枚举 `LogLevel`（`debug`、`info`、`warn`、`error`），包含字段
//    `final int severity` 和 `final String prefix`，并实现 `bool operator >=(LogLevel other)`
//    用于判断是否达到日志输出阈值。
// 2. [理解题] Java 允许在枚举常量后直接写 `{ @Override ... }` 匿名子类体，而 Dart 不允许。
//    请对比“Dart 在枚举方法里用穷尽 `switch (this)`”和“Java 匿名子类体”两种方案在可读性与维护性上的优劣。
// 3. [实战题] 定义一个 `HttpMethod` 增强枚举（`get`、`post`、`put`、`delete`），包含
//    `final String raw`、`final bool isIdempotent`（是否幂等）、`final bool allowsBody`，
//    并提供一个 `factory HttpMethod.parse(String input)`（大小写不敏感）。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - 页面状态与主题枚举：如 `ThemeMode`、`MainAxisAlignment`、`CrossAxisAlignment`、`Brightness`，
//   以及业务层的 `PaymentMethod`（直接携带图标名、主题色十六进制值、展示文案，无需再写一堆 `switch` 映射表）。
// - 路由与 Tab 配置：用增强枚举定义底部导航栏 `AppTab`（携带 `routePath`、`label`、`iconCode`），
//   直接用 `AppTab.values.map(...)` 生成整个 `BottomNavigationBar`。
// ============================================================================
