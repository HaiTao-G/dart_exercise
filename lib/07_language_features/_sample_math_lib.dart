/// 辅助演示库：用于配合 `library.dart` 与 `import_export.dart` 演示库级私有与精确导入导出。
library;

/// 公开常量：可被其他库导入使用。
const double taxRate = 0.13;

/// 库级私有常量：仅在当前 `.dart` 库文件内可见，外部库无法访问。
const double _internalFeeRate = 0.02;

/// 公开工具函数：计算含税总价（内部可访问同库的私有成员 `_internalFeeRate`）。
double calculateGrossAmount(double netAmount) {
  return netAmount * (1 + taxRate + _internalFeeRate);
}

/// 公开格式化函数：用于演示 `show` / `hide` 过滤与 `as` 命名冲突隔离。
String formatAmount(double amount) {
  return '¥${amount.toStringAsFixed(2)}';
}

/// 公开配置类：演示库内类与顶层函数共享同一私有访问边界。
class LedgerEntry {
  const LedgerEntry({required this.id, required this.amount});

  final String id;
  final double amount;

  /// 库级私有方法：同文件内的顶层函数也可直接调用。
  String _buildAuditLine() => '[AUDIT] $id -> ${formatAmount(amount)}';
}

/// 同库顶层函数可以直接访问 `LedgerEntry._buildAuditLine()`。
String inspectEntryAudit(LedgerEntry entry) => entry._buildAuditLine();
