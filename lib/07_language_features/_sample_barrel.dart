/// 辅助桶文件（Barrel File）：演示通过 `export` 聚合多个子模块的公开 API。
library;

export '_sample_math_lib.dart' show LedgerEntry, calculateGrossAmount, taxRate;

/// 桶文件自身也可以补充导出额外的高层封装类型或函数。
String describeBarrelSummary(double amount) {
  return '通过 Barrel 统一导出入口接入的金额：${amount.toStringAsFixed(2)}';
}
