/// Flutter 迁移准备：Widget 命名参数、List/Map 页面数据、JSON 工厂构造与函数式集合渲染
/// （覆盖 Flutter 迁移场景 1、3、4、8、9）
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 本文件一次性打通 Flutter 日常开发中最频繁出现的 5 个基础场景：
// - 【场景 1】Widget 命名参数与 `required`：Flutter 中 95% 的 Widget 构造函数都使用
//   `const MyWidget({required this.title, this.subtitle, this.isHighlighted = false})`。
// - 【场景 3】用 `List` / `Map` 组织页面结构数据（如菜单分组、Tab 配置、筛选条件）。
// - 【场景 4】使用不可变 Model 类封装接口返回数据，告别在 UI 层满屏写 `map['price']`。
// - 【场景 8】函数式集合过滤与转换（`where` -> `map` -> `toList` / 集合 `for` 与 `if`）直接生成组件列表。
// - 【场景 9】`factory` 工厂构造函数 `fromJson` 将后端 JSON Map 转为强类型 Model。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 场景             | Java                                         | Dart / Flutter                                 |
// |------------------|----------------------------------------------|------------------------------------------------|
// | 多参数构造       | Builder 模式（`new Card.Builder().title(...)`）| 原生命名参数 + `required` + 默认值，无需 Builder |
// | 集合过滤转换     | `list.stream().filter(...).map(...).toList()`| `list.where(...).map(...).toList()` 或集合 `for`|
// | JSON 转 Model    | Jackson 反射或静态工厂 `Course.fromMap(map)` | `factory CourseModel.fromJson(Map<String, dynamic>)` |
// | 声明式 UI 拼装   | 模板引擎 / 命令式 `addView(...)`             | 集合字面量内直接写 `if (...)` / `for (...)`    |

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) `const` 命名参数构造：所有字段为 `final` 且构造函数带 `const`，Flutter 就能在 rebuild 时
//    直接复用编译期常量节点，跳过子树 Diff。
// 2) `factory Model.fromJson(Map<String, dynamic> json)`：可以在构造前做字段归一化、默认值兜底
//    或类型安全转换（如 `(json['price'] as num).toDouble()`）。
// 3) 声明式列表转换：在 Flutter 中常见 `Column(children: items.where(...).map((e) => CardWidget(...)).toList())`，
//    或更地道的集合 `for`：`[for (final item in items) if (item.published) CardWidget(...)]`。

/// 【场景 4 & 9】接口数据 Model + `factory fromJson` 工厂构造。
class CourseModel {
  const CourseModel({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.isPublished,
  });

  factory CourseModel.fromJson(Map<String, dynamic> json) {
    return CourseModel(
      id: json['id'] as String,
      title: json['title'] as String,
      category: json['category'] as String? ?? '综合',
      price: (json['price'] as num).toDouble(),
      isPublished: json['is_published'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final String category;
  final double price;
  final bool isPublished;
}

/// 【场景 1】模拟 Flutter Widget：严格使用 `const` + 命名参数 + `required` + 默认值。
class CourseCardWidget {
  const CourseCardWidget({
    required this.title,
    required this.priceLabel,
    this.badgeText,
    this.showDivider = true,
  });

  final String title;
  final String priceLabel;
  final String? badgeText;
  final bool showDivider;

  String render() {
    final badge = badgeText == null ? '' : ' [$badgeText]';
    final divider = showDivider ? '\n  --------------------------------' : '';
    return '  CourseCard(title: "$title"$badge, price: $priceLabel)$divider';
  }
}

/// 模拟页面容器 Widget，演示通过命名参数 `children` 接收子组件列表。
class CourseListPageWidget {
  const CourseListPageWidget({
    required this.headerTitle,
    required this.categorySummary,
    required this.children,
  });

  final String headerTitle;
  final Map<String, int> categorySummary;
  final List<CourseCardWidget> children;

  void buildAndPrint() {
    print('=== 页面渲染: $headerTitle ===');
    print('分类统计 (Map): $categorySummary');
    if (children.isEmpty) {
      print('  <空态提示：暂无符合条件的课程>');
      return;
    }
    for (final child in children) {
      print(child.render());
    }
  }
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

void runWidgetDataModelDemo() {
  print('=== 09_flutter_preparation / widget_data_model.dart ===');

  // 【场景 3】用 List<Map<String, dynamic>> 模拟接口返回的原始页面列表数据
  const rawApiList = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'C-01',
      'title': 'Dart 空安全与集合实战',
      'category': 'Dart',
      'price': 0,
      'is_published': true,
    },
    <String, dynamic>{
      'id': 'C-02',
      'title': 'Flutter 渲染管线深入浅出',
      'category': 'Flutter',
      'price': 99.5,
      'is_published': true,
    },
    <String, dynamic>{
      'id': 'C-03',
      'title': '草稿课程（未上架）',
      'category': 'Flutter',
      'price': 199,
      'is_published': false,
    },
    <String, dynamic>{
      'id': 'C-04',
      'title': 'Flutter 状态管理架构选型',
      'category': 'Flutter',
      'price': 129,
      'is_published': true,
    },
  ];

  // 【场景 9 & 8】factory fromJson 转换 + 函数式过滤（仅保留已上架课程）
  final publishedCourses = rawApiList
      .map(CourseModel.fromJson)
      .where((CourseModel c) => c.isPublished)
      .toList();

  // 【场景 3】构建页面顶部分类统计 Map（类似 Tab 角标计数）
  final categoryCount = <String, int>{};
  for (final course in publishedCourses) {
    categoryCount[course.category] = (categoryCount[course.category] ?? 0) + 1;
  }

  // 【场景 1 & 8】把 Model 列表函数式映射为命名参数 Widget 列表
  final cardWidgets = <CourseCardWidget>[
    for (var i = 0; i < publishedCourses.length; i++)
      CourseCardWidget(
        title: publishedCourses[i].title,
        priceLabel: publishedCourses[i].price == 0
            ? '免费'
            : '¥${publishedCourses[i].price.toStringAsFixed(2)}',
        badgeText: publishedCourses[i].price == 0 ? '限免' : null,
        showDivider: i != publishedCourses.length - 1,
      ),
  ];

  final page = CourseListPageWidget(
    headerTitle: 'Java 开发者转 Flutter 课程中心',
    categorySummary: categoryCount,
    children: cardWidgets,
  );
  page.buildAndPrint();
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 在 `build()` 中直接操作原始 `Map<String, dynamic>` 而不是 Model 类：
//    一旦后端修改字段名或类型，问题会延迟到运行时才爆炸，且毫无 IDE 自动补全。
// 2) Widget 构造函数参数过多却用位置参数：
//    类似 `MyCard('标题', '副标题', true, false, 12)` 极难阅读，Flutter 规范强制优先用命名参数。
// 3) 对 `.where(...).map(...)` 返回的惰性 `Iterable` 反复遍历：
//    每次遍历都会重新执行 `fromJson` 和过滤逻辑，需要多次使用时务必 `.toList()` 物化。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：给 `CourseModel` 新增 `double rating` 字段（JSON 缺失时默认 `5.0`），
//         用 `where` 筛选出评分 >= 4.5 且价格 <= 100 的课程并按价格升序排序。
// 练习 2：参考 `CourseCardWidget`，设计一个 `StatBadgeWidget`（命名参数：`required label`、
//         `required count`、`String prefix = '#'`），使用集合 `for` 将 `categoryCount` Map 转为徽章列表。
// 练习 3：写一个 `CourseModel.toJson()` 方法，验证 `CourseModel -> Map -> CourseModel` 往返无损。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `ListView.builder(itemCount: courses.length, itemBuilder: (context, index) => CourseCardWidget(...))`
//   就是本示例在 Flutter 里的真实形态。
// - 几乎所有 Material / Cupertino 组件（`Scaffold`、`AppBar`、`Container`、`Text`）都大量使用
//   命名参数、`required` 和 `const` 构造函数。

void main() {
  runWidgetDataModelDemo();
}
