/// 练习题公共数据模型、密封类、枚举与类型定义。
///
/// 题目文件、参考答案文件与测试文件均共享此文件中的模型定义，
/// 以确保类型一致且避免重复声明。
library;

/// 商品不可变数据模型（用于集合操作、筛选、排序、聚合等练习）。
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.category,
    this.inStock = true,
  });

  final String id;
  final String name;
  final double price;
  final String category;
  final bool inStock;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          price == other.price &&
          category == other.category &&
          inStock == other.inStock;

  @override
  int get hashCode => Object.hash(id, name, price, category, inStock);

  @override
  String toString() =>
      'Product(id: $id, name: $name, price: $price, category: $category, inStock: $inStock)';
}

/// 增强枚举：HTTP 状态码（对标 Java 的带字段与方法的 enum）。
enum HttpStatus {
  ok(200, 'OK'),
  created(201, 'Created'),
  badRequest(400, 'Bad Request'),
  unauthorized(401, 'Unauthorized'),
  notFound(404, 'Not Found'),
  internalServerError(500, 'Internal Server Error');

  const HttpStatus(this.code, this.reason);

  final int code;
  final String reason;

  bool get isSuccess => code >= 200 && code < 300;
  bool get isClientError => code >= 400 && code < 500;
  bool get isServerError => code >= 500 && code < 600;
}

/// 几何图形密封类层次结构（用于 Pattern Matching 与穷举 switch 练习）。
sealed class Shape {
  const Shape();
}

final class Circle extends Shape {
  const Circle(this.radius);
  final double radius;
}

final class Rectangle extends Shape {
  const Rectangle(this.width, this.height);
  final double width;
  final double height;
}

final class Triangle extends Shape {
  const Triangle(this.base, this.height);
  final double base;
  final double height;
}

/// 自定义业务异常（用于异常处理练习）。
class AppException implements Exception {
  const AppException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'AppException($code): $message';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppException &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          message == other.message;

  @override
  int get hashCode => Object.hash(code, message);
}

/// 泛型分页结果包装类（用于真泛型练习）。
class PageResult<T> {
  const PageResult({
    required this.items,
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int pageSize;
  final int total;

  bool get hasMore => page * pageSize < total;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! PageResult<T> || other.runtimeType != runtimeType) {
      return false;
    }
    if (items.length != other.items.length) return false;
    for (var i = 0; i < items.length; i++) {
      if (items[i] != other.items[i]) return false;
    }
    return page == other.page &&
        pageSize == other.pageSize &&
        total == other.total;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(items), page, pageSize, total);

  @override
  String toString() =>
      'PageResult(page: $page, pageSize: $pageSize, total: $total, items: $items)';
}

/// 零成本封装类型：分（以整数表示金额，避免浮点精度误差）。
extension type const Cents(int value) {
  Cents operator +(Cents other) => Cents(value + other.value);
  Cents operator -(Cents other) => Cents(value - other.value);
  double toYuan() => value / 100.0;
}

/// 用户 DTO（用于 JSON 反序列化、Model 转换等进阶练习）。
class UserDto {
  const UserDto({
    required this.id,
    required this.name,
    required this.email,
    this.age,
    this.roles = const <String>[],
  });

  final int id;
  final String name;
  final String email;
  final int? age;
  final List<String> roles;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! UserDto || other.runtimeType != runtimeType) return false;
    if (roles.length != other.roles.length) return false;
    for (var i = 0; i < roles.length; i++) {
      if (roles[i] != other.roles[i]) return false;
    }
    return id == other.id &&
        name == other.name &&
        email == other.email &&
        age == other.age;
  }

  @override
  int get hashCode => Object.hash(id, name, email, age, Object.hashAll(roles));

  @override
  String toString() =>
      'UserDto(id: $id, name: $name, email: $email, age: $age, roles: $roles)';
}

/// 订单明细项。
class OrderItem {
  const OrderItem({
    required this.sku,
    required this.quantity,
    required this.unitPrice,
  });

  final String sku;
  final int quantity;
  final double unitPrice;

  double get subtotal => quantity * unitPrice;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderItem &&
          runtimeType == other.runtimeType &&
          sku == other.sku &&
          quantity == other.quantity &&
          unitPrice == other.unitPrice;

  @override
  int get hashCode => Object.hash(sku, quantity, unitPrice);
}

/// 订单领域模型。
class OrderModel {
  const OrderModel({
    required this.orderId,
    required this.userId,
    required this.items,
    required this.status,
  });

  final String orderId;
  final String userId;
  final List<OrderItem> items;
  final String status;

  double get totalAmount =>
      items.fold<double>(0.0, (double sum, OrderItem e) => sum + e.subtotal);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! OrderModel || other.runtimeType != runtimeType) return false;
    if (items.length != other.items.length) return false;
    for (var i = 0; i < items.length; i++) {
      if (items[i] != other.items[i]) return false;
    }
    return orderId == other.orderId &&
        userId == other.userId &&
        status == other.status;
  }

  @override
  int get hashCode =>
      Object.hash(orderId, userId, Object.hashAll(items), status);
}

/// 模拟 HTTP 请求对象（用于拦截器链练习）。
class MockHttpRequest {
  const MockHttpRequest({
    required this.method,
    required this.path,
    this.headers = const <String, String>{},
    this.body,
  });

  final String method;
  final String path;
  final Map<String, String> headers;
  final String? body;

  MockHttpRequest copyWith({
    String? method,
    String? path,
    Map<String, String>? headers,
    String? body,
  }) {
    return MockHttpRequest(
      method: method ?? this.method,
      path: path ?? this.path,
      headers: headers ?? this.headers,
      body: body ?? this.body,
    );
  }
}

/// 模拟 HTTP 响应对象。
class MockHttpResponse {
  const MockHttpResponse({
    required this.statusCode,
    required this.body,
    this.headers = const <String, String>{},
  });

  final int statusCode;
  final String body;
  final Map<String, String> headers;
}

/// 订单状态机状态（密封类，模拟 BLoC / Riverpod 状态机）。
sealed class OrderState {
  const OrderState();
}

final class OrderPending extends OrderState {
  const OrderPending(this.orderId);
  final String orderId;

  @override
  bool operator ==(Object other) =>
      other is OrderPending && other.orderId == orderId;

  @override
  int get hashCode => orderId.hashCode;
}

final class OrderPaid extends OrderState {
  const OrderPaid(this.orderId, this.transactionId);
  final String orderId;
  final String transactionId;

  @override
  bool operator ==(Object other) =>
      other is OrderPaid &&
      other.orderId == orderId &&
      other.transactionId == transactionId;

  @override
  int get hashCode => Object.hash(orderId, transactionId);
}

final class OrderShipped extends OrderState {
  const OrderShipped(this.orderId, this.trackingNo);
  final String orderId;
  final String trackingNo;

  @override
  bool operator ==(Object other) =>
      other is OrderShipped &&
      other.orderId == orderId &&
      other.trackingNo == trackingNo;

  @override
  int get hashCode => Object.hash(orderId, trackingNo);
}

final class OrderDelivered extends OrderState {
  const OrderDelivered(this.orderId);
  final String orderId;

  @override
  bool operator ==(Object other) =>
      other is OrderDelivered && other.orderId == orderId;

  @override
  int get hashCode => orderId.hashCode;
}

final class OrderCancelled extends OrderState {
  const OrderCancelled(this.orderId, this.reason);
  final String orderId;
  final String reason;

  @override
  bool operator ==(Object other) =>
      other is OrderCancelled &&
      other.orderId == orderId &&
      other.reason == reason;

  @override
  int get hashCode => Object.hash(orderId, reason);
}

/// 订单状态机事件。
sealed class OrderEvent {
  const OrderEvent();
}

final class PayOrderEvent extends OrderEvent {
  const PayOrderEvent(this.transactionId);
  final String transactionId;
}

final class ShipOrderEvent extends OrderEvent {
  const ShipOrderEvent(this.trackingNo);
  final String trackingNo;
}

final class DeliverOrderEvent extends OrderEvent {
  const DeliverOrderEvent();
}

final class CancelOrderEvent extends OrderEvent {
  const CancelOrderEvent(this.reason);
  final String reason;
}

/// 模拟 Flutter Widget 树节点描述（用于 Flutter 迁移综合实战）。
class WidgetSpec {
  const WidgetSpec({
    required this.type,
    this.props = const <String, Object?>{},
    this.children = const <WidgetSpec>[],
  });

  final String type;
  final Map<String, Object?> props;
  final List<WidgetSpec> children;

  @override
  String toString() =>
      'WidgetSpec(type: $type, props: $props, children: $children)';
}

/// 模拟 Flutter 不可变 UI 状态（对标 Riverpod / BLoC State）。
class ProfileUiState {
  const ProfileUiState({
    required this.username,
    required this.followers,
    required this.isFollowing,
    this.bio,
  });

  final String username;
  final int followers;
  final bool isFollowing;
  final String? bio;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProfileUiState &&
          runtimeType == other.runtimeType &&
          username == other.username &&
          followers == other.followers &&
          isFollowing == other.isFollowing &&
          bio == other.bio;

  @override
  int get hashCode => Object.hash(username, followers, isFollowing, bio);

  @override
  String toString() =>
      'ProfileUiState(username: $username, followers: $followers, isFollowing: $isFollowing, bio: $bio)';
}

/// 模拟 Flutter FutureBuilder / AsyncValue 三态密封类。
sealed class UiAsyncState<T> {
  const UiAsyncState();
}

final class UiLoading<T> extends UiAsyncState<T> {
  const UiLoading();
}

final class UiData<T> extends UiAsyncState<T> {
  const UiData(this.value);
  final T value;
}

final class UiError<T> extends UiAsyncState<T> {
  const UiError(this.message);
  final String message;
}
