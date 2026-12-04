// ============================================================================
// 模块 01 - 基础语法：健全的空安全（Sound Null Safety）
// ============================================================================
//
// 1. 知识点说明
// ----------------------------------------------------------------------------
// 从 Dart 2.12 开始（Dart 3 强制开启），Dart 具备“健全的空安全（Sound Null Safety）”。
// 这意味着：除非你显式在类型后加上 `?`，否则任何变量在编译期和运行期都绝对不可能为 `null`。
// 编译器会基于静态分析保证这一点，从而：
// 1) 把绝大多数 Java 时代的 `NullPointerException` 消灭在编译阶段；
// 2) 让 AOT 编译器省去大量运行期判空指令，生成更小、更快的机器码。
//
// 核心语法工具箱：
// - `T` vs `T?`：非空类型与可空类型（例如 `String` vs `String?`）。
// - `?.`：空安全成员访问（若接收者为 `null`，整个表达式短路返回 `null`）。
// - `??`：空值合并（若左侧为 `null`，则求值右侧默认表达式）。
// - `!`：空断言运算符（向编译器担保“此处绝对非空”，若运行期实际为 `null` 则抛 `TypeError`）。
// - `late`：延迟初始化非空变量。
// - `required`：标记命名参数必填（尤其在非空且无默认值时）。
// - 控制流类型提升（Type Promotion）：经过 `if (x != null)` 或早退 `if (x == null) return;`
//   后，局部变量 `x` 在后续作用域内自动从 `T?` 提升为 `T`。
//
// 2. Java 对照
// ----------------------------------------------------------------------------
// 【Java 写法】
// ```java
// // Java 的类型系统默认全部可空，@Nullable/@NonNull 仅靠注解与 IDE/静态工具弱约束
// public int getNicknameLength(@Nullable String nickname) {
//     if (nickname == null) {
//         return 0;
//     }
//     return nickname.length();
// }
//
// // Java 8+ 常用 Optional<T> 包装可空值，但存在额外对象分配且嵌套繁琐
// Optional<String> city = Optional.ofNullable(user)
//     .map(User::getAddress)
//     .map(Address::getCity);
// String result = city.orElse("Unknown");
// ```
//
// 【Dart 写法】
// ```dart
// int getNicknameLength(String? nickname) {
//   if (nickname == null) {
//     return 0; // 早退（early return）
//   }
//   // 编译器通过控制流分析，自动将 nickname 提升为非空 String
//   return nickname.length;
// }
//
// // 零包装开销的链式空安全调用 + 默认值兜底
// final String result = user?.address?.city ?? 'Unknown';
// ```
//
// 【底层差异分析】
// - Java 的 `Optional<T>` 只是库级别的包装类，本身甚至可能为 `null`，且一般不推荐作为
//   类字段或方法参数；Dart 的空安全是语言类型系统的一等公民，零包装开销。
// - **资深 Java 开发者最容易踩的大坑——类字段（Instance Field）为什么不能自动类型提升？**
//   在 Dart 中，一个非 `final` 的类字段、或公开的（非私有）字段，理论上可能被子类
//   通过 `getter` 重写，导致两次读取返回不同的值（第一次非空、第二次为 `null`）。
//   因此：
//   * 局部变量（local variable）：支持自动类型提升。
//   * 私有且 `final` 的实例字段（Dart 3.2+）：支持自动类型提升！
//   * 公开字段或可变字段（非 `final`）：**无法**直接类型提升，必须先拷贝到局部变量！
//
// 3. 重点语法讲解
// ----------------------------------------------------------------------------
// - 空安全链式调用与集合索引：`list?[0]`、`map?['key']`。
// - 谨慎使用 `!`（bang operator）：
//   `!` 相当于告诉编译器“闭嘴，我比你更确定它不为 null”。一旦判断失误，运行期直接抛
//   `Null check operator used on a null value`。最佳实践：优先用 `?.`、`??` 或局部变量提升。
// - `required` 与非空命名参数：
//   如果命名参数是非空类型且没有默认值，必须加上 `required`，否则编译报错。
//
// 4. 完整运行示例
// ----------------------------------------------------------------------------

class _Address {
  final String? city;
  const _Address({this.city});
}

class _UserProfile {
  final String name;
  final _Address? address;
  // 公开可空字段：无法在类方法内直接类型提升
  String? bio;
  // Dart 3.2+ 特性：私有 final 字段支持直接类型提升
  final String? _secretTag;

  _UserProfile({required this.name, this.address, this.bio, String? secretTag})
    : _secretTag = secretTag?.trim();

  /// 演示公开可变字段无法直接提升，必须拷贝到局部变量。
  String formatBio() {
    // 正确做法：先拷贝到局部 final 变量，再判空触发类型提升
    final String? localBio = bio;
    if (localBio == null || localBio.isEmpty) {
      return '这个人很懒，什么都没写';
    }
    return '简介(${localBio.length}字): $localBio';
  }

  /// 演示 Dart 3.2+ 私有 final 字段可以直接类型提升。
  String formatSecretTag() {
    if (_secretTag == null) {
      return '无内部标签';
    }
    // _secretTag 是私有且 final 的，编译器直接提升为 String
    return '内部标签: ${_secretTag.toUpperCase()}';
  }
}

/// 演示控制流早退触发的类型提升。
int _safeLength(String? input) {
  if (input == null) {
    return 0;
  }
  return input.length; // 已提升为 String
}

/// 演示 `?.` 与 `??` 链式判空。
String _resolveCity(_UserProfile? user) {
  return user?.address?.city ?? '未知城市';
}

/// 演示 `!` 断言运算符的风险与正确前提。
String _forceReadNonNull(Map<String, String> headers, String key) {
  if (headers.containsKey(key)) {
    // 已确认 key 存在且 Map 的值类型为非空 String，此时使用 ! 相对安全
    return headers[key]!;
  }
  return 'missing';
}

/// 演示 Dart 健全空安全的核心语法与陷阱。
void runNullSafetyDemo() {
  print('=== 01_basic / null_safety.dart ===');

  // 1) 非空类型 vs 可空类型 + 控制流类型提升
  const String definiteName = 'Dart';
  print('非空字符串长度: ${definiteName.length}');
  print('可空字符串 _safeLength(null) = ${_safeLength(null)}');
  print('可空字符串 _safeLength("Flutter") = ${_safeLength('Flutter')}');

  // 2) 链式空安全调用 `?.` 与兜底 `??`
  final _UserProfile userWithCity = _UserProfile(
    name: 'Alice',
    address: const _Address(city: 'Shanghai'),
    bio: '资深 Java 转 Flutter 工程师',
    secretTag: 'vip-arch',
  );
  final _UserProfile userWithoutAddress = _UserProfile(name: 'Bob');

  print('Alice 城市: ${_resolveCity(userWithCity)}');
  print('Bob 城市: ${_resolveCity(userWithoutAddress)}');
  print('null 用户城市: ${_resolveCity(null)}');

  // 3) 类字段类型提升陷阱与 Dart 3.2+ 私有 final 字段提升
  print('Alice bio -> ${userWithCity.formatBio()}');
  print('Bob bio -> ${userWithoutAddress.formatBio()}');
  print('Alice secretTag -> ${userWithCity.formatSecretTag()}');

  // 4) Map 下标返回可空类型 + `!` 的受控使用
  final Map<String, String> headers = {'Authorization': 'Bearer xyz'};
  print('Authorization: ${_forceReadNonNull(headers, 'Authorization')}');
  print('X-Trace-Id: ${_forceReadNonNull(headers, 'X-Trace-Id')}');

  // 5) late 变量示例
  late final String deferredMessage;
  deferredMessage = '在使用前完成初始化的 late 变量';
  print(deferredMessage);
}

void main() => runNullSafetyDemo();

// 5. 容易犯错的地方（Java 转 Dart 高频误区）
// ----------------------------------------------------------------------------
// 误区 1：在 `if (this.bio != null) { print(this.bio.length); }` 中困惑为什么报错。
//   真相：公开或可变类字段无法自动提升，因为并发/getter 重写可能改变其值。
//   解法：`final localBio = bio; if (localBio != null) { print(localBio.length); }`，
//   或者（Dart 3.2+）将字段设计为私有且 `final`（`final String? _bio;`）。
//
// 误区 2：遇到编译报错就无脑在后面加 `!`。
//   真相：滥用 `!` 会把空安全退化回 Java 的 NPE 地狱。能用 `?.`、`??`、局部提升解决的，
//   绝不用 `!`。
//
// 误区 3：以为 `Map<String, String>` 通过 `map['k']` 取出的值是 `String`。
//   真相：`map['k']` 的返回类型永远是 `V?`（即 `String?`），因为键可能不存在！
//   即使你刚写完 `if (map.containsKey('k'))`，`map['k']` 依然是可空的。
//
// 误区 4：忽略 `List<String?>` 与 `List<String>?` 的区别。
//   真相：
//   - `List<String?>`：列表本身非空，但里面的元素可以为 `null`。
//   - `List<String>?`：列表本身可以为 `null`，但只要列表存在，里面的元素全是非空 `String`。
//   - `List<String?>?`：列表和元素都可以为 `null`。
//
// 6. 动手练习
// ----------------------------------------------------------------------------
// 练习 1（基础题）：
//   编写函数 `String greetUser({required String name, String? title})`，
//   如果 `title` 非空且不为空白，返回 `'你好，$title $name'`，否则返回 `'你好，$name'`。
//
// 练习 2（理解题）：
//   定义一个包含公开可空字段 `String? subtitle` 的类 `ArticleCard`。编写一个方法
//   `int getSubtitleLength()`，先体验直接写 `if (subtitle != null) return subtitle.length;`
//   时的编译器报错，再用“局部变量拷贝”和“空安全链 `?.` + `??`”两种方式正确实现。
//
// 练习 3（实战题）：
//   给定一个嵌套的订单模型 `Order? -> Payment? -> Coupon? -> double? discountAmount`，
//   编写函数 `double computePayable(double originPrice, Order? order)`，在不出现任何 `!`
//   运算符的前提下，安全计算应付金额（确保结果不小于 `0.0`）。
//
// 7. Flutter 应用场景
// ----------------------------------------------------------------------------
// - Flutter Widget 构造函数的参数设计几乎完全建立在空安全之上：
//   * 必填参数用 `required this.title`（非空）。
//   * 可选配置用可空类型 `final Widget? subtitle;` 或带默认值的非空类型 `final bool enabled = true;`。
//   * 在 `build(BuildContext context)` 中处理可选子组件时，典型写法是：
//     `final Widget? sub = widget.subtitle;` 然后 `if (sub != null) sub,`（配合集合 `if`），
//     既满足类型提升，又完全避免了 `widget.subtitle!` 导致的运行期红屏崩溃。
// - `BuildContext` / `GlobalKey<FormState>`：`formKey.currentState?.validate() ?? false`
//   是 Flutter 表单校验的标准空安全写法。
