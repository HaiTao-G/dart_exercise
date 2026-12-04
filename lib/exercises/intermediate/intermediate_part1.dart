/// 中级练习 Part 1（I01 ~ I10）：List/Set/Map、集合高阶方法、Collection-if/for 与展开运算符。
///
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

import '../exercise_models.dart';

/// 题目编号：I01
/// 知识点：Collection-if 与展开运算符 `...` / `...?`
/// 题目描述：构建菜单项列表：始终以 `'Home'` 开头，若 `extraItems` 非空则展开其所有元素，若 `isAdmin` 为 `true` 追加 `'AdminPanel'`，最后以 `'Logout'` 结尾。
/// 输入输出要求：
/// - 输入：`{required bool isAdmin, List<String>? extraItems}`
/// - 输出：`List<String>`
/// 参考测试用例：
/// - `exI01BuildMenu(isAdmin: true, extraItems: ['Orders']) == ['Home', 'Orders', 'AdminPanel', 'Logout']`
/// - `exI01BuildMenu(isAdmin: false) == ['Home', 'Logout']`
List<String> exI01BuildMenu({required bool isAdmin, List<String>? extraItems}) {
  throw UnimplementedError('I01 尚未作答');
}

/// 题目编号：I02
/// 知识点：Collection-for 与列表转换
/// 题目描述：使用 Collection-for 将整数列表中的每个偶数乘以 10 转为字符串（如 `2` -> `'20'`），奇数忽略。
/// 输入输出要求：
/// - 输入：`List<int> numbers`
/// - 输出：`List<String>`
/// 参考测试用例：
/// - `exI02EvenTimesTenStrings([1, 2, 3, 4]) == ['20', '40']`
List<String> exI02EvenTimesTenStrings(List<int> numbers) {
  throw UnimplementedError('I02 尚未作答');
}

/// 题目编号：I03
/// 知识点：`Set` 集合运算（交集、差集、去重保序）
/// 题目描述：找出列表 `a` 中存在但列表 `b` 中不存在的元素，保持它们在 `a` 中首次出现的顺序并去重。
/// 输入输出要求：
/// - 输入：`List<String> a`, `List<String> b`
/// - 输出：`List<String>`
/// 参考测试用例：
/// - `exI03UniqueDiff(['a', 'b', 'a', 'c'], ['b']) == ['a', 'c']`
List<String> exI03UniqueDiff(List<String> a, List<String> b) {
  throw UnimplementedError('I03 尚未作答');
}

/// 题目编号：I04
/// 知识点：`Map` 词频统计与 `update`
/// 题目描述：统计字符串列表中每个单词（统一转小写并去除首尾空白，忽略空串）出现的次数。
/// 输入输出要求：
/// - 输入：`List<String> words`
/// - 输出：`Map<String, int>`
/// 参考测试用例：
/// - `exI04WordFrequency(['Dart', 'dart ', '', 'Java']) == {'dart': 2, 'java': 1}`
Map<String, int> exI04WordFrequency(List<String> words) {
  throw UnimplementedError('I04 尚未作答');
}

/// 题目编号：I05
/// 知识点：`where` / `map` / `toList` 链式管道
/// 题目描述：从商品列表中筛选出有库存（`inStock == true`）且价格不超过 `maxPrice` 的商品，按价格从低到高排序（同价按 `name` 字典序），返回它们的 `name` 列表。
/// 输入输出要求：
/// - 输入：`List<Product> products`, `double maxPrice`
/// - 输出：`List<String>`
/// 参考测试用例：
/// - 筛选有库存且价格 `<= maxPrice` 的商品名并排序返回。
List<String> exI05FilterAndSortProductNames(
  List<Product> products,
  double maxPrice,
) {
  throw UnimplementedError('I05 尚未作答');
}

/// 题目编号：I06
/// 知识点：`fold` 聚合计算
/// 题目描述：使用 `fold` 计算商品列表中所有有库存商品的总价；若列表为空或均无库存，返回 `0.0`。
/// 输入输出要求：
/// - 输入：`List<Product> products`
/// - 输出：`double`
/// 参考测试用例：
/// - `exI06TotalInStockPrice([Product(id: '1', name: 'A', price: 10.5, category: 'c')]) == 10.5`
double exI06TotalInStockPrice(List<Product> products) {
  throw UnimplementedError('I06 尚未作答');
}

/// 题目编号：I07
/// 知识点：分组归类（`putIfAbsent`）
/// 题目描述：将商品列表按 `category` 分组，每个分类对应其商品名称列表（保持原出现顺序）。
/// 输入输出要求：
/// - 输入：`List<Product> products`
/// - 输出：`Map<String, List<String>>`
/// 参考测试用例：
/// - 同分类商品的 `name` 聚合到同一列表下。
Map<String, List<String>> exI07GroupProductNamesByCategory(
  List<Product> products,
) {
  throw UnimplementedError('I07 尚未作答');
}

/// 题目编号：I08
/// 知识点：`expand` 扁平化（对标 Java `flatMap`）
/// 题目描述：将二维整数列表扁平化为一维列表，去除重复值后按升序返回。
/// 输入输出要求：
/// - 输入：`List<List<int>> matrix`
/// - 输出：`List<int>`
/// 参考测试用例：
/// - `exI08FlattenUniqueSorted([[3, 1], [2, 1], []]) == [1, 2, 3]`
List<int> exI08FlattenUniqueSorted(List<List<int>> matrix) {
  throw UnimplementedError('I08 尚未作答');
}

/// 题目编号：I09
/// 知识点：`Map` 展开合并 `{...base, ...override}`
/// 题目描述：合并两个配置 Map：`override` 中的键值覆盖 `base` 中的同名键，且最终移除值为空字符串 `''` 的条目（不修改原 Map）。
/// 输入输出要求：
/// - 输入：`Map<String, String> base`, `Map<String, String> override`
/// - 输出：`Map<String, String>`
/// 参考测试用例：
/// - `exI09MergeConfig({'a': '1', 'b': '2'}, {'b': '', 'c': '3'}) == {'a': '1', 'c': '3'}`
Map<String, String> exI09MergeConfig(
  Map<String, String> base,
  Map<String, String> override,
) {
  throw UnimplementedError('I09 尚未作答');
}

/// 题目编号：I10
/// 知识点：`any`、`every` 与 `firstWhere`
/// 题目描述：检查商品列表中是否全部有库存（`allInStock`）、是否存在价格 `>= 100` 的高价商品（`hasExpensive`），返回 Map `{'allInStock': bool, 'hasExpensive': bool}`。
/// 输入输出要求：
/// - 输入：`List<Product> products`
/// - 输出：`Map<String, bool>`
/// 参考测试用例：
/// - 空列表时 `every` 为 `true`，`any` 为 `false`。
Map<String, bool> exI10CheckInventoryFlags(List<Product> products) {
  throw UnimplementedError('I10 尚未作答');
}
