// ============================================================================
// 04_oop / 01. 类与对象（Classes & Objects）
// ============================================================================
//
// 【1. 知识点说明】
// Dart 是一门纯面向对象语言（万物皆对象，包括 int、Function 甚至 null），
// 采用基于类（Class-based）的单继承模型，所有类默认隐式继承自 Object（Null 除外）。
//
// 与 Java 相比，Dart 在“类与封装”上有三个核心理念差异：
// 1. 没有 public / protected / private 关键字：
//    可见性只有两种——公开（默认）与库级私有（标识符以单下划线 `_` 开头）。
//    注意：`_` 是“库（Library，通常即一个 .dart 文件）”级别私有，而不是“类”级别私有！
// 2. 属性统一访问原则（Uniform Access Principle）：
//    Dart 鼓励直接暴露字段，因为每个字段都自带隐式 getter/setter。未来若需要加校验或计算逻辑，
//    可以无缝替换成显式 getter/setter，调用方代码完全无需修改。
// 3. 空安全与字段初始化：
//    非空实例字段必须在构造函数体执行之前完成初始化（字段声明处、构造参数初始化、或初始化列表），
//    否则编译报错；若确实要延迟到运行期赋值，可使用 `late` 或将其声明为可空类型 `T?`。
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法：
// ```java
// public class BankAccount {
//     private final String accountId; // 类级私有
//     private double balance;         // 为了封装必须 private + getter/setter
//     private String nickname;        // 可为 null，编译期不强制检查
//
//     public BankAccount(String accountId, double initialBalance) {
//         this.accountId = accountId;
//         this.balance = initialBalance;
//     }
//
//     public String getAccountId() { return accountId; }
//     public double getBalance() { return balance; }
//     public void deposit(double amount) { this.balance += amount; }
// }
// // 调用时必须写 new，且通过 getter 访问：
// BankAccount acc = new BankAccount("A-1001", 500.0);
// System.out.println(acc.getBalance());
// ```
//
// Dart 写法：
// ```dart
// class BankAccount {
//   final String accountId; // 公开只读字段（自带隐式 getter，无 setter）
//   double _balance;        // 库级私有字段（以 _ 开头）
//   String? nickname;       // 显式可空字段，默认为 null
//
//   BankAccount(this.accountId, this._balance);
//
//   double get balance => _balance; // 仅暴露只读属性
//   void deposit(double amount) => _balance += amount;
// }
// // 调用时省略 new（Dart 2+ 推荐不写 new），直接像属性一样访问：
// final acc = BankAccount('A-1001', 500.0);
// print(acc.balance);
// ```
//
// 底层差异分析：
// - 封装粒度：Java 的 `private` 限制在单个类内部，同包下用默认访问权限或 `protected`；
//   Dart 没有包（package）级可见性概念，也没有 `protected` 关键字（Flutter 中仅通过
//   `package:meta` 的 `@protected` 注解做静态分析提示），同一 `.dart` 文件（同一个库）内的
//   所有类都可以互相访问彼此的 `_` 私有成员。
// - 内存与初始化：Java 对象分配后会先将所有字段零初始化（0 / false / null），再跑构造函数；
//   Dart 在空安全机制下，编译器通过确定性赋值分析（Definite Assignment），保证非空字段在
//   构造体运行前必然已被赋合法值，彻底杜绝 Java 中常见的“未初始化字段导致 NPE”。
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 库级私有 `_identifier`：
//    - 不仅可用于字段（`_balance`），还可用于方法（`_logTransaction()`）、甚至整个类（`class _AuditLog`）。
//    - 在同一个文件中，外部函数或其他类仍可直接读写 `_balance`；但只要被其他文件 `import`，
//      所有 `_` 开头成员都会完全不可见。
// 2. 空安全字段的 4 种合法初始化方式：
//    - 声明时直接赋初值：`int retryCount = 0;`
//    - 构造参数初始化形式（Initializing Formal）：`User(this.name);`
//    - 初始化列表：`: createdAt = DateTime.now()`
//    - 标记为可空（`String? bio;`）或延迟初始化（`late String token;`）。
// 3. `final` 与 `static const`：
//    - 实例级不可变字段用 `final`（相当于 Java 的 `final` 实例字段）。
//    - 类级编译期常量必须写成 `static const`（Dart 不允许实例字段声明为 `const`）。
// 4. `new` 关键字可选：
//    - Dart 2 起 `new` 关键字可完全省略，且官方 lint 推荐不写 `new`。
// 5. 级联操作符 `..`（Cascade Notation）：
//    - 对同一对象连续调用多个方法或赋值属性时，无需像 Java Builder 那样让每个 setter `return this;`，
//      直接用 `..` 即可完成链式配置。
// ============================================================================

/// 演示：类定义、库级私有、空安全字段初始化与统一访问原则
class BankAccount {
  /// 类级编译期常量（对应 Java 的 `public static final String CURRENCY = "CNY";`）
  static const String defaultCurrency = 'CNY';

  /// 公开不可变字段（隐式只有 getter，无 setter）
  final String accountId;

  /// 公开可变字段（隐式同时拥有 getter 和 setter）
  String ownerName;

  /// 显式可空字段：未传值时默认为 null
  String? nickname;

  /// 库级私有字段：仅当前 `.dart` 文件内可见
  double _balance;

  /// 延迟初始化字段：承诺在使用前一定会被赋值（如由外部生命周期或方法注入）
  late final String openedRegion;

  /// 记录交易流水的私有列表
  final List<String> _transactions = <String>[];

  BankAccount(this.accountId, this.ownerName, double initialBalance)
    : _balance = initialBalance {
    _record('开户存入 ¥${initialBalance.toStringAsFixed(2)}');
  }

  /// 对外暴露只读余额，隐藏内部可变字段 `_balance`
  double get balance => _balance;

  /// 对外暴露不可修改的交易记录视图
  List<String> get transactions => List<String>.unmodifiable(_transactions);

  void deposit(double amount) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', '存款金额必须大于 0');
    }
    _balance += amount;
    _record('存入 +¥${amount.toStringAsFixed(2)}');
  }

  bool withdraw(double amount) {
    if (amount <= 0 || amount > _balance) {
      return false;
    }
    _balance -= amount;
    _record('取出 -¥${amount.toStringAsFixed(2)}');
    return true;
  }

  /// 库级私有方法
  void _record(String message) {
    _transactions.add('[$accountId] $message');
  }

  @override
  String toString() {
    final String display = nickname ?? ownerName;
    return 'BankAccount($accountId, holder=$display, '
        'balance=¥${_balance.toStringAsFixed(2)} $defaultCurrency)';
  }
}

/// 同一库（同一文件）内的另一个类，可以合法访问 BankAccount 的 `_` 私有成员
class _InternalAuditor {
  void inspect(BankAccount account) {
    // 在同文件内直接访问 `_balance` 和 `_transactions` 是合法的
    print(
      '  [同库审计员] 直接读取私有字段 _balance = ${account._balance}, '
      '流水条数 = ${account._transactions.length}',
    );
  }
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runClassesDemo() {
  print('=== 01. 类与对象（Classes & Objects）===');

  // 1. 实例化对象（省略 new）并使用级联操作符 `..` 配置属性与方法
  final BankAccount account = BankAccount('ACC-2026-01', '张伟', 1000.0)
    ..nickname = '工资卡'
    ..openedRegion = '上海'
    ..deposit(500.0);

  print('账户信息: $account');
  print('开户地区 (late final): ${account.openedRegion}');

  // 2. 调用业务方法
  final bool ok = account.withdraw(320.5);
  print('取款 320.5 是否成功: $ok, 当前余额: ¥${account.balance}');
  print('交易流水: ${account.transactions}');

  // 3. 验证 Dart 的“库级私有”而非“类级私有”
  final _InternalAuditor auditor = _InternalAuditor();
  auditor.inspect(account);

  // 4. 运行时类型与 Object 根类特性
  final Object boxed = account;
  print(
    '运行时类型: ${account.runtimeType}, 装箱后是否为 BankAccount: ${boxed is BankAccount}',
  );
}

void main() => runClassesDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 误以为 `_field` 是“类级私有”：
//    在同一个 `.dart` 文件中写两个类时，类 B 可以直接改类 A 的 `_field`！
//    如果要严格隔离封装边界，必须把类拆分到不同的 `.dart` 文件（不同的库）中。
// 2. 滥用 `late` 逃避空安全检查：
//    很多 Java 开发者习惯先把字段标成 `late String name;`，结果忘记初始化就读取，
//    运行期直接抛出 `LateInitializationError`（和 Java 的 NPE 一样危险）。
//    能用构造参数初始化或可空类型 `String?` 时，尽量不要用 `late`。
// 3. 试图把实例字段写成 `const`：
//    在 Dart 类中，`const int maxRetry = 3;` 会直接编译报错，必须写 `static const`。
// 4. 给所有字段都无脑加上 `_` 和机械的 getter/setter：
//    这是典型的 Java 惯性写法。在 Dart 中，如果字段没有校验逻辑、不需要只读控制，
//    直接写成公开字段 `String title;` 才是最地道的风格。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 定义一个 `UserProfile` 类，包含不可变字段 `id`、`email`，可变字段 `displayName`，
//    可空字段 `avatarUrl`，以及库级私有字段 `_loginCount`（默认 0）。
//    提供一个 `recordLogin()` 方法递增 `_loginCount`，并提供只读 getter `loginCount`。
// 2. [理解题] 如果你在当前文件底部新增一个函数 `void hack(BankAccount acc) { acc._balance = 999999; }`，
//    能通过编译吗？如果把 `hack` 函数移到另一个 `.dart` 文件并 `import 'classes.dart'`，又会发生什么？
//    请思考 Dart 为什么选择“库级私有”而不是“类级私有”。
// 3. [实战题] 模拟一个配置对象 `HttpClientConfig`（包含 `baseUrl`、`timeoutMs`、`enableLog`、
//    `headers`），使用级联操作符 `..` 完成链式配置，对比 Java 中手写 Builder 模式的繁琐程度。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - State 类私有化：在 Flutter 的 `StatefulWidget` 中，配套的 State 类通常命名为 `_MyPageState`
//   （库级私有），防止外部文件直接操作组件内部状态，同时同一文件内的 `MyPage` 仍可合法创建并返回它。
// - Widget 不可变设计：Flutter 中绝大多数 `Widget`（如 `StatelessWidget`）的所有字段都声明为
//   `final` 公开字段（如 `final String title;`），直接暴露给外部读取，无需像 Java Bean 那样写大量 getter。
// ============================================================================
