/// Dart 语言特性：元数据注解（Annotations）与编译期代码生成理念
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// Dart 中的注解称为「元数据（Metadata）」，以 `@` 开头，后面必须是：
// - 编译期常量引用（如 `@override`、`@deprecated`），或
// - `const` 构造函数调用（如 `@Deprecated('说明')`、`@ApiRoute('/users')`）。
//
// Dart 内置了三个核心元数据注解（来自 `dart:core`）：
// - `@override`：声明重写父类/接口成员（与 Java `@Override` 相同）。
// - `@Deprecated('迁移提示')` / `@deprecated`：标记已废弃 API，IDE 与分析器会给出警告。
// - `@pragma('vm:prefer-inline')`：向编译器/VM 传递底层优化或保留指令（例如 AOT tree-shaking 保留入口）。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java                                         | Dart / Flutter                                 |
// |------------|----------------------------------------------|------------------------------------------------|
// | 定义方式   | `@interface MyAnno { String value(); }`      | 普通类 + `const` 构造函数（无特殊语法关键字）  |
// | 保留策略   | `SOURCE` / `CLASS` / `RUNTIME`               | 无运行时策略枚举；Flutter 禁止运行时反射       |
// | 生态读取   | Spring / Jackson 大量使用运行时反射读取注解  | `build_runner` + `source_gen` 编译期生成代码   |
// | 最贴近对标 | Java APT（MapStruct / Lombok / Dagger）      | `json_serializable` / `freezed` / `injectable` |
//
// 【核心原理：为什么 Flutter 禁用 `dart:mirrors` 运行时反射？】
// 1) 包体积（Tree-Shaking）：移动端 App 对安装包体积极其敏感。如果允许运行时反射动态查找任意
//    类/方法，AOT 编译器就无法判断哪些代码从未被调用，Tree-Shaking 会彻底失效，导致包体暴涨。
// 2) 启动性能与 AOT 编译：Flutter Release 模式全部 AOT 编译为原生机器码（ARM64），
//    不支持运行时动态字节码生成（无 Spring CGLIB / ByteBuddy）。
// 3) 类型安全：通过 `build_runner` 在开发/构建期读取注解并生成 `.g.dart` 源码，
//    所有错误提前在编译期暴露，零运行时反射开销——这与 Java 的 MapStruct、Dagger、GraalVM Native Image 理念完全一致！

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) 自定义注解类：只需编写一个所有字段为 `final`、提供 `const` 构造函数的普通类。
// 2) 注解可附加在库、类、混入、扩展、枚举、字段、构造函数、方法、参数等几乎任意声明上。
// 3) 注解本身在运行期不会自动产生副作用；它的消费者主要是：
//    - Dart Analyzer（静态分析与 lint 检查，如 `@override`、`@Deprecated`、`package:meta` 的 `@immutable`）
//    - 代码生成器（`build_runner` 解析 AST 并在编译前产出 `.g.dart` 文件）

/// 自定义常量元数据注解：模拟类似 Spring `@RequestMapping` 或 Retrofit `@GET` 的路由声明。
class ApiRoute {
  const ApiRoute(this.path, {this.method = 'GET', this.requiresAuth = true});

  final String path;
  final String method;
  final bool requiresAuth;

  @override
  String toString() => '$method $path (auth=$requiresAuth)';
}

/// 自定义常量元数据注解：标记字段对应的 JSON 键名（对标 `@JsonKey` / Jackson `@JsonProperty`）。
class FieldAlias {
  const FieldAlias(this.jsonName);

  final String jsonName;
}

/// 模拟基类，演示 `@override` 与 `@Deprecated`。
abstract class BasePaymentGateway {
  const BasePaymentGateway();

  String charge(double amount);

  @Deprecated('请改用 charge(amount)，该旧接口将在 2.0 移除')
  String legacyPay(double amount) => charge(amount);
}

@ApiRoute('/api/v1/payments', method: 'POST')
class AlipayGateway extends BasePaymentGateway {
  const AlipayGateway({required this.merchantId});

  @FieldAlias('merchant_id')
  final String merchantId;

  @override
  String charge(double amount) {
    return 'Alipay[$merchantId] 扣款成功: ¥${amount.toStringAsFixed(2)}';
  }
}

/// 模拟 `build_runner` 在编译期扫描 `@ApiRoute` 注解后生成出来的静态路由表。
/// 运行时直接查表，完全不需要 `dart:mirrors` 反射！
class GeneratedRouteRegistry {
  static const Map<String, ApiRoute> routes = <String, ApiRoute>{
    'AlipayGateway': ApiRoute('/api/v1/payments', method: 'POST'),
  };
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runAnnotationsDemo() {
  print('=== 07_language_features / annotations.dart ===');

  const gateway = AlipayGateway(merchantId: 'MCH-9527');
  print(gateway.charge(199.0));

  // 读取模拟代码生成的静态元数据表（零反射开销，AOT 友好）
  final routeMeta = GeneratedRouteRegistry.routes['AlipayGateway'];
  print('编译期生成的路由元数据: $routeMeta');

  // 若调用废弃方法 `gateway.legacyPay(10)`，分析器会给出 deprecated_member_use_from_same_package 提示。
  print('提示：Flutter 生态中注解由 Analyzer 与 build_runner 消费，不使用运行时反射。');
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 忘记给自定义注解类写 `const` 构造函数：
//    非 `const` 构造函数不能作为 `@MyAnnotation(...)` 使用，会直接编译报错。
// 2) 试图在 Flutter 项目中 `import 'dart:mirrors';`：
//    Flutter 构建工具会直接拒绝编译；凡是需要自动序列化、依赖注入、路由表的场景，
//    请直接选用基于 `build_runner` 的代码生成方案。
// 3) 写了注解却忘了运行 `dart run build_runner build`：
//    注解不会自动生效，修改带注解的模型后必须重新触发代码生成（或开启 `watch` 模式）。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：定义一个自定义注解 `@Cacheable(ttlSeconds: 60, keyPrefix: 'user')`，包含命名可选参数
//         与默认值，并将其标注在一个 `UserService` 类的方法上。
// 练习 2：编写一个包含 `@Deprecated('请使用 fetchUserById')` 的旧方法，在 IDE 中观察删除线
//         与 `dart analyze` 的提示信息。
// 练习 3：调研并对比 Java 的 `MapStruct` 与 Dart 的 `json_serializable` / `freezed`，
//         用注释总结两者在「编译期生成代码」与「零运行时反射」上的共同点。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `package:meta` 提供的 `@immutable`（`Widget` 基类即标注了 `@immutable`，强制所有字段为 `final`）、
//   `@protected`、`@mustCallSuper`（如 `State.dispose()` 必须调用 `super.dispose()`）、`@visibleForTesting`。
// - 数据建模：`@JsonSerializable()`、`@freezed` 自动生成 `fromJson`、`toJson`、`copyWith`、`==`。
// - 依赖注入与路由：`@injectable`、`@RoutePage()`、`@riverpod` 在编译期生成无反射装配代码。
// - 原生平台入口：`@pragma('vm:entry-point')` 用于标记后台 Isolate 或原生插件回调入口，防止 AOT 裁掉。

void main() {
  runAnnotationsDemo();
}
