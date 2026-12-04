// ============================================================================
// 04_oop / 03. 继承与多态（Inheritance & Polymorphism）
// ============================================================================
//
// 【1. 知识点说明】
// Dart 与 Java 一样采用单继承模型（每个类最多只能 `extends` 一个直接父类），
// 所有类（除 `Null` 外）最终都继承自根类 `Object`。
//
// 本节重点掌握：
// 1. `extends` 单继承与 `super` 关键字调用父类成员。
// 2. 超级参数（Super Parameters，`super.param`，Dart 2.17+）：
//    大幅简化子类构造函数向父类转发参数的样板代码。
// 3. `@override` 注解与运行时多态（动态分派 Dynamic Dispatch）。
// 4. 子类不会继承父类的构造函数，但若父类有无参默认构造，子类会自动隐式调用 `super()`。
//
// ----------------------------------------------------------------------------
// 【2. Java 对照】
//
// Java 写法：
// ```java
// public class Employee {
//     protected final String name;
//     protected final double baseSalary;
//
//     public Employee(String name, double baseSalary) {
//         this.name = name;
//         this.baseSalary = baseSalary;
//     }
//     public double calculatePay() { return baseSalary; }
// }
//
// public class TechLead extends Employee {
//     private final double bonus;
//     public TechLead(String name, double baseSalary, double bonus) {
//         super(name, baseSalary); // 必须手动重复声明参数类型并透传给 super(...)
//         this.bonus = bonus;
//     }
//     @Override
//     public double calculatePay() { return super.calculatePay() + bonus; }
// }
// ```
//
// Dart 写法：
// ```dart
// class Employee {
//   final String name;
//   final double baseSalary;
//   Employee({required this.name, required this.baseSalary});
//   double calculatePay() => baseSalary;
// }
//
// class TechLead extends Employee {
//   final double bonus;
//   // super.name 与 super.baseSalary 自动推导类型并转发给父类构造！
//   TechLead({required super.name, required super.baseSalary, required this.bonus});
//
//   @override
//   double calculatePay() => super.calculatePay() + bonus;
// }
// ```
//
// 底层差异分析：
// - 调用 `super(...)` 的时机：
//   Java 要求 `super(...)` 必须是子类构造函数体的第一条语句（Java 22+ 才逐步放宽）；
//   Dart 要求 `super(...)` 必须放在初始化列表的**最后**（或在参数列表直接用 `super.param` 简写），
//   这样子类自己的初始化列表可以先校验/计算参数再交给父类。
// - 静态方法与字段遮蔽：
//   与 Java 一样，Dart 的 `static` 成员属于类本身，不参与多态；但 Dart 中实例字段本质上是
//   getter/setter 方法，因此子类甚至可以用 getter 覆写父类的字段！
// - `==` 与 `hashCode`：
//   Dart 允许直接覆写运算符 `operator ==(Object other)`，无需像 Java 那样写 `equals()` 方法。
//
// ----------------------------------------------------------------------------
// 【3. 重点语法讲解】
//
// 1. 超级参数（Super Parameters）：
//    - 位置参数转发：`SubClass(super.x, super.y, this.z);`
//    - 命名参数转发：`SubClass({required super.name, super.age = 18});`
//    - 还可转发给父类的命名构造函数：`SubClass.guest() : super.guest();`
// 2. `@override` 注解：
//    - 强烈建议所有覆写方法/getter/setter/operator 都加上 `@override`，编译器会帮你检查方法签名是否拼写错误。
// 3. `covariant`（协变参数）简介：
//    - 当子类覆写方法时想把参数类型收窄为更具体的子类，普通写法会报签名不兼容错误，
//      Dart 提供 `covariant` 关键字显式声明允许运行时类型收窄（类似 Java 泛型边界的另一种解法）。
// 4. 运行时类型判断与强转：
//    - `obj is TechLead`（等价于 Java `obj instanceof TechLead`，并自动触发类型提升 Type Promotion）。
//    - `obj as TechLead`（等价于 Java `(TechLead) obj`，失败抛 `TypeError`）。
// ============================================================================

/// 父类：员工基类
class Employee {
  final String id;
  final String name;
  final double baseSalary;

  const Employee({
    required this.id,
    required this.name,
    required this.baseSalary,
  });

  /// 命名构造函数
  const Employee.intern({required this.id, required this.name})
    : baseSalary = 4000;

  double calculateMonthlyPay() => baseSalary;

  String describeRole() => '普通员工';

  @override
  String toString() =>
      '[$id] $name (${describeRole()}) - 月薪: ¥${calculateMonthlyPay().toStringAsFixed(2)}';

  /// 覆写 == 运算符（类似 Java 的 equals）
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Employee && runtimeType == other.runtimeType && id == other.id);

  @override
  int get hashCode => Object.hash(runtimeType, id);
}

/// 子类 1：使用 super.param 超级参数透传父类命名参数
class Engineer extends Employee {
  final String primaryLanguage;
  final double techAllowance;

  const Engineer({
    required super.id,
    required super.name,
    required super.baseSalary,
    required this.primaryLanguage,
    this.techAllowance = 2000,
  });

  @override
  double calculateMonthlyPay() => super.calculateMonthlyPay() + techAllowance;

  @override
  String describeRole() => '$primaryLanguage 工程师';
}

/// 子类 2：转发到父类的命名构造函数 `super.intern`
class InternEngineer extends Employee {
  final String mentorName;

  const InternEngineer({
    required super.id,
    required super.name,
    required this.mentorName,
  }) : super.intern();

  @override
  String describeRole() => '实习生 (导师: $mentorName)';
}

/// 演示多态的薪资结算服务
double calculateTotalPayroll(List<Employee> staff) {
  double total = 0;
  for (final Employee member in staff) {
    // 运行时多态分派：根据实际对象类型调用各自的 calculateMonthlyPay()
    total += member.calculateMonthlyPay();
  }
  return total;
}

// ============================================================================
// 【4. 完整运行示例】
// ============================================================================

void runInheritanceDemo() {
  print('=== 03. 继承与多态（Inheritance & Polymorphism）===');

  final List<Employee> team = <Employee>[
    const Employee(id: 'E001', name: '王芳', baseSalary: 12000),
    const Engineer(
      id: 'E002',
      name: '李明',
      baseSalary: 22000,
      primaryLanguage: 'Dart/Flutter',
      techAllowance: 3500,
    ),
    const InternEngineer(id: 'E003', name: '陈晨', mentorName: '李明'),
  ];

  // 1. 多态遍历与动态分派
  for (final Employee member in team) {
    print('  $member');
    // 类型判断 + 自动类型提升（Smart Cast / Type Promotion）
    if (member is Engineer) {
      print('    -> 擅长技术栈: ${member.primaryLanguage}');
    }
  }

  // 2. 汇总总薪资
  final double payroll = calculateTotalPayroll(team);
  print('团队月度总薪资支出: ¥${payroll.toStringAsFixed(2)}');

  // 3. 验证覆写 == 与 hashCode
  const Employee dup = Employee(id: 'E001', name: '王芳(副本)', baseSalary: 99999);
  print('team[0] == dup: ${team[0] == dup}'); // true（按 id 和 runtimeType 判等）
}

void main() => runInheritanceDemo();

// ============================================================================
// 【5. 容易犯错的地方】
// 1. 误以为子类继承父类的命名构造函数：
//    父类有 `Employee.intern(...)`，但子类 `Engineer.intern(...)` 不会自动存在，
//    子类必须显式定义自己的构造函数并调用 `: super.intern(...)`。
// 2. 忘记写 `super.param` 而重复写冗长转发代码：
//    在 Dart 2.17+ 且开启 `lints/recommended` 时，手写 `Sub(String a) : super(a);`
//    会触发 `use_super_parameters` lint 警告，应直接写成 `Sub(super.a);`。
// 3. 覆写 `==` 时忘记同步覆写 `hashCode`：
//    和 Java 规则完全一致！如果两个对象 `a == b` 为 true，它们的 `hashCode` 必须相等，
//    否则放进 `Set` 或作为 `Map` 的 Key 时会出现“明明相等却查不到”的诡异 Bug。
// 4. 在父类构造函数中调用被子类覆写的虚方法：
//    和 Java 一样非常危险——此时子类字段还未初始化完毕，可能直接触发 `LateInitializationError`。
//
// ----------------------------------------------------------------------------
// 【6. 动手练习】
// 1. [基础题] 定义一个 `SalesManager` 继承自 `Employee`，新增 `salesVolume`（销售额）和
//    `commissionRate`（提成比例，默认 0.05），使用 `super.param` 转发父类字段，并覆写
//    `calculateMonthlyPay()` 返回 `底薪 + 销售额 * 提成比例`。
// 2. [理解题] 在上面的 `Employee.operator ==` 中，为什么我们额外检查了
//    `runtimeType == other.runtimeType`？如果不检查，在 `Employee` 和 `Engineer` 比较时
//    可能会破坏等价关系的哪一条数学性质（自反性、对称性、传递性）？
// 3. [实战题] 设计一个简单的通知发送层级：`Notification`（基类）-> `EmailNotification` 和
//    `PushNotification`，把它们放入 `List<Notification>` 中统一调度发送，并统计各自发送数量。
//
// ----------------------------------------------------------------------------
// 【7. Flutter 应用场景】
// - Widget 继承体系：`StatelessWidget` 和 `StatefulWidget` 都继承自 `Widget`，我们在自定义组件时
//   随处可见 `const MyButton({super.key, required this.label});`——这里的 `super.key` 就是典型的超级参数。
// - 自定义渲染与绘制：`CustomPainter`、`ScrollPhysics`、`Route` 等框架扩展点均通过 `extends`
//   并 `@override` 关键钩子方法（如 `paint`、`shouldRepaint`）实现多态定制。
// ============================================================================
