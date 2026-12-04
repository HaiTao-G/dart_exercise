/// 工程实战：JSON 序列化与反序列化（`dart:convert` + 手写 `fromJson`/`toJson`）
library;

import 'dart:convert';

// ============================================================================
// 1. 知识点说明
// ============================================================================
// Dart 标准库 `dart:convert` 内置了 `jsonDecode` 与 `jsonEncode`：
// - `jsonDecode(String source)`：将 JSON 字符串解码为 `Object?`（实际运行时为
//   `Map<String, dynamic>`、`List<dynamic>`、`String`、`int`、`double`、`bool`、`null`）。
// - `jsonEncode(Object? object)`：将基础类型或实现了 `Map<String, dynamic> toJson()` 方法的
//   对象递归编码为 JSON 字符串。
// - 由于 Flutter 禁止运行时反射，实体类需要提供 `factory Xxx.fromJson(Map<String, dynamic> json)`
//   与 `Map<String, dynamic> toJson()`（小型模型手写，中大型项目用 `json_serializable` / `freezed` 生成）。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java (Jackson / Gson)                        | Dart (`dart:convert` + 代码生成)                |
// |------------|----------------------------------------------|-------------------------------------------------|
// | 反序列化   | `objectMapper.readValue(str, Order.class)`   | `Order.fromJson(jsonDecode(str) as Map<...>)`   |
// | 序列化     | `objectMapper.writeValueAsString(order)`     | `jsonEncode(order)`（自动调用 `order.toJson()`）|
// | 底层机制   | 运行时反射读取字段/Getter + `@JsonProperty`  | 手写或 `build_runner` 生成显式 Map 映射代码     |
// | 类型安全   | `TypeReference<List<Order>>` 擦除绕过        | 显式 `.map((e) => Item.fromJson(e as ...))`     |
//
// 资深 Java 开发者最需注意的差异：
// 1) JSON 中数字 `100` 在 Dart 解码为 `int`，`100.5` 解码为 `double`。如果字段声明为 `double`，
//    直接 `json['price'] as double` 遇到整数 `100` 会抛 `TypeError`！正确写法是 `(json['price'] as num).toDouble()`。
// 2) 开启 `strict-casts: true` 后，绝不能依赖 `dynamic` 隐式强转，必须显式做 `as` 或 Dart 3 模式匹配。

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) `factory Model.fromJson(Map<String, dynamic> json)`：
//    - 嵌套对象：先将子字段强转为 `Map<String, dynamic>`，再委托子类的 `fromJson`。
//    - 嵌套列表：先将列表字段强转为 `List<dynamic>`，再 `.map((e) => Child.fromJson(e as Map<String, dynamic>)).toList()`。
//    - 可空/默认值：`json['remark'] as String?` 或 `(json['tags'] as List<dynamic>? ?? const <dynamic>[])`。
// 2) `Map<String, dynamic> toJson()`：
//    - `jsonEncode` 遇到自定义对象时会自动查找并调用其 `toJson()` 方法，因此 `jsonEncode(order)` 可直接工作。

/// 嵌套子模型：订单明细项。
class OrderItemModel {
  const OrderItemModel({
    required this.sku,
    required this.title,
    required this.quantity,
    required this.unitPrice,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      sku: json['sku'] as String,
      title: json['title'] as String,
      quantity: (json['quantity'] as num).toInt(),
      // 关键防坑：后端 JSON 传整数 `99` 时解码为 int，必须先转 `num` 再 `.toDouble()`
      unitPrice: (json['unit_price'] as num).toDouble(),
    );
  }

  final String sku;
  final String title;
  final int quantity;
  final double unitPrice;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'sku': sku,
    'title': title,
    'quantity': quantity,
    'unit_price': unitPrice,
  };
}

/// 嵌套子模型：收货地址。
class ShippingAddressModel {
  const ShippingAddressModel({required this.city, required this.detail});

  factory ShippingAddressModel.fromJson(Map<String, dynamic> json) {
    return ShippingAddressModel(
      city: json['city'] as String,
      detail: json['detail'] as String,
    );
  }

  final String city;
  final String detail;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'city': city,
    'detail': detail,
  };
}

/// 顶层聚合模型：订单。
class OrderModel {
  const OrderModel({
    required this.orderNo,
    required this.createdAt,
    required this.address,
    required this.items,
    this.couponCode,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'] as List<dynamic>? ?? const <dynamic>[];
    return OrderModel(
      orderNo: json['order_no'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      address: ShippingAddressModel.fromJson(
        json['address'] as Map<String, dynamic>,
      ),
      items: rawItems
          .map(
            (Object? item) =>
                OrderItemModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      couponCode: json['coupon_code'] as String?,
    );
  }

  final String orderNo;
  final DateTime createdAt;
  final ShippingAddressModel address;
  final List<OrderItemModel> items;
  final String? couponCode;

  double get totalAmount => items.fold<double>(
    0.0,
    (double sum, OrderItemModel item) => sum + item.unitPrice * item.quantity,
  );

  Map<String, dynamic> toJson() => <String, dynamic>{
    'order_no': orderNo,
    'created_at': createdAt.toIso8601String(),
    'address': address.toJson(),
    'items': items.map((OrderItemModel e) => e.toJson()).toList(),
    if (couponCode != null) 'coupon_code': couponCode,
  };
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runJsonSerializationDemo() {
  print('=== 08_practical / json_serialization.dart ===');

  const rawJson = '''
  {
    "order_no": "SO-20261204-001",
    "created_at": "2026-12-04T08:30:00Z",
    "coupon_code": "FLUTTER20",
    "address": {
      "city": "上海",
      "detail": "张江高科技园区 88 号"
    },
    "items": [
      {"sku": "BOOK-DART", "title": "Dart 语言精粹", "quantity": 2, "unit_price": 69},
      {"sku": "BOOK-FLUT", "title": "Flutter 架构实战", "quantity": 1, "unit_price": 89.5}
    ]
  }
  ''';

  // 1. 反序列化：String -> Map<String, dynamic> -> OrderModel
  final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
  final order = OrderModel.fromJson(decoded);
  print('订单号: ${order.orderNo}, 城市: ${order.address.city}');
  print(
    '商品数: ${order.items.length}, 总额: ¥${order.totalAmount.toStringAsFixed(2)}',
  );

  // 2. 序列化：OrderModel -> 格式化 JSON 字符串（自动调用各层级 toJson）
  const encoder = JsonEncoder.withIndent('  ');
  final prettyJson = encoder.convert(order);
  print('重新序列化为 JSON:\n$prettyJson');
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) `json['price'] as double` 在后端返回 `69`（无小数点）时直接运行时崩溃：
//    一定要写成 `(json['price'] as num).toDouble()`。
// 2) `json['tags'] as List<String>` 运行时报错：
//    `jsonDecode` 产生的列表运行时类型永远是 `List<dynamic>`，绝不能直接 `as List<String>`，
//    必须用 `List<String>.from(json['tags'] as List<dynamic>)` 或 `.cast<String>().toList()`。
// 3) 忽略空字段或字段缺失：接口演进时老版本可能缺少某些字段，应结合 `??` 提供合理默认值或使用可空类型。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：为 `OrderModel` 增加一个 `OrderStatus` 枚举字段（`pending`、`paid`、`shipped`），
//         实现枚举与 JSON 字符串之间的安全互转（遇到未知枚举值时兜底为 `unknown`）。
// 练习 2：编写一个泛型解析函数 `List<T> parseJsonList<T>(String raw, T Function(Map<String, dynamic>) fromJson)`，
//         解析包含 3 个 `OrderItemModel` 的 JSON 数组字符串。
// 练习 3：构造一个缺少 `coupon_code` 且 `items` 为 `null` 的 JSON 字符串，验证你的 `fromJson`
//         是否能够优雅降级而不抛出异常。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - REST API 接口响应解析：配合 `dio` 或 `http` 拿到 JSON 后转为强类型 DTO，再交给状态管理层。
// - 本地持久化缓存：使用 `shared_preferences` 或 `flutter_secure_storage` 存储用户配置时，
//   通常通过 `jsonEncode(settings)` 存为字符串，启动时再 `jsonDecode` 恢复。
// - 大型工程标配：当字段超过 10 个或嵌套很深时，改用 `@JsonSerializable()` 或 `@freezed`
//   自动生成 `fromJson`/`toJson`，彻底消除手写键名拼错风险。

void main() {
  runJsonSerializationDemo();
}
