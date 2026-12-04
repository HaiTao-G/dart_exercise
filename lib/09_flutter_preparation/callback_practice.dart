/// Flutter 迁移准备：回调函数（`VoidCallback`/`ValueChanged<T>`）与状态提升（Lifting State Up）
/// （覆盖 Flutter 迁移场景 7）
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 【场景 7】Flutter 采用「单向数据流（Unidirectional Data Flow）」与「状态提升（Lifting State Up）」：
// - 数据向下流动：父组件通过构造函数参数把当前状态（如 `value`、`selectedTag`）传给子组件。
// - 事件向上冒泡：子组件不直接修改父组件状态，而是通过回调函数（如 `onPressed`、`onChanged`）
//   把用户意图通知给父组件，由父组件统一更新状态并重新向下渲染！
//
// Flutter SDK 中最常用的两个标准函数类型别名（`typedef`）：
// - `typedef VoidCallback = void Function();` —— 无参数、无返回值（如按钮点击 `onPressed`）。
// - `typedef ValueChanged<T> = void Function(T value);` —— 接收新值（如输入框 `onChanged`、开关切换）。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java (Android / Swing / JavaFX)              | Dart / Flutter                                 |
// |------------|----------------------------------------------|------------------------------------------------|
// | 无参回调   | `Runnable` / `View.OnClickListener`          | `VoidCallback` (`void Function()`)             |
// | 带值回调   | `Consumer<T>` / `OnCheckedChangeListener`    | `ValueChanged<T>` (`void Function(T value)`)   |
// | 禁用状态   | `button.setEnabled(false)`                   | 约定 `onPressed: null` 即表示按钮自动置灰禁用！|
// | 传递方式   | 匿名内部类或 Lambda                          | 一等公民函数值、Lambda 或方法 Tear-off         |

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) 在纯 Dart 中定义与 Flutter 完全一致的 `typedef`：
//    `typedef VoidCallback = void Function();`
//    `typedef ValueChanged<T> = void Function(T value);`
// 2) 可空回调表达「禁用态」是 Flutter 极具代表性的惯例：
//    `final VoidCallback? onPressed;` —— 当 `onPressed == null` 时，按钮呈现禁用态且忽略点击。
// 3) 空安全调用可空回调：`onPressed?.call();` —— 极其简洁优雅，无需写 `if (onPressed != null) onPressed!();`。

/// 与 Flutter `dart:ui` / `foundation.dart` 完全同名的标准回调类型别名。
typedef VoidCallback = void Function();
typedef ValueChanged<T> = void Function(T value);

/// 子组件 1：模拟 Flutter 的 `ElevatedButton`（无状态，仅接收 `label` 与可空 `onPressed`）。
class SimulatedButton {
  const SimulatedButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  bool get isEnabled => onPressed != null;

  void simulateTap() {
    if (onPressed == null) {
      print('  [Button "$label"] 已禁用 (onPressed == null)，忽略点击');
      return;
    }
    print('  [Button "$label"] 被点击 -> 触发 onPressed 回调');
    onPressed?.call();
  }
}

/// 子组件 2：模拟 Flutter 的搜索输入框 `TextField`（通过 `ValueChanged<String>` 上报输入变化）。
class SimulatedSearchField {
  const SimulatedSearchField({
    required this.currentValue,
    required this.onChanged,
  });

  final String currentValue;
  final ValueChanged<String> onChanged;

  void simulateTyping(String newText) {
    print(
      '  [SearchField] 用户输入 "$newText" (旧值: "$currentValue") -> 触发 onChanged',
    );
    onChanged(newText);
  }
}

/// 子组件 3：模拟筛选标签栏（演示泛型 `ValueChanged<String>`）。
class SimulatedFilterBar {
  const SimulatedFilterBar({
    required this.options,
    required this.selectedOption,
    required this.onSelected,
  });

  final List<String> options;
  final String selectedOption;
  final ValueChanged<String> onSelected;

  void simulateSelect(String option) {
    if (!options.contains(option)) return;
    print('  [FilterBar] 切换选中 "$option" -> 触发 onSelected');
    onSelected(option);
  }
}

/// 父组件（状态所有者）：统一持有搜索词、筛选标签与商品源数据，向下传值、向上收事件。
class CatalogSearchPage {
  static const List<String> _allItems = <String>[
    'Dart 核心编程',
    'Flutter 布局指南',
    'Flutter 状态管理',
    'Java 到 Dart 迁移手册',
  ];

  String _keyword = '';
  String _selectedCategory = '全部';

  List<String> get _filteredItems {
    return _allItems.where((String title) {
      final matchesCategory =
          _selectedCategory == '全部' || title.contains(_selectedCategory);
      final matchesKeyword =
          _keyword.isEmpty ||
          title.toLowerCase().contains(_keyword.toLowerCase());
      return matchesCategory && matchesKeyword;
    }).toList();
  }

  /// 模拟 Flutter `build()`：每次状态变化后重新构造子组件并打印当前 UI。
  ({
    SimulatedSearchField searchField,
    SimulatedFilterBar filterBar,
    SimulatedButton clearButton,
  })
  build() {
    final results = _filteredItems;
    print(
      '[Page Build] 分类=$_selectedCategory, 关键词="$_keyword" -> 匹配 ${results.length} 条: $results',
    );

    final hasFilter = _keyword.isNotEmpty || _selectedCategory != '全部';

    return (
      searchField: SimulatedSearchField(
        currentValue: _keyword,
        onChanged: _handleKeywordChanged,
      ),
      filterBar: SimulatedFilterBar(
        options: const <String>['全部', 'Flutter', 'Dart'],
        selectedOption: _selectedCategory,
        onSelected: _handleCategorySelected,
      ),
      // 当无筛选条件时传 null，按钮自动进入禁用态（Flutter 经典约定）
      clearButton: SimulatedButton(
        label: '重置筛选',
        onPressed: hasFilter ? _handleReset : null,
      ),
    );
  }

  void _handleKeywordChanged(String value) {
    _keyword = value;
  }

  void _handleCategorySelected(String category) {
    _selectedCategory = category;
  }

  void _handleReset() {
    _keyword = '';
    _selectedCategory = '全部';
  }
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runCallbackPracticeDemo() {
  print('=== 09_flutter_preparation / callback_practice.dart ===');

  final page = CatalogSearchPage();

  // 第 1 帧：初始状态（重置按钮处于禁用态）
  var ui = page.build();
  ui.clearButton.simulateTap();

  // 第 2 帧：用户在子组件 FilterBar 选中 'Flutter' -> 回调通知父组件更新 -> 重新 build
  ui.filterBar.simulateSelect('Flutter');
  ui = page.build();

  // 第 3 帧：用户在子组件 SearchField 输入 '状态' -> 回调通知父组件更新 -> 重新 build
  ui.searchField.simulateTyping('状态');
  ui = page.build();

  // 第 4 帧：此时重置按钮已启用，点击后通过 VoidCallback 重置父组件全部状态 -> 重新 build
  ui.clearButton.simulateTap();
  page.build();
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 把函数调用结果误传成回调函数：
//    错误：`ElevatedButton(onPressed: _handleReset(), ...)`（在 build 时就立即执行了！）
//    正确：`ElevatedButton(onPressed: _handleReset, ...)` 或 `onPressed: () => _handleReset()`。
// 2) 子组件偷偷在内部保存一份与父组件重复的副本状态，导致「数据源不唯一（Two Sources of Truth）」，
//    父组件重置后子组件界面却还显示旧值。
// 3) 回调嵌套超过 3~4 层（Prop Drilling）：此时不应继续层层透传回调，而应改用
//    `InheritedWidget` / `Provider` / `Riverpod` 直接跨层通信。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：编写一个 `SimulatedStepperWidget`（数量加减器），接收 `int count`、`VoidCallback? onDecrement`、
//         `VoidCallback? onIncrement`；当 `count <= 1` 时父组件传 `onDecrement: null` 禁用减号按钮。
// 练习 2：使用自定义 `typedef OnItemAction = void Function(String id, bool isFavorite);`
//         实现一个支持「收藏/取消收藏」双向状态提升的列表项组件。
// 练习 3：将本文件中的 `SimulatedButton` 改造为支持异步回调 `Future<void> Function()? onPressed`，
//         在异步任务执行期间自动防止重复点击（防抖/锁态）。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `ElevatedButton(onPressed: ...)`、`TextField(onChanged: ...)`、`Switch(onChanged: ...)`、
//   `TabBar(onTap: ...)`、`RefreshIndicator(onRefresh: ...)` 全部基于回调向上传递交互事件。
// - 保持叶子 Widget 尽量无状态（`StatelessWidget`），把共享状态提升到最近的公共父组件或
//   Notifier 中，是写出高复用、易测试 Flutter UI 的黄金法则。

void main() {
  runCallbackPracticeDemo();
}
