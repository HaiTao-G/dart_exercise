/// Dart 语言特性：`import`、`as`、`show`/`hide` 与 `export` 桶文件（Barrel File）
library;

import 'dart:math' as math show max, min;

// 1) 使用 `as` 指定命名空间前缀，并配合 `hide` 排除不需要的符号
import '_sample_math_lib.dart' as billing hide taxRate;

// 2) 通过桶文件（Barrel File）一次性引入对外聚合的公共 API
import '_sample_barrel.dart';

// ============================================================================
// 1. 知识点说明
// ============================================================================
// Dart 的模块系统围绕 `import` 和 `export` 构建：
// - `import 'uri';`：引入其他库中的公开符号（类、函数、常量、类型别名、扩展等）。
// - `as prefix`：为导入的库绑定命名空间前缀，彻底解决同名符号冲突并提高可读性。
// - `show A, B`：白名单模式，仅导入指定符号。
// - `hide C, D`：黑名单模式，导入除指定符号之外的全部公开符号。
// - `export 'uri';`：将其他库的公开符号重新导出，常用于构建「桶文件（Barrel File）」，
//   让调用方只需 `import 'package:my_app/models.dart';` 即可按需使用整个模块的公共 API。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 特性       | Java                                      | Dart                                           |
// |------------|-------------------------------------------|------------------------------------------------|
// | 导入粒度   | `import com.foo.Bar;` 或通配 `com.foo.*;` | 默认导入整个库的公开符号，可用 `show`/`hide` 过滤 |
// | 命名冲突   | 只能导入一个，另一个必须写全限定类名      | `import '...' as alias;` 优雅设置短前缀        |
// | 聚合导出   | 无语言级 `export`（需依赖模块描述符/Facade）| `export '...' show ...;` 原生支持桶文件模式    |
// | 延迟加载   | 依赖 ClassLoader / ServiceLoader          | `import '...' deferred as lib;`（主要用于 Web）|
//
// Java 开发者常见痛点：两个不同包都有 `User` 类时，Java 不得不在代码里写满
// `com.company.dto.User`。在 Dart 中只需 `import '.../dto/user.dart' as dto;` 即可写成 `dto.User`。

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) URI 三种写法：
//    - Dart 内置库：`dart:core`（自动导入）、`dart:async`、`dart:convert`、`dart:math`
//    - 包导入（推荐用于跨目录）：`package:dart_exercise/07_language_features/library.dart`
//    - 相对路径导入（同模块内部常用）：`'_sample_math_lib.dart'`
// 2) `show` 与 `hide` 可以和 `as` 组合使用：
//    `import 'dart:math' as math show max, min;`
// 3) 桶文件（Barrel File）设计原则：
//    - 只 `export` 稳定、对外的公共 API，配合 `show` 防止内部辅助函数泄漏。
//    - 避免在库内部互相导入自身的桶文件，防止循环依赖和增量编译变慢。

/// 本文件定义一个同名函数 `formatAmount`，用于演示与 `billing.formatAmount` 共存而不冲突。
String formatAmount(double amount) {
  return 'USD \$${amount.toStringAsFixed(2)}';
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runImportExportDemo() {
  print('=== 07_language_features / import_export.dart ===');

  // 1. 演示 `as` + `show`：只能使用 `math.max` 和 `math.min`
  final clamped = math.min(math.max(120, 0), 100);
  print('math.min/max 裁剪结果: $clamped');

  // 2. 演示 `as` 解决同名函数冲突：本地 `formatAmount` 与 `billing.formatAmount` 共存
  print('本地 formatAmount: ${formatAmount(99.5)}');
  print('带前缀 billing.formatAmount: ${billing.formatAmount(99.5)}');

  // 3. 演示 Barrel File（`_sample_barrel.dart`）统一导出的符号
  // 注意：虽然本文件 `billing` 导入隐藏了 `taxRate`，但 `_sample_barrel.dart` 重新导出了 `taxRate`
  final entry = const LedgerEntry(id: 'INV-8801', amount: 200.0);
  final gross = calculateGrossAmount(entry.amount);
  print('通过 Barrel 导入的税率: $taxRate');
  print('通过 Barrel 导入的计算结果: ${billing.formatAmount(gross)}');
  print(describeBarrelSummary(gross));
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 导入两个包含同名顶层符号的库但未加 `as` 或 `hide`，导致 `ambiguous_import` 编译错误。
// 2) 桶文件（Barrel File）过度导出且相互引用，造成循环依赖或热重载/分析器性能下降。
// 3) 相对导入与 `package:` 导入混用指向同一文件：
//    在极少数反射或 `identical` / 静态变量场景下（尤其测试目录 `test/` 引用 `lib/` 时），
//    应统一规范导入路径（`test/` 中始终使用 `package:` 导入 `lib/` 代码）。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：同时导入 `dart:math` 和自定义工具文件（也定义一个 `max` 函数），分别使用
//         `as` 前缀与 `hide max` 两种方式消除命名冲突。
// 练习 2：创建一个模拟领域模块目录，包含 `user.dart`、`order.dart` 与桶文件 `domain.dart`，
//         在 `domain.dart` 中使用 `export ... show ...` 仅暴露模型类，隐藏内部辅助函数。
// 练习 3：尝试用 `import 'dart:convert' show jsonEncode, jsonDecode;` 编写一个极简 JSON
//         序列化函数，体会白名单导入对 IDE 自动补全噪音的降低效果。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `import 'package:flutter/material.dart';` 本身就是一个超大型 Barrel File，内部通过
//   数十条 `export` 聚合了 `widgets.dart`、`painting.dart`、`rendering.dart` 等子库。
// - 当项目同时使用 `flutter/material.dart` 和自定义组件库（如都叫 `Button` 或 `Card`）时，
//   常用 `import 'package:flutter/material.dart' hide Card;` 或 `as ui` 解决冲突。
// - 在 Clean Architecture / Feature-First 分层中，每个 Feature 模块对外仅暴露一个
//   `feature_auth.dart` 桶文件，隐藏内部 DataSource/DTO 实现细节。

void main() {
  runImportExportDemo();
}
