/// Dart 语言特性：库（Library）与库级私有可见性（`_`）
library;

import '_sample_math_lib.dart';

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 在 Dart 中，代码组织与封装的基本边界是「库（Library）」，而不是「类（Class）」：
// - 默认情况下，每一个 `.dart` 文件本身就是一个独立的库。
// - Dart 没有 `public`、`protected`、`private` 关键字；可见性完全由标识符前缀决定：
//   - 不以下划线 `_` 开头：库外公开（Public）。
//   - 以下划线 `_` 开头：库级私有（Library-Private），仅当前库内可见。
// - Dart 2.19+ 推荐使用无名 `library;` 指令（搭配文档注释）为库提供库级文档，
//   无需再写传统冗长的 `library my_package.my_feature;` 命名。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java                                      | Dart                                       |
// |------------|-------------------------------------------|--------------------------------------------|
// | 访问修饰符 | public / protected / package-private / private | 仅 2 种：公开（无前缀）与库级私有（`_` 前缀） |
// | 封装边界   | `private` 限制在单个类内部                | `_` 限制在整个库（通常即单个 `.dart` 文件）内 |
// | 包内共享   | 同 package 下的多个 `.java` 文件互访默认成员 | 同目录的不同 `.dart` 文件属于不同库，不能互访 `_` |
// | 友元/多文件| 无友元；依赖 package-private 或内部类     | 同一库可用 `part` / `part of` 拆分多文件共享 `_` |
//
// 资深 Java 开发者最容易惊讶的一点：
// 在同一个 `.dart` 文件里，类 A 可以直接访问类 B 的 `_secret` 字段与 `_helper()` 方法！

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) `library;`：位于文件顶部，用于承载库级 `///` 文档注释或配合 `part` 指令。
// 2) 库级私有成员：不仅类字段/方法可以是 `_foo`，顶层变量、顶层函数、整个类
//    （如 `class _InternalCache`）都可以加 `_` 隐藏在库内部。
// 3) `part` / `part of`：仅在需要把一个超大库拆成多个文件且共享 `_` 状态时使用
//    （如代码生成 `*.g.dart` / `*.freezed.dart`），日常业务模块更推荐拆成独立库 + `export`。

/// 本库内的公开账户类，包含库级私有字段 `_balance`。
class BankAccount {
  BankAccount(this.owner, double initialBalance) : _balance = initialBalance;

  final String owner;
  double _balance;

  double get balance => _balance;

  void deposit(double amount) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', '存款金额必须大于 0');
    }
    _balance += amount;
  }

  /// 库级私有方法：仅限当前 `library.dart` 内部调用。
  void _applyInternalAdjustment(double delta) {
    _balance += delta;
  }
}

/// 同库内的审计服务：可以直接访问 `BankAccount` 的 `_balance` 与 `_applyInternalAdjustment`。
/// 这在 Java 中需要两个类处于内部类/外部类关系，而在 Dart 中只要同属一个库即可。
class _InternalAuditService {
  void reconcile(BankAccount account, double fee) {
    account._applyInternalAdjustment(-fee);
  }
}

/// 库级私有顶层函数：外部文件即使 `import 'library.dart'` 也看不到该函数。
String _formatAccountStatus(BankAccount account) {
  return '账户[${account.owner}] 当前余额: ¥${account._balance.toStringAsFixed(2)}';
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runLibraryDemo() {
  print('=== 07_language_features / library.dart ===');

  final account = BankAccount('张架构', 1000.0);
  account.deposit(250.5);
  print('存款后 -> ${_formatAccountStatus(account)}');

  // 同库协作：内部审计服务合法访问 BankAccount 的库级私有方法
  final auditService = _InternalAuditService();
  auditService.reconcile(account, 10.5);
  print('内部对账扣费后 -> ${_formatAccountStatus(account)}');

  // 跨库边界验证：可以访问 `_sample_math_lib.dart` 的公开 API，但无法访问其 `_internalFeeRate`
  final entry = const LedgerEntry(id: 'ORD-2026-001', amount: 500.0);
  print('跨库公开 API 税率: $taxRate');
  print(
    '跨库公开 API 计算含税额: ${calculateGrossAmount(entry.amount).toStringAsFixed(2)}',
  );
  print('跨库通过对方公开方法间接读取其私有逻辑: ${inspectEntryAudit(entry)}');
  // 下面两行若取消注释会在编译期报错，因为以下标识符属于另一个库的私有成员：
  // print(_internalFeeRate);
  // print(entry._buildAuditLine());
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 误以为 `_` 等同于 Java 的 `private`：
//    在同一个 `.dart` 文件中写多个类时，它们彼此能看到对方的 `_` 字段，容易造成意外耦合。
//    如果希望严格封装，应将类拆分到独立的 `.dart` 文件中。
// 2) 在公开 API 签名中暴露私有类型（触发 `library_private_types_in_public_api`）：
//    例如 `class _State {}` 被公开函数作为返回类型返回，调用方无法声明该变量类型。
// 3) 滥用 `part` / `part of`：
//    新手常把整个业务模块用 `part` 串成一个巨型库，导致私有边界完全失效；
//    现代 Dart 最佳实践是优先使用小而独立的库 + `import`/`export`。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：在 `lib/07_language_features/` 下新建一个 `_practice_secret.dart` 文件，
//         定义一个公开类 `TokenVault` 和一个库级私有字段 `_secretKey`，并提供一个
//         只返回脱敏后前 4 位的公开方法 `maskedKey()`，在另一个文件中验证无法直接访问 `_secretKey`。
// 练习 2：在同一库内编写 `Order` 类与 `OrderValidator` 类，体验 `OrderValidator` 直接访问
//         `Order._rawDiscount`；随后把 `OrderValidator` 移至独立文件，观察编译报错并通过
//         合理的公开只读 getter 修复。
// 练习 3：将 `BankAccount` 改造为不支持负余额扣款的版本，把校验逻辑抽成库级私有函数
//         `_ensureSufficientBalance(BankAccount account, double amount)` 并测试异常分支。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `StatefulWidget` 与其状态类 `class _MyPageState extends State<MyPage>` 通常写在同一个
//   `.dart` 文件中：`_MyPageState` 是库级私有类，外部页面只能构造 `MyPage`，无法直接操作其内部状态。
// - 页面内部的私有子组件（如 `class _HeaderSection extends StatelessWidget`）通过 `_` 限制在
//   当前页面文件内，避免污染全局自动补全列表，同时保持文件结构清晰。
// - 代码生成工具（`json_serializable`、`freezed`、`riverpod_generator`）生成的 `*.g.dart`
//   文件通过 `part of` 融入原库，从而能无缝访问原类中的私有字段和私有构造函数。

void main() {
  runLibraryDemo();
}
