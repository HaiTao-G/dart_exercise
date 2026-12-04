// ============================================================================
// 04_oop / 04. 抽象类与类修饰符（Abstract Classes & Class Modifiers）
// ============================================================================
//
// 【1. 知识点说明】
// 抽象类（`abstract class`）不能被直接实例化，用于定义公共骨架、共享状态/实现以及要求子类必须
// 实现的抽象方法——这正是设计模式中“模板方法模式（Template Method Pattern）”的理想载体。
//
// 从 Dart 3.0 开始，Dart 引入了完整的**类修饰符（Class Modifiers）**体系，精准控制跨库的继承与实现权限：
// - `abstract class`：不能实例化；允许外部 `extends` 或 `implements`。
// - `abstract interface class`：等价于 Java 的 `interface`！不能实例化，且跨库只能 `implements` 不能 `extends`。
// - `base class`：跨库只能 `extends`（强制继承实现与不变式），不能 `implements`；子类也必须标为 `base`/`final`/`sealed`。
// - `final class`：跨库既不能 `extends` 也不能 `implements`（类似 Java `final class`）。
// - `sealed class`：跨库不可继承/实现，且编译期穷尽所有直接子类，配合 `switch` 实现穷尽性检查（类似 Java 17 `sealed class`）。
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法：
// ```java
// // 1. 抽象类 + 模板方法
// public abstract class DataExporter {
//     public final String export() { // 模板方法
//         String raw = fetchData();
//         return format(raw);
//     }
//     protected abstract String fetchData();
//     protected abstract String format(String raw);
// }
//
// // 2. 纯接口
// public interface HealthCheckable {
//     boolean isHealthy();
// }
// ```
//
// Dart 写法：
// ```dart
// // 1. 抽象类 + 模板方法（Dart 没有 final method 关键字，靠约定或 base class 控制）
// abstract class DataExporter {
//   String export() {
//     final String raw = fetchData();
//     return format(raw);
//   }
//   String fetchData(); // 无方法体即抽象方法，不需要写 abstract 关键字！
//   String format(String raw);
// }
//
// // 2. Dart 3.0+ 纯接口（最接近 Java interface）
// abstract interface class HealthCheckable {
//   bool isHealthy();
// }
// ```
//
// 底层差异分析：
// - 方法级无 `abstract` 关键字：Java 的抽象方法必须写 `abstract void foo();`；
//   Dart 只要在 `abstract class` 中省略方法体（直接以 `;` 结尾），该方法就自动成为抽象方法。
// - 脆弱基类问题（Fragile Base Class Problem）：
//   在 Dart 2 时代，任何类都能被任意 `extends` 或 `implements`，导致库作者给基类加一个私有方法或
//   新方法时，很容易破坏下游 `implements` 了该类的代码。Dart 3.0 引入 `base` / `interface` / `final`
//   修饰符，从语言层面划清“仅用于继承”和“仅用于契约实现”的边界。
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. `abstract class`：
//    - 可以包含实例字段、构造函数（供子类 `super(...)` 调用）、具体方法和抽象方法。
//    - 可以有 `factory` 构造函数（用于根据条件返回某个具体子类实例，见第 7 课）。
// 2. `abstract interface class`：
//    - 定义纯粹的行为契约，不能被实例化，在库外只能 `implements` 不能 `extends`。
// 3. `base class`：
//    - 保证父类的私有成员、构造函数和不变量一定会被子类继承执行。
//    - 注意：继承 `base class` 的子类必须显式标注 `base`、`final` 或 `sealed` 之一。
// 4. 模板方法模式（Template Method）：
//    - 父类定义算法骨架（如 `execute()`：校验 -> 拉取 -> 转换 -> 落盘），
//      子类只需覆写可变步骤（抽象方法或钩子方法）。
// ============================================================================

/// 1. `abstract interface class`：最接近 Java `interface` 的纯契约定义
abstract interface class ReportFormatter {
  String get formatName;
  String format(Map<String, Object?> payload);
}

/// 2. `abstract class`：模板方法模式（Template Method）
abstract class PipelineJob {
  final String jobName;

  const PipelineJob(this.jobName);

  /// 模板方法：定义不可变的固定执行骨架
  String run() {
    print('  [$jobName] 1. 启动前置检查...');
    if (!validate()) {
      return '[$jobName] 校验未通过，任务中止';
    }
    print('  [$jobName] 2. 拉取原始数据...');
    final Map<String, Object?> data = extract();
    print('  [$jobName] 3. 格式化输出...');
    final String output = transform(data);
    onCompleted(output);
    return output;
  }

  /// 钩子方法（Hook）：提供默认实现，子类可按需覆写
  bool validate() => true;

  /// 抽象方法：子类必须实现（注意：无方法体且不写 abstract 关键字）
  Map<String, Object?> extract();
  String transform(Map<String, Object?> data);

  /// 钩子方法：完成回调
  void onCompleted(String output) {}
}

/// 具体子类：实现模板方法 + 实现纯接口
class JsonMetricsJob extends PipelineJob implements ReportFormatter {
  final int activeUsers;

  const JsonMetricsJob({required this.activeUsers}) : super('MetricsJob');

  @override
  String get formatName => 'JSON';

  @override
  bool validate() => activeUsers >= 0;

  @override
  Map<String, Object?> extract() => <String, Object?>{
    'service': 'auth-gateway',
    'activeUsers': activeUsers,
    'healthy': true,
  };

  @override
  String transform(Map<String, Object?> data) => format(data);

  @override
  String format(Map<String, Object?> payload) {
    final String entries = payload.entries
        .map((MapEntry<String, Object?> e) => '"${e.key}": "${e.value}"')
        .join(', ');
    return '{$entries}';
  }

  @override
  void onCompleted(String output) {
    print('  [$jobName] 4. 完成回调 ($formatName): $output');
  }
}

/// 3. `base class`：强制跨库只能继承（extends）而不能破坏其内部不变量去 implements
abstract base class BaseRepository<T> {
  final String tableName;
  int _queryCount = 0;

  BaseRepository(this.tableName);

  int get queryCount => _queryCount;

  /// 基类统一维护审计计数，子类只能继承复用
  T? findById(String id) {
    _queryCount++;
    return doFindById(id);
  }

  T? doFindById(String id);
}

/// 继承 `base class` 的子类必须标注 `base`、`final` 或 `sealed`
final class UserRepository extends BaseRepository<String> {
  final Map<String, String> _storage;

  UserRepository(this._storage) : super('users');

  @override
  String? doFindById(String id) => _storage[id];
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runAbstractClassDemo() {
  print('=== 04. 抽象类与类修饰符（Abstract Classes & Modifiers）===');

  // 1. 运行模板方法模式
  const PipelineJob job = JsonMetricsJob(activeUsers: 1280);
  final String result = job.run();
  print('任务最终返回值: $result');

  // 2. 通过 abstract interface class 引用
  final ReportFormatter formatter = job as ReportFormatter;
  print('格式化器名称: ${formatter.formatName}');

  // 3. 运行 base class 继承体系
  final UserRepository repo = UserRepository(<String, String>{
    'u1': 'Alice',
    'u2': 'Bob',
  });
  print('查询 u1 -> ${repo.findById('u1')}');
  print('查询 u9 -> ${repo.findById('u9')}');
  print('基类统一统计表 [${repo.tableName}] 查询次数: ${repo.queryCount}');
}

void main() => runAbstractClassDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 给抽象方法加上 `abstract` 关键字：
//    写成 `abstract void execute();` 在 Dart 中是语法错误！只需省略方法体写成 `void execute();`。
// 2. 忘记给 `base class` 的子类加修饰符：
//    `class SubRepo extends BaseRepository<String>` 会报错，因为 Dart 规定 `base` 的子类
//    必须显式声明为 `base`、`final` 或 `sealed`，防止通过孙子类绕过 `base` 的保护。
// 3. 混淆 `interface class` 和 `abstract interface class`：
//    - `interface class` 允许在库内被实例化（因为不是 abstract），跨库只能 `implements`；
//    - 想要 Java 那种“既不能实例化、又只能 implements 的纯接口”，务必写 `abstract interface class`。
// 4. 在同文件内测试类修饰符限制：
//    `base`、`interface`、`final` 的继承/实现限制主要针对**跨库（其他 .dart 文件）**生效，
//    在同一库内部仍允许灵活组合。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 新增一个 `CsvMetricsJob` 继承自 `PipelineJob`，实现 `extract()` 和 `transform()`，
//    将数据输出为 `key,value` 多行 CSV 文本。
// 2. [理解题] 如果你在开发一个供全公司使用的 Dart SDK，有一个核心认证类 `AuthClient` 内部依赖
//    私有字段 `_token` 维护生命周期。你应该把它声明为 `class`、`base class` 还是 `abstract interface class`？
//    为什么？
// 3. [实战题] 使用 Dart 3 的 `sealed class` 定义网络请求结果 `ApiResult<T>`，包含两个子类
//    `ApiSuccess<T>(final T data)` 和 `ApiFailure<T>(final String message)`，并编写一个函数
//    用 `switch` 表达式穷尽处理所有分支（不写 `default`）。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - `StatelessWidget`、`StatefulWidget`、`RenderObject`、`CustomPainter` 都是典型的 `abstract class`，
//   通过模板方法模式由框架控制构建/布局/绘制流程，开发者只需覆写 `build()` 或 `paint()`。
// - 在 Flutter Clean Architecture（领域层与数据层解耦）中，通常用 `abstract interface class`
//   定义 Repository 契约（如 `abstract interface class AuthRepository`），禁止外部误用 `extends`。
// ============================================================================
