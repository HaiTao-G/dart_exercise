/// Flutter 迁移准备：不可变状态快照（`final`/`const`）、`copyWith` 与 `ChangeNotifier` 模拟
/// （覆盖 Flutter 迁移场景 2）
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 【场景 2】Flutter 是典型的声明式 UI 框架，核心公式是：`UI = f(State)`。
// 为了让状态变化可预测、易调试、避免「改了一处意外污染另一处」的隐蔽 Bug，Flutter 强烈推崇：
// 1) 不可变状态快照（Immutable State）：所有字段声明为 `final`，支持 `const` 初始状态。
// 2) 通过 `copyWith(...)` 生成新状态对象，而不是原地修改 `state.count++` 或 `state.items.add(...)`。
// 3) 配合观察者模式（Flutter 内置 `ChangeNotifier` / `ValueNotifier`），每次用新状态替换旧状态后
//    调用 `notifyListeners()`，通知订阅的 UI 组件自动重绘！

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java                                         | Dart / Flutter                                 |
// |------------|----------------------------------------------|------------------------------------------------|
// | 不可变对象 | `final` 字段 + `record` / `List.copyOf(...)` | `final` 字段 + `const` 构造 + `List.unmodifiable`|
// | 局部更新   | Lombok `@With` / `toBuilder().xxx().build()` | `state.copyWith(field: newValue)`              |
// | 观察者模式 | `PropertyChangeSupport` / Spring Event       | `ChangeNotifier` / `ValueNotifier<T>`          |
// | 集合防篡改 | `Collections.unmodifiableList(...)`          | `List<T>.unmodifiable(...)`                    |

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) `const` 初始状态：`static const CartState initial = CartState();`
//    编译期即可确定内存常量，多处复用零额外分配。
// 2) 更新不可变列表的惯用写法（展开运算符 `...`）：
//    - 添加元素：`List<CartItem>.unmodifiable(<CartItem>[..._state.items, newItem])`
//    - 移除元素：`List<CartItem>.unmodifiable(_state.items.where((e) => e.sku != sku))`
// 3) 轻量模拟 Flutter 的 `ChangeNotifier`：维护 `List<void Function()> _listeners`，
//    对外提供 `addListener`、`removeListener`、`notifyListeners`。

/// 购物车单项（不可变值对象）。
class CartItem {
  const CartItem({
    required this.sku,
    required this.name,
    required this.price,
    required this.quantity,
  });

  final String sku;
  final String name;
  final double price;
  final int quantity;

  CartItem copyWith({int? quantity}) {
    return CartItem(
      sku: sku,
      name: name,
      price: price,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  String toString() =>
      '$name x$quantity (¥${(price * quantity).toStringAsFixed(2)})';
}

/// 购物车不可变状态快照（所有字段 `final`，默认构造为 `const`）。
class CartState {
  const CartState({this.items = const <CartItem>[], this.isSubmitting = false});

  static const CartState initial = CartState();

  final List<CartItem> items;
  final bool isSubmitting;

  double get totalPrice => items.fold<double>(
    0.0,
    (double sum, CartItem item) => sum + item.price * item.quantity,
  );

  int get totalCount =>
      items.fold<int>(0, (int sum, CartItem item) => sum + item.quantity);

  CartState copyWith({List<CartItem>? items, bool? isSubmitting}) {
    return CartState(
      items: items ?? this.items,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }

  @override
  String toString() =>
      'CartState(count=$totalCount, total=¥${totalPrice.toStringAsFixed(2)}, submitting=$isSubmitting, items=$items)';
}

/// 纯 Dart 模拟 Flutter 的 `ChangeNotifier` 基类。
class SimpleChangeNotifier {
  final List<void Function()> _listeners = <void Function()>[];

  void addListener(void Function() listener) {
    _listeners.add(listener);
  }

  void removeListener(void Function() listener) {
    _listeners.remove(listener);
  }

  void notifyListeners() {
    // 拷贝快照遍历，防止回调中移除监听器导致并发修改异常
    for (final listener in List<void Function()>.of(_listeners)) {
      listener();
    }
  }

  void dispose() {
    _listeners.clear();
  }
}

/// 购物车 ViewModel / Notifier：所有变更都通过生成新的 `CartState` 快照驱动 UI 刷新。
class CartNotifier extends SimpleChangeNotifier {
  CartState _state = CartState.initial;

  CartState get state => _state;

  void addItem(CartItem item) {
    final existingIndex = _state.items.indexWhere(
      (CartItem e) => e.sku == item.sku,
    );
    final List<CartItem> nextItems;
    if (existingIndex == -1) {
      nextItems = <CartItem>[..._state.items, item];
    } else {
      nextItems = <CartItem>[
        for (var i = 0; i < _state.items.length; i++)
          if (i == existingIndex)
            _state.items[i].copyWith(
              quantity: _state.items[i].quantity + item.quantity,
            )
          else
            _state.items[i],
      ];
    }
    _emit(_state.copyWith(items: List<CartItem>.unmodifiable(nextItems)));
  }

  void removeBySku(String sku) {
    final nextItems = _state.items.where((CartItem e) => e.sku != sku).toList();
    _emit(_state.copyWith(items: List<CartItem>.unmodifiable(nextItems)));
  }

  void setSubmitting(bool submitting) {
    _emit(_state.copyWith(isSubmitting: submitting));
  }

  void _emit(CartState nextState) {
    _state = nextState;
    notifyListeners();
  }
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runStateImmutabilityDemo() {
  print('=== 09_flutter_preparation / state_immutability.dart ===');

  final notifier = CartNotifier();
  final history = <CartState>[notifier.state];

  void uiListener() {
    history.add(notifier.state);
    print('[UI 自动重建] ${notifier.state}');
  }

  notifier.addListener(uiListener);

  // 依次触发状态演进
  notifier.addItem(
    const CartItem(sku: 'A1', name: '蓝牙耳机', price: 299.0, quantity: 1),
  );
  notifier.addItem(
    const CartItem(sku: 'B2', name: '充电线', price: 39.0, quantity: 2),
  );
  notifier.addItem(
    const CartItem(sku: 'A1', name: '蓝牙耳机', price: 299.0, quantity: 1),
  );
  notifier.setSubmitting(true);
  notifier.removeBySku('B2');

  // 因为每次都生成全新不可变快照，历史状态快照完好无损（支持撤销/时间旅行调试）
  print('共记录状态快照数: ${history.length}');
  print('初始快照未被污染: ${history.first}');
  print('最终快照: ${history.last}');

  notifier.removeListener(uiListener);
  notifier.dispose();
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 以为把 `List` 字段声明成 `final` 就不可变了：
//    `final List<CartItem> items;` 只是引用不可重赋值，但仍然可以 `items.add(...)` 原地修改！
//    原地修改会导致 `oldState == newState` 返回 `true`，Provider/Riverpod/BLoC 直接拒绝重绘 UI！
//    正确做法是始终构造新 List（`[...old, added]`）并用 `List.unmodifiable` 保护。
// 2) 页面销毁时忘记 `removeListener` / `dispose()`，导致监听器泄漏。
// 3) 在没有状态变化时频繁调用 `notifyListeners()`，引起整棵子树不必要的重绘。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：为 `CartNotifier` 增加一个 `undo()` 方法，利用不可变历史栈回退到上一次 `CartState`。
// 练习 2：为 `CartState` 增加 `String? couponCode` 和 `double discountAmount` 字段，
//         实现 `applyCoupon` 方法并在 `totalPrice` 中扣除优惠金额（最低为 0）。
// 练习 3：尝试直接调用 `notifier.state.items.add(...)`，观察 `List.unmodifiable` 如何在运行期
//         立即抛出 `UnsupportedError` 帮你抓出违规原地修改。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `ListenableBuilder` / `ValueListenableBuilder` + `ChangeNotifier` 是 Flutter SDK 原生自带的
//   零第三方依赖状态管理方案，官方 App Architecture 指南中 ViewModel 即直接继承 `ChangeNotifier`。
// - Riverpod（`Notifier<CartState>`）与 BLoC（`Cubit<CartState>`）同样完全建立在
//   「不可变 State 快照 + `copyWith` 生成新状态」这一核心范式之上。

void main() {
  runStateImmutabilityDemo();
}
