/// 高级练习 Part 3（A21 ~ A25）：Flutter 迁移综合实战。
///
/// 涵盖：Widget 参数树构建、不可变状态 copyWith、FutureBuilder 三态映射、
/// StreamBuilder 实时聚合与回调状态提升（State Lifting）。
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

import '../exercise_models.dart';

/// 题目编号：A21
/// 知识点：Flutter 声明式 Widget 树构建（命名参数 + Collection-if/for）
/// 题目描述：根据标题 `title`、可选副标题 `subtitle` 和条目列表 `items`，构建一个 `WidgetSpec` 树：
/// - 根节点：`type: 'Column'`，`props: {'title': title}`
/// - `children` 顺序：
///   1. 始终包含 `WidgetSpec(type: 'Title', props: {'text': title})`
///   2. 若 `subtitle != null && subtitle.isNotEmpty`，包含 `WidgetSpec(type: 'Subtitle', props: {'text': subtitle})`
///   3. 为 `items` 中每个元素生成 `WidgetSpec(type: 'ListTile', props: {'label': item})`
/// 输入输出要求：
/// - 输入：`{required String title, String? subtitle, required List<String> items}`
/// - 输出：`WidgetSpec`
/// 参考测试用例：
/// - `exA21BuildCardWidgetSpec(title: 'News', subtitle: 'Today', items: ['A', 'B'])` 的 `children.length == 4`。
WidgetSpec exA21BuildCardWidgetSpec({
  required String title,
  String? subtitle,
  required List<String> items,
}) {
  throw UnimplementedError('A21 尚未作答');
}

/// 题目编号：A22
/// 知识点：不可变 UI 状态更新（`copyWith` + Sentinel 处理可空字段置空）
/// 题目描述：实现 `ProfileUiState` 的不可变更新函数：
/// - 若 `toggleFollow == true`：翻转 `isFollowing`，同时若变为已关注则 `followers + 1`，取消关注则 `followers - 1`（最低为 0）
/// - 若 `clearBio == true`：将 `bio` 显式置为 `null`；否则若 `newBio != null` 则更新为 `newBio`，否则保留原值
/// 输入输出要求：
/// - 输入：`ProfileUiState current`, `{bool toggleFollow = false, String? newBio, bool clearBio = false}`
/// - 输出：`ProfileUiState`
/// 参考测试用例：
/// - 切换关注并清空 `bio` 时返回新实例且原实例不变。
ProfileUiState exA22UpdateProfileState(
  ProfileUiState current, {
  bool toggleFollow = false,
  String? newBio,
  bool clearBio = false,
}) {
  throw UnimplementedError('A22 尚未作答');
}

/// 题目编号：A23
/// 知识点：Flutter `FutureBuilder` / Riverpod `AsyncValue` 三态穷举映射
/// 题目描述：将 `UiAsyncState<List<String>>` 映射为界面渲染描述字符串：
/// - `UiLoading()` -> `'LOADING'`
/// - `UiError(message)` -> `'ERROR:$message'`
/// - `UiData(items)` 且 `items.isEmpty` -> `'EMPTY'`
/// - `UiData(items)` 且非空 -> `'DATA:${items.join(',')}'`
/// 输入输出要求：
/// - 输入：`UiAsyncState<List<String>> state`
/// - 输出：`String`
/// 参考测试用例：
/// - `exA23RenderAsyncList(const UiData<List<String>>(['a', 'b'])) == 'DATA:a,b'`
/// - `exA23RenderAsyncList(const UiData<List<String>>([])) == 'EMPTY'`
String exA23RenderAsyncList(UiAsyncState<List<String>> state) {
  throw UnimplementedError('A23 尚未作答');
}

/// 题目编号：A24
/// 知识点：Flutter `StreamBuilder` 实时累加状态流（Scan 操作）
/// 题目描述：模拟购物车金额变动流：从 `initialTotal` 开始，每当 `deltaStream` 发出一个变动值 `delta`，计算最新总额（最低钳制为 `0.0`）并向下游发射最新总额。
/// 输入输出要求：
/// - 输入：`Stream<double> deltaStream`, `{double initialTotal = 0.0}`
/// - 输出：`Stream<double>`
/// 参考测试用例：
/// - `await exA24RunningCartTotal(Stream.fromIterable([10.0, 5.0, -20.0, 8.0])).toList() == [10.0, 15.0, 0.0, 8.0]`
Stream<double> exA24RunningCartTotal(
  Stream<double> deltaStream, {
  double initialTotal = 0.0,
}) {
  throw UnimplementedError('A24 尚未作答');
}

/// 题目编号：A25
/// 知识点：Flutter 回调状态提升（State Lifting）与单向数据流
/// 题目描述：模拟父子组件单向数据流：
/// - 初始选中索引列表为 `initialSelected`（集合去重）
/// - 依次触发子组件上报的点击索引 `tappedIndices`：每次点击切换该索引的选中状态（已选则取消，未选则加入），并在每次变更后调用 `onChanged(当前升序选中列表)`
/// - 返回最终升序排列的选中索引列表。
/// 输入输出要求：
/// - 输入：`{required Set<int> initialSelected, required List<int> tappedIndices, required void Function(List<int> selected) onChanged}`
/// - 输出：`List<int>`
/// 参考测试用例：
/// - 初始 `{1}`，依次点击 `[2, 1, 3]`，回调依次收到 `[1, 2]`、`[2]`、`[2, 3]`，最终返回 `[2, 3]`。
List<int> exA25SimulateStateLifting({
  required Set<int> initialSelected,
  required List<int> tappedIndices,
  required void Function(List<int> selected) onChanged,
}) {
  throw UnimplementedError('A25 尚未作答');
}
