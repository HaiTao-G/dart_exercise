# Java 工程思维到 Dart 工程思维的平滑迁移指南

> 学一门新语言最耗时的往往不是语法本身，而是**用旧语言的工程惯性去写新语言**。本文从构建工具、运行时、并发架构、依赖注入、样板代码与测试体系 6 大工程维度，帮你一次性完成思维切换。

---

## 1. 项目与依赖管理：Maven / Gradle -> `pubspec.yaml`

在 Java 生态中，你可能习惯了 Maven 的 `pom.xml` 或 Gradle 的 `build.gradle`。Dart 将包管理、依赖解析、脚本工具全部收拢进官方统一的 `dart pub` 工具链中。

| 工程概念 | Java (Maven / Gradle) | Dart (`dart pub`) |
| :--- | :--- | :--- |
| 项目清单文件 | `pom.xml` / `build.gradle.kts` | `pubspec.yaml` |
| 依赖版本锁文件 | 需插件或 `gradle.lockfile` | 原生 `pubspec.lock`（应用项目建议提交 Git，纯库项目一般不提交） |
| 生产依赖 | `<dependencies>` / `implementation` | `dependencies:` |
| 测试/开发依赖 | `<scope>test</scope>` / `testImplementation` | `dev_dependencies:` |
| 拉取依赖 | `mvn dependency:resolve` | `dart pub get` |
| 升级依赖 | `mvn versions:use-latest-versions` | `dart pub upgrade` |
| 中央仓库 | Maven Central | [pub.dev](https://pub.dev) |
| 代码规范检查 | Checkstyle / SpotBugs / SonarLint | 内置 `dart analyze` + `analysis_options.yaml` |
| 代码格式化 | Spotless / google-java-format | 内置 `dart format .`（全社区统一格式，零争论） |

**思维切换要点**：
- Dart 使用语义化版本约束 `^3.13.0`（等价于 `>=3.13.0 <4.0.0`），避免破坏性主版本升级。
- 不需要配置复杂的 Maven Lifecycle 插件，格式化（`dart format`）、静态分析（`dart analyze`）、测试（`dart test`）、原生编译（`dart compile exe`）全部是 SDK 一等公民命令。

---

## 2. 运行时与编译模型：JDK / JVM -> Dart SDK (JIT + AOT)

Java 的经典优势是“一次编写，到处运行（字节码 + JVM JIT）”。Dart 为客户端与跨平台场景量身定制了**双引擎编译模型**：

| 维度 | Java (JVM) | Dart SDK |
| :--- | :--- | :--- |
| 开发阶段 | 改代码 -> 重新编译 -> 重启 JVM（或有限热替换） | **Dart VM JIT**：毫秒级增量编译，支撑 Flutter 亚秒级 **Stateful Hot Reload** |
| 发布阶段 | JAR / WAR 运行在 JVM 上（或 GraalVM Native） | **AOT 原生编译**：直接编译为 ARM/x64 机器码（移动端/桌面端）或 JS/Wasm（Web 端） |
| 启动速度 | JVM 冷启动较慢，需预热 | AOT 启动极快（几十毫秒级），无预热抖动，适合 60fps/120fps UI 渲染 |
| 垃圾回收 | 分代 GC（G1 / ZGC / Shenandoah） | 分代 GC，专为短生命周期 UI 对象（如每帧重建的 Widget）做了极致的年轻代无锁分配优化 |
| 反射机制 | 运行时强反射（`java.lang.reflect`、动态代理） | **生产构建（Flutter/AOT）禁用运行时反射**，改用编译期代码生成（`build_runner`）以支持极致 Tree-shaking |

**思维切换要点**：
- **放下“运行时反射万能论”**：在 Java 中 Spring/Jackson/Hibernate 大量依赖运行时反射；在 Dart/Flutter 中为了把安装包体积裁剪到最小（Tree-shaking），序列化、依赖注入、路由表等通常采用**显式代码**或**编译期代码生成**（如 `json_serializable`、`freezed`、`riverpod_generator`）。

---

## 3. 并发模型变革：JVM 多线程共享内存 -> Event Loop + Isolate

这是 Java 工程师转 Dart 时**最核心、也最容易产生惯性误区**的一环。

```text
Java 并发模型：
  Thread A ──┐
             ├──> 共享堆内存（Heap） ──> 需要 synchronized / Lock / volatile / Atomic
  Thread B ──┘

Dart 并发模型：
  Main Isolate [独立堆 + 单线程 Event Loop (Microtask Queue -> Event Queue)]
        ▲
        │  仅通过消息传递（SendPort / ReceivePort，不可变或拷贝/转移对象）
        ▼
  Worker Isolate [独立堆 + 独立 Event Loop]
```

### 为什么 Dart 选择单线程 Event Loop + Isolate？
1. **UI 渲染天然厌恶锁竞争**：在客户端开发中，多线程直接操作 UI 树是灾难之源。Dart 主 Isolate 单线程运行，**天然免锁、无死锁、无竞态条件**，配合非阻塞异步 I/O（`Future`/`Stream`）轻松处理网络请求、磁盘读写与定时器。
2. **CPU 密集型任务如何不卡 UI？** 当需要解析超大 JSON、图片编解码、加密压缩时，使用 `Isolate.run(() => heavyWork())` 启动独立 Worker Isolate，在多核 CPU 上真正并行执行，算完把结果发回主 Isolate。

**对照记忆**：
- Java `CompletableFuture` / 非阻塞 I/O -> Dart `Future` + `async/await`（在同一个 Isolate 协作式调度）
- Java `ExecutorService` 线程池跑 CPU 重计算 -> Dart `Isolate.run()` / 长驻 Isolate Pool

---

## 4. 依赖注入与架构：Spring IoC -> 构造注入与真泛型查找

在 Java 后端，你可能习惯了 `@Service` + `@Autowired` 让 Spring 容器扫描类路径自动装配。在 Dart/Flutter 中，没有运行时类路径扫描，但架构反而更透明、更易测试：

### 4.1 构造函数注入（推荐首选，零黑魔法）

```dart
// 抽象接口（在 Dart 中 abstract interface class 明确表达纯接口契约）
abstract interface class UserRepository {
  Future<String> fetchUserName(String userId);
}

// 业务服务：通过构造函数显式声明依赖，天然不可变且极易单测 Mock
class UserService {
  final UserRepository _repository;

  const UserService(this._repository);

  Future<String> getGreeting(String userId) async {
    final name = await _repository.fetchUserName(userId);
    return 'Hello, $name';
  }
}
```

### 4.2 基于“真泛型”的轻量级 Service Locator

Java 因为泛型擦除，Spring 容器往往需要传 `UserService.class`；而 Dart 的泛型参数在运行时**完整保留（Reified Generics）**，因此像 `get_it`、`Provider`、`Riverpod` 可以直接以类型 `T` 作为 Key：

```dart
// 极简 Service Locator 原理演示（利用 Dart 真泛型，无需传 .class）
class ServiceLocator {
  final Map<Type, Object> _registry = {};

  void registerSingleton<T extends Object>(T instance) {
    _registry[T] = instance;
  }

  T get<T extends Object>() {
    final instance = _registry[T];
    if (instance == null) {
      throw StateError('Service of type $T is not registered.');
    }
    return instance as T;
  }
}
```

---

## 5. 告别样板代码：Lombok -> 命名参数、初始化语法与 `copyWith`

Java 开发者高度依赖 Lombok（`@Data`、`@Builder`、`@AllArgsConstructor`、`@With`）来消除冗长的 POJO 样板代码。在 Dart 中，语言层面已经解决了一大半痛点：

| Lombok 注解 | Dart 原生替代方案 |
| :--- | :--- |
| `@AllArgsConstructor` | `const User({required this.id, required this.name});` 一行搞定字段赋值 |
| `@Builder` | **命名参数 + 默认值**直接替代 90% 的 Builder 模式，调用处清晰直观 |
| `@Getter` / `@Setter` | Dart 公开字段自带隐式 getter/setter，无需提前写 `getXxx()/setXxx()`，日后可无缝改为自定义 `get`/`set` 而不破坏调用方 |
| `@Value`（不可变对象） | `final` 字段 + `const` 构造函数 + `copyWith`（大型项目可用 `freezed` 自动生成） |
| 临时元组 / DTO | Dart 3 **Records**：`({int code, String message})` 零类声明成本 |

```dart
// 无需 Lombok @Builder，Dart 命名参数天然具备 Builder 的可读性与编译期必填校验
class OrderRequest {
  final String orderId;
  final double amount;
  final String currency;
  final String? remark;

  const OrderRequest({
    required this.orderId,
    required this.amount,
    this.currency = 'CNY',
    this.remark,
  });

  // 类似 Lombok @With，用于 Flutter 不可变状态更新
  OrderRequest copyWith({
    String? orderId,
    double? amount,
    String? currency,
    String? remark,
  }) {
    return OrderRequest(
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      remark: remark ?? this.remark,
    );
  }
}
```

---

## 6. 单元测试体系：JUnit 5 -> `package:test`

Dart 的测试风格偏函数式 DSL（更接近 Jest / Kotest），但核心生命周期与 JUnit 5 一一对应：

| 测试概念 | Java (JUnit 5) | Dart (`package:test`) |
| :--- | :--- | :--- |
| 测试类 / 分组 | `@Nested class ...` | `group('description', () { ... });` |
| 测试方法 | `@Test void shouldWork()` | `test('should work', () { ... });` |
| 前置/后置钩子 | `@BeforeEach` / `@AfterEach` | `setUp(() {})` / `tearDown(() {})` |
| 全局钩子 | `@BeforeAll` / `@AfterAll` | `setUpAll(() {})` / `tearDownAll(() {})` |
| 断言 | `assertEquals(expected, actual)` | `expect(actual, equals(expected))`（注意：**actual 在前，matcher 在后**） |
| 异常断言 | `assertThrows(MyEx.class, () -> ...)` | `expect(() => ..., throwsA(isA<MyEx>()))` |
| 异步测试 | `CompletableFuture.join()` | `test('async', () async { expect(await fn(), 42); });` 或 `completion(...)` |
| 流序列断言 | Reactor `StepVerifier` | `expect(stream, emitsInOrder([1, 2, emitsDone]))` |

---

## 7. 访问控制与代码组织：Package -> Library

这是最后一项极易混淆的工程差异：

- **Java**：有 4 级访问控制（`public`、`protected`、package-private、`private`），且 `private` 是**类级私有**。
- **Dart**：只有 **2 级**——公开（默认）与**库级私有（以 `_` 下划线开头）**。
  - 通常一个 `.dart` 文件就是一个 Library。
  - 在同一个 `.dart` 文件内，类 B 可以访问类 A 的 `_privateField`；但跨文件（跨库）则完全不可见。
  - 对外暴露模块 API 时，通常在目录根部放一个桶文件（Barrel File，如 `lib/models.dart`），通过 `export 'user.dart';` 统一导出，隐藏内部实现文件。

---

## 小结：给 Java 工程师的 3 条心法

1. **拥抱不可变与声明式**：多用 `final`、`const`、`copyWith` 和纯函数转换，这会让你在后续学 Flutter 时如鱼得水。
2. **用编译期类型换运行时安全**：相信空安全与 `sealed class`，少写 `dynamic` 和 `!`，把 Bug 消灭在 `dart analyze` 阶段。
3. **顺应单线程事件循环**：I/O 全异步 `await`，CPU 重计算丢 `Isolate.run()`，彻底告别锁地狱。
