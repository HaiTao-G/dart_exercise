# 面向资深 Java 开发者的 Dart 高效学习路线图

> **目标人群**：已有 3 年以上 Java（Spring / JVM / 并发 / 泛型 / Stream）实战经验，希望以最高信噪比掌握 Dart 并迅速切入 Flutter 开发的工程师。  
> **推荐节奏**：提供 **14 天冲刺模式**（每天 1.5~2 小时）与 **3 周稳健模式**（工作日每天 1 小时 + 周末集中实操）。

---

## 1. 模块依赖关系全景

在开始前，先明确各模块之间的知识依赖关系，避免跳跃学习导致概念断层：

```mermaid
flowchart LR
    M0["00-01 思维迁移文档"] --> M1["01 基础与空安全"]
    M1 --> M2["02 函数与参数"]
    M1 --> M3["03 集合与操作符"]
    M2 --> M3
    M2 --> M4["04 面向对象与 Mixin"]
    M4 --> M5["05 泛型/扩展/库"]
    M3 --> M6["06 异步与 Isolate"]
    M5 --> M6
    M4 --> M7["07 Dart 3 新特性"]
    M5 --> M7
    M6 --> M8["08 工程实战"]
    M7 --> M8
    M8 --> M9["09 Flutter 准备"]
    M9 --> EX["综合刷题与 Flutter 起航"]
```

---

## 2. 14 天冲刺学习计划表

| 天数 | 阶段 | 学习内容与必读文件 | 核心目标（Java 对照视角） | 当日实操与验证 |
| :---: | :--- | :--- | :--- | :--- |
| **Day 1** | 阶段一：语法破冰 | `README.md`<br>`docs/01_java_to_dart.md`<br>`lib/01_basic/`（前半） | 搭建环境，建立 `pubspec.yaml`、JIT/AOT 与 `var/final/const` 认知 | 跑通 `dart --version`、`dart analyze`、`dart run bin/main.dart basic` |
| **Day 2** | 阶段一：语法破冰 | `lib/01_basic/`（后半：空安全）<br>`docs/02_dart_vs_java.md` (#1~#3) | 彻底理解 Sound Null Safety（`?`/`??`/`?.`/`!` 与类型提升） | 尝试把一段 Java `Optional` 判空代码改写为地道 Dart 空安全 |
| **Day 3** | 阶段一：语法破冰 | `lib/02_functions/`<br>`docs/02_dart_vs_java.md` (#4, #18) | 用命名参数 + 默认值替代方法重载；掌握一等公民函数与 `typedef` | 运行 `dart run bin/main.dart functions`，完成函数模块练习 |
| **Day 4** | 阶段一：语法破冰 | `lib/03_collections/`<br>`docs/02_dart_vs_java.md` (#9, #10, #17) | 掌握字面量、集合 `if/for`、`...`、级联 `..` 与惰性 `Iterable` | 运行 `dart run bin/main.dart collections`，对比 Java Stream 差异 |
| **Day 5** | 阶段二：OOP 进阶 | `lib/04_oop/`（构造函数与继承）<br>`docs/02_dart_vs_java.md` (#5, #6, #19) | 掌握主构造、初始化列表、命名构造、`factory` 与隐式接口 `implements` | 运行 `dart run bin/main.dart oop`，理解 `factory` 缓存与多态 |
| **Day 6** | 阶段二：OOP 进阶 | `lib/04_oop/`（Mixin 与抽象类）<br>`docs/02_dart_vs_java.md` (#7) | 掌握 `mixin`、`with`、`on` 约束与多 Mixin 线性化顺序 | 用 Mixin 重构一个多能力组合类（如日志 + 校验 + 序列化） |
| **Day 7** | 阶段二：OOP 进阶 | `lib/05_advanced/`<br>`docs/02_dart_vs_java.md` (#8, #15, #20) | 理解 Dart 真泛型（运行时不擦除）、`extension`、库级私有 `_` 与 `export` | 运行 `dart run bin/main.dart advanced`，体验 `T == String` 运行时判断 |
| **Day 8** | 阶段三：异步并发 | `lib/06_async/`（Event Loop & Future）<br>`docs/02_dart_vs_java.md` (#11, #13) | 吃透单线程事件循环、Microtask 优先级、`Future` 与 `async/await` | 独立手写预测 Microtask vs Event Queue 输出顺序并运行验证 |
| **Day 9** | 阶段三：异步并发 | `lib/06_async/`（Stream）<br>`docs/02_dart_vs_java.md` (#12) | 掌握 `async*`/`yield`、`StreamController`、单订阅与广播流、防泄漏关闭 | 运行 `dart run bin/main.dart async`，实现防抖/转换流示例 |
| **Day 10** | 阶段三：异步并发 | `lib/06_async/`（Isolate）<br>`docs/02_dart_vs_java.md` (#14) | 理解 Isolate 内存隔离与消息传递；掌握 `Isolate.run()` 与 `SendPort/ReceivePort` | 对比主 Isolate 阻塞与 `Isolate.run()` 卸载 JSON 解析/计算任务 |
| **Day 11** | 阶段三：现代特性 | `lib/07_dart3_features/`<br>`docs/02_dart_vs_java.md` (#16) | 掌握 Records 多返回值、解构、Patterns、`switch` 表达式与 `sealed class` | 运行 `dart run bin/main.dart features`，写出穷尽式状态匹配 |
| **Day 12** | 阶段四：实战衔接 | `lib/08_practical/`<br>`docs/03_common_mistakes.md` | 串联 JSON 编解码、Result 错误建模、仓库分层；通读 16 个常见深坑 | 运行 `dart run bin/main.dart practical`，逐条自查踩坑清单 |
| **Day 13** | 阶段四：实战衔接 | `lib/09_flutter_preparation/`（前 6 场景）<br>`docs/04_flutter_preparation.md` | 打通声明式组件树、`const` 优化、不可变状态 `copyWith` 与事件回调 | 运行 `dart run bin/main.dart flutter`，对照阅读真实 Flutter 代码 |
| **Day 14** | 阶段四：终极验收 | `lib/09_flutter_preparation/`（后 6 场景）<br>`exercises/` 全部刷题 | 打通异步 Builder、集合 UI、状态机与观察者容器；完成全部练习题 | 执行 `dart test -DSTRICT_PRACTICE=true` 与 `dart analyze` 全绿通关 |

---

## 3. 3 周稳健学习节奏（适合在职晚间学习）

如果你在工作日每天只能抽出 45~60 分钟，建议采用 **3 周节奏**：

- **第 1 周（核心语言基石）**
  - 周一 ~ 周三：环境搭建 + `01_basic` + `02_functions`
  - 周四 ~ 周五：`03_collections` + `docs/02_dart_vs_java.md` 前 10 项
  - 周六 ~ 周日：`04_oop` + `05_advanced` + 阶段一/二练习题
- **第 2 周（异步模型与 Dart 3 现代特性）**
  - 周一 ~ 周三：`06_async`（Event Loop、Future、async/await、Stream）
  - 周四 ~ 周五：`06_async`（Isolate）+ `07_dart3_features`
  - 周六 ~ 周日：精读 `docs/02_dart_vs_java.md` 后 10 项与 `docs/03_common_mistakes.md` + 异步练习题
- **第 3 周（工程实战与 Flutter 无缝衔接）**
  - 周一 ~ 周二：`08_practical` 工程化实战
  - 周三 ~ 周五：`09_flutter_preparation` 全部 12 场景 + `docs/04_flutter_preparation.md`
  - 周六 ~ 周日：完成 `exercises/` 全部题目，达成 `dart test -DSTRICT_PRACTICE=true` 全通过，启动第一个 Flutter Demo

---

## 4. 四个阶段里程碑验收标准

不要以“看完了代码”作为进度标准，而是以以下 **4 个可验证里程碑** 衡量是否可以进入下一阶段：

### Milestone 1：摆脱 Java 语法惯性（完成模块 01 ~ 03）
- **验收标准**：
  1. 写函数时第一反应是命名参数 + 默认值，而不是写 3 个重载方法。
  2. 面对可空变量，不再写冗长的 `if (x != null)` 嵌套，而是自然组合 `?.`、`??` 与局部变量提升。
  3. 明确知道 `{}` 是空 `Map`，空 `Set` 必须写成 `<String>{}`。

### Milestone 2：掌握 Dart 面向对象与类型系统（完成模块 04 ~ 05）
- **验收标准**：
  1. 能独立写出包含主构造、`fromJson` 命名构造、`factory` 缓存构造与 `copyWith` 的不可变数据类。
  2. 能用 `mixin` 替代多层继承，并用 `extension` 优雅扩展第三方类型。
  3. 能解释为什么 Dart 里 `list is List<int>` 可以直接通过编译且在运行时精确判断，而不像 Java 被泛型擦除。

### Milestone 3：驾驭单线程异步与现代语法（完成模块 06 ~ 07）
- **验收标准**：
  1. 能向同事讲清：为什么 Dart 单线程不会像 Java 阻塞 IO 那样卡死，以及为什么重计算仍然必须丢给 `Isolate`。
  2. 能独立编写基于 `StreamController` 的事件总线，并正确处理取消订阅与资源释放。
  3. 能用 `sealed class` + `switch` 表达式表达网络请求的 `Loading / Success / Failure` 状态且不写 `default` 分支。

### Milestone 4：具备 Flutter 实战就绪度（完成模块 08 ~ 09 + Exercises）
- **验收标准**：
  1. `dart analyze` 输出 `No issues found!`。
  2. `dart test -DSTRICT_PRACTICE=true` 全部测试用例通过。
  3. 看到一段 100 行的 Flutter Widget 树代码时，能够一眼识别出其中的命名参数、`const` 构造、尾随逗号、集合 `if/for`、回调函数与 `BuildContext` 查找机制，不再感到“嵌套恐惧”。
