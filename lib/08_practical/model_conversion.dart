/// 工程实战：分层模型转换（DTO -> Domain Entity -> ViewModel）、`copyWith` 与值相等性
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 在中大型客户端/后端架构（Clean Architecture / MVVM）中，通常不直接把接口 JSON 结构
// 透传到 UI 层，而是拆分为三层职责清晰的不可变模型：
// 1) DTO（Data Transfer Object）：贴合后端接口字段命名（如 snake_case、时间戳字符串、分单位整数）。
// 2) Domain Entity（领域实体）：业务核心模型，强类型、带领域行为与不变式约束。
// 3) ViewModel / UiModel（视图模型）：专为 UI 渲染准备好的展示字段（如格式化金额、徽章文案、脱敏手机号）。
//
// 同时，Dart 不可变模型必须掌握两大基石：
// - `copyWith(...)`：基于现有对象克隆并局部替换若干字段，返回新实例。
// - `==` 与 `hashCode`：实现值语义（Value Equality），配合 `Object.hash(...)` 避免手算哈希出错。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java                                         | Dart                                           |
// |------------|----------------------------------------------|------------------------------------------------|
// | 值对象     | Java 16+ `record` / Lombok `@Value`          | `const` 类 + `final` 字段 + 重写 `==`/`hashCode` |
// | 克隆修改   | Lombok `@Builder(toBuilder = true)`          | 惯例方法 `copyWith({Type? field})`             |
// | 分层映射   | MapStruct `Mapper` 接口                      | `extension` 扩展方法（如 `toEntity()`/`toUi()`）|
// | 哈希计算   | `Objects.hash(a, b, c)`                      | `Object.hash(a, b, c)` / `Object.hashAll(list)`|

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) 为什么推荐用 `extension` 写模型转换？
//    把 `dto.toEntity()`、`entity.toViewModel()` 放在映射层的 `extension` 中，能让 Domain Entity
//    保持零外部依赖（既不知道 JSON DTO，也不知道 UI ViewModel）。
// 2) `==` 与 `hashCode` 标准模板：
//    - 先用 `identical(this, other)` 短路判断引用相等。
//    - 再用 `other is MyClass && runtimeType == other.runtimeType` 判断类型并逐字段比较。
//    - 重写 `==` 时必须同步重写 `hashCode`（触发 `hash_and_equals` lint 保护）。
// 3) `copyWith` 的经典写法：`name: name ?? this.name`（若需支持显式置 `null`，可用哨兵对象或包装函数）。

/// 第 1 层：接口 DTO（贴近后端 JSON 协议）
class UserDto {
  const UserDto({
    required this.userId,
    required this.nickName,
    required this.phoneNumber,
    required this.balanceCents,
    required this.vipLevel,
  });

  final String userId;
  final String nickName;
  final String phoneNumber;
  final int balanceCents;
  final int vipLevel;
}

/// 第 2 层：领域实体（纯业务逻辑，支持 `copyWith` 与值相等性）
class UserEntity {
  const UserEntity({
    required this.id,
    required this.name,
    required this.phone,
    required this.balanceYuan,
    required this.isVip,
  });

  final String id;
  final String name;
  final String phone;
  final double balanceYuan;
  final bool isVip;

  UserEntity copyWith({
    String? id,
    String? name,
    String? phone,
    double? balanceYuan,
    bool? isVip,
  }) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      balanceYuan: balanceYuan ?? this.balanceYuan,
      isVip: isVip ?? this.isVip,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserEntity &&
        other.runtimeType == runtimeType &&
        other.id == id &&
        other.name == name &&
        other.phone == phone &&
        other.balanceYuan == balanceYuan &&
        other.isVip == isVip;
  }

  @override
  int get hashCode => Object.hash(id, name, phone, balanceYuan, isVip);

  @override
  String toString() =>
      'UserEntity(id: $id, name: $name, balance: $balanceYuan, isVip: $isVip)';
}

/// 第 3 层：UI 视图模型（所有展示文案都已提前格式化，Widget 只管渲染）
class UserProfileViewModel {
  const UserProfileViewModel({
    required this.displayName,
    required this.maskedPhone,
    required this.formattedBalance,
    required this.badgeLabel,
  });

  final String displayName;
  final String maskedPhone;
  final String formattedBalance;
  final String badgeLabel;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfileViewModel &&
        other.displayName == displayName &&
        other.maskedPhone == maskedPhone &&
        other.formattedBalance == formattedBalance &&
        other.badgeLabel == badgeLabel;
  }

  @override
  int get hashCode =>
      Object.hash(displayName, maskedPhone, formattedBalance, badgeLabel);

  @override
  String toString() =>
      'UserProfileViewModel($displayName | $maskedPhone | $formattedBalance | [$badgeLabel])';
}

/// 分层映射扩展：保持领域模型纯净。
extension UserDtoMapper on UserDto {
  UserEntity toEntity() {
    return UserEntity(
      id: userId,
      name: nickName.trim().isEmpty ? '匿名用户' : nickName.trim(),
      phone: phoneNumber,
      balanceYuan: balanceCents / 100.0,
      isVip: vipLevel > 0,
    );
  }
}

extension UserEntityToViewModel on UserEntity {
  UserProfileViewModel toViewModel() {
    final masked = phone.length >= 7
        ? '${phone.substring(0, 3)}****${phone.substring(phone.length - 4)}'
        : phone;
    return UserProfileViewModel(
      displayName: name,
      maskedPhone: masked,
      formattedBalance: '¥${balanceYuan.toStringAsFixed(2)}',
      badgeLabel: isVip ? 'VIP 会员' : '普通用户',
    );
  }
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runModelConversionDemo() {
  print('=== 08_practical / model_conversion.dart ===');

  // 1. DTO -> Domain Entity -> ViewModel 完整链路
  const dto = UserDto(
    userId: 'U-1001',
    nickName: '  陈工  ',
    phoneNumber: '13812345678',
    balanceCents: 12890,
    vipLevel: 2,
  );
  final entity = dto.toEntity();
  final viewModel = entity.toViewModel();

  print('Entity: $entity');
  print('ViewModel: $viewModel');

  // 2. 使用 copyWith 产生新的不可变快照（原对象完全不被污染）
  final rechargedEntity = entity.copyWith(
    balanceYuan: entity.balanceYuan + 100,
  );
  print('充值前 Entity 余额: ${entity.balanceYuan}');
  print('充值后 Entity 余额: ${rechargedEntity.balanceYuan}');

  // 3. 值相等性验证（== 与 hashCode）
  final sameEntity = dto.toEntity();
  print('identical(entity, sameEntity): ${identical(entity, sameEntity)}');
  print('entity == sameEntity: ${entity == sameEntity}');
  print('hashCode 一致: ${entity.hashCode == sameEntity.hashCode}');
  print('entity == rechargedEntity: ${entity == rechargedEntity}');
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 在包含 `List` / `Map` 字段的类中直接用 `other.items == items`：
//    Dart 默认的 `List.==` 是引用比较而非元素逐项比较！需要手写元素比对或使用
//    `package:collection` 的 `ListEquality` / `freezed` / `equatable`。
// 2) `copyWith` 无法把某个可空字段重新设为 `null`：
//    因为 `field: field ?? this.field` 无法区分「调用方没传」还是「调用方显式传了 null」；
//    需要置空时可用哨兵对象 `const _unset = Object();` 解决。
// 3) 只重写了 `==` 却忘记重写 `hashCode`，会导致对象放入 `Set` 或作为 `Map` 的 Key 时行为异常。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：为 `UserEntity` 增加一个可空字段 `String? email`，使用哨兵常量 `const Object _unset = Object();`
//         改造 `copyWith`，使其既支持不传参保持原值，也支持显式传 `email: null` 清空邮箱。
// 练习 2：编写 `ProductDto`、`ProductEntity` 和 `ProductCardViewModel` 三层模型，
//         完成「原价分 -> 折后元 -> 带货币符号与折扣标签文案」的转换链。
// 练习 3：把两个字段完全相同但引用不同的 `UserEntity` 放入 `Set<UserEntity>`，验证集合去重后长度为 1。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - BLoC / Riverpod 状态对比：状态管理框架在 emit 新状态时依赖 `prevState == nextState`
//   决定是否触发 Widget 重建（Rebuild）；如果没有正确实现值相等性，会导致大量无效重绘！
// - UI 渲染解耦：把金额格式化、时间相对展示（「3 分钟前」）、手机号脱敏放进 ViewModel 映射层，
//   让 `build()` 方法极其清爽，并且转换逻辑可以 100% 脱离 Flutter Widget 跑纯 Dart 单元测试。

void main() {
  runModelConversionDemo();
}
