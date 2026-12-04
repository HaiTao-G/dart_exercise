// ============================================================================
// 04_oop / 07. 工厂构造函数（Factory Constructors）
// ============================================================================
//
// 【1. 知识点说明】
// 在 Java 中，`new MyClass(...)` 的语义是写死的：JVM 必然在堆上分配一个 `MyClass` 的全新实例，
// 既不能返回缓存旧对象，也不能返回它的某个子类实例——因此 Java 必须退而求其次，把构造器设为 `private`
// 再暴露 `public static MyClass getInstance()` 或 `MyClass.of(...)` 静态工厂方法。
//
// Dart 提供了语言级的 **`factory` 工厂构造函数**，它长得像构造函数（调用方完全无需关心底层是不是
// 新建对象），但拥有普通方法的完全控制权——**必须显式 `return` 一个当前类或其子类的实例**！
//
// `factory` 构造器的 3 大核心用途：
// 1. 单例模式（Singleton）与享元缓存池（Flyweight / Object Pool）：命中缓存直接返回已有实例。
// 2. 返回多态子类（隐藏实现细节）：抽象类也可以写 `factory` 构造器，按参数返回具体子类。
// 3. 复杂反序列化（如 `User.fromJson(Map<String, Object?> json)`）：先做数据清洗/校验/分发，再构造对象。
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法（必须用 private 构造器 + static 工厂方法）：
// ```java
// public class Logger {
//     private static final Map<String, Logger> CACHE = new HashMap<>();
//     private final String name;
//
//     private Logger(String name) { this.name = name; }
//
//     // 调用方必须知道用 Logger.getLogger("http") 而不是 new Logger("http")
//     public static Logger getLogger(String name) {
//         return CACHE.computeIfAbsent(name, Logger::new);
//     }
// }
// ```
//
// Dart 写法（factory 构造函数对调用方完全透明）：
// ```dart
// class Logger {
//   static final Map<String, Logger> _cache = <String, Logger>{};
//   final String name;
//
//   // 私有命名构造器，供内部真正分配实例
//   Logger._internal(this.name);
//
//   // 工厂构造器：调用方直接写 Logger('http') 即可享受享元缓存！
//   factory Logger(String name) {
//     return _cache.putIfAbsent(name, () => Logger._internal(name));
//   }
// }
// ```
//
// 底层差异分析：
// - 调用方零感知重构：在 Dart 中，如果你一开始写的是普通构造函数 `Logger(this.name)`，
//   后来发现需要加对象池缓存或切换成子类实现，只需把它改成 `factory Logger(String name)`，
//   所有外部调用点 `Logger('http')` 一行代码都不用改！而 Java 从 `new Logger()` 改成
//   `Logger.getLogger()` 会导致所有调用点破坏性重构。
// - `this` 的不可用性：`factory` 构造器内部**不能访问 `this`**（因为此时还没有创建出实例），
//   它本质上更像一个伪装成构造器签名的 `static` 方法。
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 私有命名构造 + `factory` 单例模板：
//    ```dart
//    class AppConfig {
//      static final AppConfig _instance = AppConfig._internal();
//      AppConfig._internal();
//      factory AppConfig() => _instance;
//    }
//    ```
// 2. 重定向工厂构造函数（Redirecting Factory Constructor）：
//    如果一个抽象类的工厂构造器只是简单把参数转发给某个默认子类，可以简写成一行：
//    `factory Storage() = MemoryStorage;`
// 3. 结合 Dart 3 模式匹配实现健壮的 `fromJson`：
//    在开启 `strict-casts: true` 时，不要直接把 `Map<String, dynamic>` 隐式赋值，
//    使用 `switch (json)` 模式匹配能同时完成类型校验与安全解构。
// ============================================================================

/// 用途 1：享元缓存池 / 按名称复用的单例（Logger）
class Logger {
  static final Map<String, Logger> _cache = <String, Logger>{};

  final String name;
  int _messageCount = 0;

  /// 私有生成式构造函数，禁止外部直接绕过缓存创建实例
  Logger._internal(this.name);

  /// 工厂构造函数：若同名 Logger 已存在则直接复用
  factory Logger(String name) {
    return _cache.putIfAbsent(name, () => Logger._internal(name));
  }

  void info(String message) {
    _messageCount++;
    print('  [$name #$_messageCount] $message');
  }
}

/// 用途 2：抽象类通过 `factory` 返回多态子类（隐藏具体实现）
abstract class PaymentChannel {
  String get channelName;
  String pay(double amount);

  /// 根据渠道标识返回不同子类实例
  factory PaymentChannel.of(String type) {
    return switch (type.toLowerCase()) {
      'wechat' => const _WeChatPay(),
      'alipay' => const _Alipay(),
      _ => throw UnsupportedError('不支持的支付渠道: $type'),
    };
  }
}

class _WeChatPay implements PaymentChannel {
  const _WeChatPay();

  @override
  String get channelName => '微信支付';

  @override
  String pay(double amount) =>
      '[$channelName] 成功扣款 ¥${amount.toStringAsFixed(2)}';
}

class _Alipay implements PaymentChannel {
  const _Alipay();

  @override
  String get channelName => '支付宝';

  @override
  String pay(double amount) =>
      '[$channelName] 成功扣款 ¥${amount.toStringAsFixed(2)}';
}

/// 用途 3：JSON 反序列化 `factory UserDto.fromJson(...)`
class UserDto {
  final int id;
  final String username;
  final List<String> roles;

  const UserDto({
    required this.id,
    required this.username,
    required this.roles,
  });

  /// 工厂构造器：在真正构造不可变对象前，先进行字段校验与类型转换
  factory UserDto.fromJson(Map<String, Object?> json) {
    return switch (json) {
      {
        'id': final int id,
        'username': final String username,
        'roles': final List<Object?> rawRoles,
      } =>
        UserDto(
          id: id,
          username: username.trim(),
          roles: rawRoles.whereType<String>().toList(growable: false),
        ),
      _ => throw FormatException('无效的 UserDto JSON 结构: $json'),
    };
  }

  @override
  String toString() => 'UserDto(id=$id, username=$username, roles=$roles)';
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runFactoryConstructorDemo() {
  print('=== 07. 工厂构造函数（Factory Constructors）===');

  // 1. 享元缓存复用验证
  final Logger httpLog1 = Logger('HTTP');
  final Logger httpLog2 = Logger('HTTP');
  final Logger dbLog = Logger('DB');

  httpLog1.info('GET /api/v1/orders');
  httpLog2.info('200 OK (32ms)');
  dbLog.info('SELECT * FROM orders LIMIT 20');

  print(
    'identical(httpLog1, httpLog2) = ${identical(httpLog1, httpLog2)}',
  ); // true
  print(
    'identical(httpLog1, dbLog)    = ${identical(httpLog1, dbLog)}',
  ); // false

  // 2. 抽象类工厂返回多态子类
  final PaymentChannel ch1 = PaymentChannel.of('wechat');
  final PaymentChannel ch2 = PaymentChannel.of('alipay');
  print('支付结果 1: ${ch1.pay(99.5)}');
  print('支付结果 2: ${ch2.pay(199.0)}');

  // 3. JSON 反序列化
  final Map<String, Object?> rawJson = <String, Object?>{
    'id': 10086,
    'username': '  dart_master  ',
    'roles': <Object?>['admin', 'developer'],
  };
  final UserDto user = UserDto.fromJson(rawJson);
  print('反序列化成功: $user');
}

void main() => runFactoryConstructorDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 在 `factory` 构造函数里访问 `this` 或使用初始化列表 `: x = 1`：
//    都不允许！`factory` 没有初始化列表，也不能用 `this.x` 参数简写，必须自己在函数体中 `return` 实例。
// 2. 忘记写私有生成式构造器导致无限递归：
//    如果把默认构造写成 `factory Foo() => Foo();`，运行会直接 StackOverflowError！
//    必须配套一个私有命名构造（如 `Foo._internal()`）来真正创建对象。
// 3. 能用普通命名构造（初始化列表）解决时，没必要硬写 `factory`：
//    简单字段赋值用普通命名构造（如 `Point.origin() : this(0, 0);`）更轻量且支持 `const`；
//    只有在需要“缓存复用 / 返回子类 / 复杂预处理”时才用 `factory`。
// 4. 子类试图 `super(...)` 调用父类的 `factory` 构造函数：
//    编译报错！子类构造函数只能调用父类的**生成式（generative）构造函数**，不能调用 `factory` 构造器。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 使用 `factory` 构造函数实现一个全局配置单例 `GlobalSettings`（包含 `environment`
//    和 `enableDebug` 属性），并验证两次调用 `GlobalSettings()` 满足 `identical(a, b) == true`。
// 2. [理解题] 如果某个类只提供了 `factory` 构造函数而没有公开的生成式构造函数，外部文件还能
//    `extends` 这个类吗？还能 `implements` 这个类吗？请分别解释原因。
// 3. [实战题] 定义抽象类 `Shape`（含 `double get area;`），编写 `factory Shape.fromJson(Map<String, Object?> json)`，
//    当 `json['type'] == 'circle'` 时返回 `_Circle`，当 `json['type'] == 'rect'` 时返回 `_Rect`，
//    否则抛出 `FormatException`。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - 数据模型反序列化：Flutter 网络层（配合 `json_serializable` / `freezed`）几乎每个 DTO 都有
//   `factory OrderModel.fromJson(Map<String, dynamic> json) => _$OrderModelFromJson(json);`。
// - 平台自适应组件：如 `Switch.adaptive(...)`、`CircularProgressIndicator.adaptive(...)`，
//   或自定义封装 `factory AppDialog.platform(...)` 按 iOS/Android 返回 Cupertino 或 Material 子类。
// - 全局服务单例：如数据库助手 `DatabaseHelper()`、主题/路由管理器等。
// ============================================================================
