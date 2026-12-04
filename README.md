# dart_exercise — 面向资深 Java 开发者的 Dart 基础与进阶学习项目

> 本项目专为拥有扎实 Java 工程背景（OOP、泛型、Stream API、CompletableFuture、Maven）的开发者定制，采用 **Java 知识迁移 + Dart 语法对照 + 60 个可运行模块化示例 + 85 道自动化分级练习题 + Flutter 12 大高频场景预演** 的方式，助你高效完成从 Java 思维到 Dart / Flutter 开发的平滑跃迁。

---

## 1. Dart SDK 安装与环境检查

本项目为纯 Dart Console 工程（**不依赖 Flutter SDK**），基于 Dart 3 稳定版（`pubspec.yaml` 约束 `sdk: ^3.13.0`，当前环境验证版本为 **Dart 3.14.0**），完整支持空安全（Sound Null Safety）、Records、Patterns、Sealed Classes、Extension Types 与 Dart 3.13+ 主构造函数。

### 1.1 安装 Dart SDK

- **Windows**：
  - 方式 A：如果后续计划学习 Flutter，直接安装 Flutter SDK，其 `bin` 目录自带完整的 `dart` 命令（推荐）。
  - 方式 B：通过 Chocolatey 单独安装：`choco install dart-sdk`。
- **macOS（Homebrew）**：
  ```bash
  brew tap dart-lang/dart
  brew install dart
  ```
- **Linux**：参考官方指南 [dart.dev/get-dart](https://dart.dev/get-dart)。

### 1.2 环境检查与依赖拉取

在项目根目录 `E:\flutter+dart\dart\dart_exercise` 执行：

```powershell
# 1. 检查 Dart SDK 版本（需 >= 3.13.0）
dart --version

# 2. 拉取项目依赖（等价于 Maven 的 mvn dependency:resolve）
dart pub get

# 3. 严格模式静态代码分析（等价于 javac 警告 + Checkstyle + SpotBugs）
dart analyze --fatal-infos
```

预期输出：`dart analyze --fatal-infos` 显示 `No issues found!`。

---

## 2. 最新项目目录结构总览

```text
dart_exercise/
├── README.md                              # 本学习指南（最新目录、命令、路线与验收标准）
├── pubspec.yaml                           # 工程配置与依赖声明（对标 Maven pom.xml）
├── analysis_options.yaml                  # 严格静态分析配置（strict-casts/inference/raw-types）
├── bin/
│   └── main.dart                          # 统一 CLI 启动入口（支持按模块 / 单知识点 / all / --list）
├── docs/                                  # 5 篇面向 Java 开发者的深度学习对照文档
│   ├── 00_learning_roadmap.md             # 14 天冲刺 & 3 周稳健学习路线图与里程碑
│   ├── 01_java_to_dart.md                 # Java 工程体系 -> Dart 工程思维 7 大迁移指南
│   ├── 02_dart_vs_java.md                 # 20 项 Java vs Dart 核心语法与机制深度对照（含双语代码）
│   ├── 03_common_mistakes.md              # Java 转 Dart / Flutter 最高频的 16 个真实深坑
│   └── 04_flutter_preparation.md          # 12 大 Flutter 场景：纯 Dart 模拟 <-> 真实 Flutter 代码
├── lib/                                   # 9 大知识模块（60 个核心知识点）+ 85 道分级练习题
│   ├── 01_basic/                          # 7 节：variables, data_types, operators, null_safety, type_conversion, strings, control_flow
│   ├── 02_functions/                      # 6 节：function_basic, optional_parameters, named_parameters, arrow_functions, closures, higher_order_functions
│   ├── 03_collections/                    # 6 节：list, set, map, collection_methods, collection_if_for, spread_operator
│   ├── 04_oop/                            # 10 节：classes, constructors, inheritance, abstract_class, interfaces, mixins, factory_constructor, getters_setters, enums, extension_methods
│   ├── 05_advanced/                       # 8 节：generics, records, patterns, sealed_class, typedef, cascade_operator, exception_handling, isolates
│   ├── 06_async/                          # 8 节：future_basic, async_await, future_chaining, future_error, future_wait, stream_basic, stream_controller, stream_transform
│   ├── 07_language_features/              # 5 节（+2 辅助库）：library, import_export, annotations, callable_class, extension_type
│   ├── 08_practical/                      # 5 节：json_serialization, model_conversion, http_simulation, repository_pattern, unit_test_demo
│   ├── 09_flutter_preparation/            # 5 节（覆盖 12 大场景）：widget_data_model, future_data_loading, stream_data_loading, state_immutability, callback_practice
│   └── exercises/                         # 85 道分级练习系统（题解分离，支持 dart test 自动判题）
│       ├── exercise_models.dart           # 练习公共不可变实体、枚举与密封类
│       ├── beginner/                      # 初级 30 题：beginner_part1~3.dart（B01 ~ B30）
│       ├── intermediate/                  # 中级 30 题：intermediate_part1~3.dart（I01 ~ I30）
│       ├── advanced/                      # 高级 25 题：advanced_part1~3.dart（A01 ~ A25）
│       └── solutions/                     # 独立参考答案 + 中文解析 + Java 对照（beginner / intermediate / advanced）
└── test/
    └── dart_exercise_test.dart            # 自动化测试套件（覆盖全部 85 题 + 核心模块冒烟验证）
```

> **每节统一教学结构**：`lib/01_basic/` 至 `lib/09_flutter_preparation/` 下的全部 60 个核心文件，均严格包含 7 个中文小节：**① 知识点说明 → ② Java 对照 → ③ 重点语法讲解 → ④ 完整运行示例 → ⑤ 容易犯错的地方 → ⑥ 至少 3 道动手练习（不含答案）→ ⑦ Flutter 应用场景**。

---

## 3. 项目统一入口运行方式

统一入口位于 `bin/main.dart`，支持运行整个模块、模块内的单个知识点或全量运行：

```powershell
# 查看帮助说明
dart run bin/main.dart --help

# 查看全部 9 大模块与 60 个知识点清单
dart run bin/main.dart --list

# 按模块运行（依次执行该模块下全部知识点示例）
dart run bin/main.dart basic         # 01_basic：基础语法与空安全（7 节）
dart run bin/main.dart functions     # 02_functions：函数、参数与闭包（6 节）
dart run bin/main.dart collections   # 03_collections：集合与 UI 语法糖（6 节）
dart run bin/main.dart oop           # 04_oop：面向对象、Mixin 与扩展（10 节）
dart run bin/main.dart advanced      # 05_advanced：真泛型、Dart 3 特性与 Isolate（8 节）
dart run bin/main.dart async         # 06_async：Future 与 Stream 异步编程（8 节）
dart run bin/main.dart features      # 07_language_features：库、注解与前沿特性（5 节）
dart run bin/main.dart practical     # 08_practical：JSON、HTTP 拦截器与仓储模式（5 节）
dart run bin/main.dart flutter       # 09_flutter_preparation：Flutter 12 大迁移场景（5 节）

# 运行指定模块下的单个知识点（模块名 + 文件名）
dart run bin/main.dart basic variables
dart run bin/main.dart basic null_safety
dart run bin/main.dart oop mixins
dart run bin/main.dart advanced isolates
dart run bin/main.dart async future_wait
dart run bin/main.dart flutter future_data_loading

# 查看 85 道分级练习题刷题指南
dart run bin/main.dart exercises

# 一键顺序运行全部 9 大模块（60 个知识点）
dart run bin/main.dart all
```

---

## 4. 如何直接运行单个知识点文件

60 个知识点文件末尾均自带独立的 `main()` 入口，既可以用 `dart run` 直接执行，也可以在 IDE（IntelliJ IDEA / Android Studio / VS Code）中点击 `main()` 左侧的绿色运行图标单步调试：

```powershell
# 基础与空安全
dart run lib/01_basic/variables.dart
dart run lib/01_basic/null_safety.dart

# 函数与集合 UI 语法糖
dart run lib/02_functions/named_parameters.dart
dart run lib/03_collections/collection_if_for.dart

# 面向对象与 Mixin
dart run lib/04_oop/constructors.dart
dart run lib/04_oop/mixins.dart

# 高级语法、异步与语言特性
dart run lib/05_advanced/generics.dart
dart run lib/05_advanced/sealed_class.dart
dart run lib/05_advanced/isolates.dart
dart run lib/06_async/future_basic.dart
dart run lib/06_async/stream_transform.dart
dart run lib/07_language_features/extension_type.dart

# 工程实战与 Flutter 预备
dart run lib/08_practical/repository_pattern.dart
dart run lib/09_flutter_preparation/widget_data_model.dart
dart run lib/09_flutter_preparation/future_data_loading.dart
```

---

## 5. 如何运行全部测试与 85 道分级练习题校验

所有 85 道题目的题目骨架在 `lib/exercises/{beginner,intermediate,advanced}/`（**不暴露答案**），独立答案与 Java 解析在 `lib/exercises/solutions/`，自动化断言统一在 `test/dart_exercise_test.dart`。

### 5.1 默认模式运行测试（开箱全绿 + 自动检测你的手写实现）

```powershell
# 运行全部 84 组自动化测试（完整覆盖 B01~B30、I01~I30、A01~A25 共 85 题 + 模块冒烟）
dart test

# 以展开格式打印每一道题的测试名称
dart test --reporter expanded
```

**智能校验机制**：
- 你尚未作答的题目（函数体仍为 `throw UnimplementedError(...)`）会自动回退校验 `lib/exercises/solutions/` 中的参考答案；
- 一旦你在 `beginner/`、`intermediate/` 或 `advanced/` 中删掉 `UnimplementedError` 并写下自己的实现，`dart test` 会**立刻优先校验你的手写代码**！

### 5.2 严格刷题模式（`-DSTRICT_PRACTICE=true`）

只想检验自己亲手写过的题目进度（未作答的一律标红）：

```powershell
# 全部 85 题严格模式校验
dart test -DSTRICT_PRACTICE=true

# 仅校验指定分组或单题（例如只跑 B01 或整个 Beginner 分组）
dart test -DSTRICT_PRACTICE=true -N "B01"
dart test -DSTRICT_PRACTICE=true -N "Beginner"
dart test -DSTRICT_PRACTICE=true -N "Intermediate"
dart test -DSTRICT_PRACTICE=true -N "Advanced"
```

---

## 6. 学习顺序与预计学习时间表

按每天投入 **1.5 ~ 2 小时** 估算，约 **14 天（两周冲刺）** 或 **21 天（三周稳健消化）**：

| 顺序 | 模块 / 文档 | 文件数 | 核心主题 | Java 对应概念 | 预计耗时 | 运行命令 |
| :---: | :--- | :---: | :--- | :--- | :---: | :--- |
| 0 | `docs/00~01` | 2 篇 | 学习路线与工程思维迁移 | Maven / JVM / Spring / Lombok | 0.5 天 | 阅读文档 |
| 1 | `lib/01_basic/` | 7 节 | `var/final/const/late`、空安全、类型系统 | 变量、`final`、`Optional` | 1.5 天 | `dart run bin/main.dart basic` |
| 2 | `lib/02_functions/` | 6 节 | 命名/可选参数、箭头函数、闭包、高阶函数 | 方法重载、Builder、Lambda | 1 天 | `dart run bin/main.dart functions` |
| 3 | `lib/03_collections/` | 6 节 | 字面量、惰性集合方法、集合 `if/for`、`...` | `List/Set/Map`、Stream API | 1.5 天 | `dart run bin/main.dart collections` |
| 4 | `lib/04_oop/` | 10 节 | 构造器、隐式接口、`mixin`、`factory`、枚举、扩展 | 多构造器、默认方法、工具类 | 2.5 天 | `dart run bin/main.dart oop` |
| 5 | `lib/05_advanced/` | 8 节 | 真泛型、`Record`、`Pattern`、`sealed`、级联、`Isolate` | 泛型擦除、Java 21 模式匹配、Thread | 2 天 | `dart run bin/main.dart advanced` |
| 6 | `lib/06_async/` | 8 节 | Event Loop、`Future`、`async/await`、`Stream` 转换 | `CompletableFuture`、Reactor `Flux` | 2.5 天 | `dart run bin/main.dart async` |
| 7 | `lib/07_language_features/` | 5 节 | Library、`show/hide/export`、注解、Callable、`extension type` | package、APT/MapStruct、包装类 | 1 天 | `dart run bin/main.dart features` |
| 8 | `lib/08_practical/` | 5 节 | JSON 编解码、分层转换、HTTP 拦截器、缓存仓储、单测 | Jackson、OkHttp、Spring Data、JUnit | 1.5 天 | `dart run bin/main.dart practical` |
| 9 | `lib/09_flutter_preparation/` | 5 节 | 12 个 Flutter 高频范式纯 Dart 模拟 | 命令式 UI -> 声明式组件树 | 1.5 天 | `dart run bin/main.dart flutter` |
| 10 | `lib/exercises/` + `docs/02~04` | 85 题 + 3 篇 | 分级刷题验收 + 20 项对比复盘 + 避坑 | 综合编码与架构复盘 | 2~3 天 | `dart test -DSTRICT_PRACTICE=true` |

详细每日计划见 [docs/00_learning_roadmap.md](docs/00_learning_roadmap.md)。

---

## 7. 如何判断自己是否掌握（各阶段自检 Checklist）

### 阶段一：基础语法、函数与集合（模块 01 ~ 03 + B01 ~ B30）
- [ ] 能准确区分 `final` 与 `const`（理解 `final list` 内容仍可变，以及 `const` 对象的内存复用机制）。
- [ ] 熟练运用 `?`、`??`、`??=`、`?.` 与局部拷贝变量触发空安全类型提升，不滥用 `!` 和 `late`。
- [ ] 习惯用 `{required ..., default}` 命名参数替代 Java 重载，熟练在列表字面量中嵌套 `if`、`for`、`...` 与 `?item`。
- [ ] 初级练习 **B01 ~ B30** 在 `-DSTRICT_PRACTICE=true` 下全部通过。

### 阶段二：面向对象、真泛型与 Dart 3（模块 04 ~ 05 + I01 ~ I27）
- [ ] 熟练编写命名构造、初始化列表、`const` 构造、`factory` 构造与增强枚举。
- [ ] 理解 Dart 隐式接口机制与 `mixin`（可带状态字段 + `on` 约束 + 线性化顺序），清楚其与 Java 接口默认方法的本质区别。
- [ ] 理解 Dart 运行时真泛型（无擦除）与集合默认协变的运行期检查特性。
- [ ] 能结合 `Record`、`Pattern`、`sealed class` 与穷尽 `switch` 表达式写出无 `default` 漏洞的状态机。

### 阶段三：异步并发与语言特性（模块 06 ~ 07 + I28 ~ I30 + A01 ~ A10）
- [ ] 能准确预测同步代码、Microtask 队列与 Event 队列的调度先后，熟练使用 `Future.wait`、超时降级与有界重试。
- [ ] 清楚单订阅 `Stream` 与广播 `Stream` 的差异，养成释放 `StreamSubscription` 与关闭 `StreamController` 的习惯。
- [ ] 理解 `Isolate` 内存隔离 Actor 模型，会用 `Isolate.run()` 将重 CPU 任务移出主事件循环。

### 阶段四：工程实战与 Flutter 就绪（模块 08 ~ 09 + A11 ~ A25）
- [ ] 能独立手写安全的 JSON `fromJson` / `toJson`、不可变实体 `copyWith`、拦截器链与泛型仓储层。
- [ ] 中高级练习 **I01 ~ I30、A01 ~ A25** 全部通过，且 `dart analyze --fatal-infos` 保持 0 警告。
- [ ] 通透理解 `lib/09_flutter_preparation/` 覆盖的 12 个 Flutter 迁移场景，准备好直接编写真实 Flutter Widget。

---

## 8. 从 Dart 学习到 Flutter 开发的建议衔接路径

完成本项目后，建议按以下 4 步无缝切入你的 Flutter 项目（如 `flutter_learn_demo`）：

1. **第 1 周：声明式 UI 与布局约束**
   - 直接复用本项目的命名参数、`const` 构造、集合 `if/for/...` 语法。
   - 重点攻克：`StatelessWidget` / `StatefulWidget`、`Row/Column/Stack/Expanded/ListView.builder`、约束传递法则（Constraints go down, Sizes go up）。
2. **第 2 周：异步界面与网络数据层**
   - 直接复用本项目的 `Future`、`Stream`、`fromJson` 与 `sealed class` 状态机。
   - 重点攻克：`FutureBuilder`、`StreamBuilder`、`dio` 拦截器与 `json_serializable` / `freezed` 编译期代码生成。
3. **第 3 周：状态管理与分层架构**
   - 直接复用本项目的不可变状态 `copyWith`、`ChangeNotifier` 观察者模式与真泛型查找。
   - 重点攻克：`ValueNotifier` / `ChangeNotifier` -> `Riverpod` 或 `Bloc`（强事件流架构，最贴合 Java 后端思维）。
4. **第 4 周：路由导航与测试工程化**
   - 重点攻克：`Navigator` -> `go_router` 声明式路由、`WidgetTester` 无头组件测试（类比 Spring `MockMvc`）与 Flutter DevTools 性能排查。

> **推荐阅读顺序**：[docs/00_learning_roadmap.md](docs/00_learning_roadmap.md) → [docs/01_java_to_dart.md](docs/01_java_to_dart.md) → 按模块跑源码并随查 [docs/02_dart_vs_java.md](docs/02_dart_vs_java.md) 与 [docs/03_common_mistakes.md](docs/03_common_mistakes.md) → 最后用 [docs/04_flutter_preparation.md](docs/04_flutter_preparation.md) 平滑进入 Flutter 开发。
