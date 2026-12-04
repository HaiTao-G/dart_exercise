// ============================================================================
// 04_oop / 05. 隐式接口（Implicit Interfaces & implements）
// ============================================================================
//
// 【1. 知识点说明】
// Dart 最令 Java 开发者耳目一新的特性之一是**隐式接口（Implicit Interface）**：
// 在 Dart 中，没有独立的 `interface` 声明语法（直到 Dart 3 才引入 `interface` 修饰符限制继承），
// **每一个普通的 `class` 都自动隐式定义了一个同名接口**，该接口包含该类的所有公开实例成员
// （方法、getter、setter，但不包含构造函数和 static 成员）。
//
// 因此，哪怕一个类本身是具体实现类（例如 `PaymentGateway`），其他类也可以直接 `implements PaymentGateway`！
// 这带来了两个巨大价值：
// 1. 无需像 Java 那样为了“以后可能需要 Mock 或替换实现”而提前给每个类硬造 `XxxService` + `XxxServiceImpl`。
// 2. 单元测试中编写 Fake / Stub 极其丝滑：直接 `class FakePaymentGateway implements PaymentGateway`，
//    无需引入动态代理字节码库（如 Mockito 的 ByteBuddy）即可完全替换实现并剥离父类副作用。
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法（必须显式抽离 interface，否则无法 implements）：
// ```java
// public interface Clock {
//     long nowMillis();
// }
// public class SystemClock implements Clock {
//     @Override public long nowMillis() { return System.currentTimeMillis(); }
// }
// // 测试打桩必须依赖接口（或靠 Mockito 字节码增强去 Mock 具体类）
// public class FakeClock implements Clock {
//     private long fixed;
//     public FakeClock(long fixed) { this.fixed = fixed; }
//     @Override public long nowMillis() { return fixed; }
// }
// ```
//
// Dart 写法（直接定义具体类，需要打桩时直接 implements 该类本身！）：
// ```dart
// class SystemClock {
//   int nowMillis() => DateTime.now().millisecondsSinceEpoch;
// }
//
// // 无需提前抽离 interface！直接把具体类当作接口来 implements：
// class FakeClock implements SystemClock {
//   int fixedMillis;
//   FakeClock(this.fixedMillis);
//   @override
//   int nowMillis() => fixedMillis;
// }
// ```
//
// 底层差异分析：
// - `extends` vs `implements` 的本质区别：
//   1. 继承数量：`extends` 只能单继承；`implements` 可以同时实现多个接口（用逗号分隔）。
//   2. 代码复用：`extends` 会继承父类的字段内存布局、方法实现体和 `super` 调用能力；
//      `implements` **完全不继承任何实现代码、不继承字段存储、也不能调用 `super`**，
//      你必须把目标类的每一个公开成员（包括普通字段对应的 getter/setter）全部重新实现一遍。
//   3. 构造函数：`extends` 必须调用父类构造函数；`implements` 完全不执行目标类的构造函数（零副作用！）。
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 多接口实现：`class SmartPrinter implements Printable, Scannable { ... }`
// 2. 实现具体类的字段成员：
//    - 如果原类有 `final String host;`（只读字段），`implements` 时必须提供 `String get host`（或声明同名字段）。
//    - 如果原类有 `int timeout;`（可读可写字段），`implements` 时必须同时提供 getter 和 setter（或声明同名可变字段）。
// 3. 私有成员不会被跨库接口暴露：
//    - 跨库 `implements` 时，只需实现公开成员；但在同一库内 `implements`，连 `_` 私有成员也要实现！
// ============================================================================

/// 生产环境的真实短信发送器（具体类，没有专门抽离 interface）
class SmsClient {
  final String endpoint;

  SmsClient(this.endpoint) {
    // 假设真实构造函数会做耗时的连接池初始化
    print('  [SmsClient] 正在连接生产短信网关: $endpoint');
  }

  bool send(String phone, String content) {
    print('  [SmsClient] 调用远程 HTTP 发送短信给 $phone: $content');
    return true;
  }
}

/// 另一个契约接口（用于演示多接口实现）
abstract interface class Auditable {
  List<String> get auditLogs;
}

/// 单测打桩（Fake / Stub）：直接 `implements SmsClient`！
/// 注意：
/// 1. 完全不会触发 SmsClient 的构造函数（不会真的去连网关）！
/// 2. 必须重新实现 SmsClient 的公开成员 `endpoint`（getter）和 `send()`。
class FakeSmsClient implements SmsClient, Auditable {
  @override
  final String endpoint = 'mock://localhost';

  final List<String> _sentLogs = <String>[];
  bool shouldFail = false;

  @override
  bool send(String phone, String content) {
    if (shouldFail) {
      _sentLogs.add('FAIL -> $phone: $content');
      return false;
    }
    _sentLogs.add('OK -> $phone: $content');
    return true;
  }

  @override
  List<String> get auditLogs => List<String>.unmodifiable(_sentLogs);
}

/// 业务服务：直接依赖具体类 SmsClient（得益于隐式接口，测试时可无缝注入 FakeSmsClient）
class AuthService {
  final SmsClient _smsClient;

  const AuthService(this._smsClient);

  bool sendVerificationCode(String phone, String code) {
    return _smsClient.send(phone, '您的验证码是 $code，5 分钟内有效。');
  }
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runInterfacesDemo() {
  print('=== 05. 隐式接口（Implicit Interfaces & implements）===');

  // 1. 生产环境注入真实 SmsClient
  print('-- 场景 A：生产环境 --');
  final SmsClient prodClient = SmsClient('https://sms.example.com');
  final AuthService prodAuth = AuthService(prodClient);
  prodAuth.sendVerificationCode('13800138000', '849201');

  // 2. 单元测试注入 FakeSmsClient（直接 implements 具体类，零网络副作用）
  print('-- 场景 B：单元测试打桩 --');
  final FakeSmsClient fakeClient = FakeSmsClient();
  final AuthService testAuth = AuthService(fakeClient);

  final bool firstTry = testAuth.sendVerificationCode('13900139000', '112233');
  fakeClient.shouldFail = true;
  final bool secondTry = testAuth.sendVerificationCode('13900139000', '445566');

  print('第 1 次发送结果: $firstTry, 第 2 次发送结果: $secondTry');
  print('FakeSmsClient 捕获的审计日志: ${fakeClient.auditLogs}');
  final Object stubAsObject = fakeClient;
  print('fakeClient is SmsClient: ${stubAsObject is SmsClient}');
  print('fakeClient is Auditable: ${stubAsObject is Auditable}');
}

void main() => runInterfacesDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 在 `implements` 的类里尝试调用 `super.method()`：
//    编译直接报错！因为 `implements` 只借用了“类型签名（契约）”，并没有继承父类实现体。
// 2. 忘记实现目标类的普通字段：
//    在 Dart 中，字段 `int count = 0;` 在隐式接口里等价于 `int get count;` 和 `set count(int v);`，
//    `implements` 时必须把这些字段也声明或实现出来，否则报 `Missing concrete implementation`。
// 3. 在同一文件内 `implements` 一个包含 `_privateField` 的类：
//    因为同库可见，编译器会要求你连 `_privateField` 也一起实现！
//    如果只希望外部实现公开契约，应把 Fake 类放在 `test/` 目录（不同库）中。
// 4. 误将 `base class` 拿去跨库 `implements`：
//    如果对方显式声明了 `base class` 或 `final class`，则禁止跨库 `implements`。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 定义一个具体类 `LocalCache`（含 `Map<String, String>` 缓存及 `get`/`put` 方法），
//    再编写一个 `InMemorySpyCache implements LocalCache`，统计 `get` 和 `put` 各自被调用了多少次。
// 2. [理解题] 在 Java 项目中随处可见 `UserService` 接口 + 唯一实现类 `UserServiceImpl`。
//    结合 Dart 的隐式接口机制，解释为什么在 Dart/Flutter 社区通常不鼓励“为了单测而给每个类强行抽接口”？
//    什么情况下仍然值得显式定义 `abstract interface class`？
// 3. [实战题] 编写两个接口 `ComparableItem` 和 `Serializable`，让一个 `Product` 类同时实现这两个接口，
//    并验证同一实例可以分别赋值给这两个接口类型的变量。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - Widget 测试与单元测试（`flutter_test` + `mocktail` / `mockito`）：
//   在 Flutter 测试中，常常直接 `class MockHttpClient extends Mock implements HttpClient {}`，
//   无需改动业务代码即可对任何服务类、Bloc、ChangeNotifier 或 Repository 进行彻底隔离打桩。
// - 多协议组合：Flutter 底层大量类同时实现多个接口（如 `Listenable`、`ValueListenable<T>`、`Diagnosticable`）。
// ============================================================================
