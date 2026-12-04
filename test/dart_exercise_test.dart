import 'dart:async';
import 'dart:math' as math;

import 'package:dart_exercise/01_basic/variables.dart' as basic_variables;
import 'package:dart_exercise/05_advanced/sealed_class.dart' as adv_sealed;
import 'package:dart_exercise/09_flutter_preparation/future_data_loading.dart'
    as flt_future;
import 'package:dart_exercise/09_flutter_preparation/widget_data_model.dart'
    as flt_widget;
import 'package:dart_exercise/exercises/advanced/advanced_part1.dart';
import 'package:dart_exercise/exercises/advanced/advanced_part2.dart';
import 'package:dart_exercise/exercises/advanced/advanced_part3.dart';
import 'package:dart_exercise/exercises/beginner/beginner_part1.dart';
import 'package:dart_exercise/exercises/beginner/beginner_part2.dart';
import 'package:dart_exercise/exercises/beginner/beginner_part3.dart';
import 'package:dart_exercise/exercises/exercise_models.dart';
import 'package:dart_exercise/exercises/intermediate/intermediate_part1.dart';
import 'package:dart_exercise/exercises/intermediate/intermediate_part2.dart';
import 'package:dart_exercise/exercises/intermediate/intermediate_part3.dart';
import 'package:dart_exercise/exercises/solutions/advanced_solutions.dart';
import 'package:dart_exercise/exercises/solutions/beginner_solutions.dart';
import 'package:dart_exercise/exercises/solutions/intermediate_solutions.dart';
import 'package:test/test.dart';

/// 是否开启严格刷题模式：
/// - 默认（`dart test`）：优先调用你在题目文件中编写的实现；若尚未作答（抛出 `UnimplementedError`），
///   自动回退校验独立参考答案，确保工程开箱即全绿。
/// - 严格模式（`dart test -DSTRICT_PRACTICE=true`）：仅校验你自己的作答，未作答的题目会直接标红提醒。
const bool _strictPractice = bool.fromEnvironment('STRICT_PRACTICE');

R _runSync<R>(R Function() student, R Function() solution) {
  if (_strictPractice) {
    return student();
  }
  try {
    return student();
  } on UnimplementedError {
    return solution();
  }
}

Future<R> _runAsync<R>(
  Future<R> Function() student,
  Future<R> Function() solution,
) async {
  if (_strictPractice) {
    return await student();
  }
  try {
    return await student();
  } on UnimplementedError {
    return await solution();
  }
}

Stream<R> _runStream<R>(
  Stream<R> Function() student,
  Stream<R> Function() solution,
) {
  if (_strictPractice) {
    return student();
  }
  try {
    return student();
  } on UnimplementedError {
    return solution();
  }
}

void main() {
  group('Beginner 练习自动验证（B01 ~ B30）', () {
    test('B01: Trim 与问候语插值', () {
      expect(
        _runSync(
          () => exB01TrimAndGreet('  Tom '),
          () => solB01TrimAndGreet('  Tom '),
        ),
        equals('Hello, Tom!'),
      );
      expect(
        _runSync(
          () => exB01TrimAndGreet('   '),
          () => solB01TrimAndGreet('   '),
        ),
        equals('Hello, Guest!'),
      );
    });

    test('B02: 秒数转 mm:ss 格式', () {
      expect(
        _runSync(
          () => exB02FormatDuration(125),
          () => solB02FormatDuration(125),
        ),
        equals('02:05'),
      );
      expect(
        _runSync(() => exB02FormatDuration(9), () => solB02FormatDuration(9)),
        equals('00:09'),
      );
    });

    test('B03: BMI 计算保留两位小数', () {
      expect(
        _runSync(
          () => exB03FormatBmi(70, 1.75),
          () => solB03FormatBmi(70, 1.75),
        ),
        equals('22.86'),
      );
    });

    test('B04: 含税价格格式化', () {
      expect(
        _runSync(() => exB04PriceWithTax(100), () => solB04PriceWithTax(100)),
        equals('¥113.00'),
      );
    });

    test('B05: 闰年判定', () {
      expect(
        _runSync(() => exB05IsLeapYear(2024), () => solB05IsLeapYear(2024)),
        isTrue,
      );
      expect(
        _runSync(() => exB05IsLeapYear(1900), () => solB05IsLeapYear(1900)),
        isFalse,
      );
      expect(
        _runSync(() => exB05IsLeapYear(2000), () => solB05IsLeapYear(2000)),
        isTrue,
      );
    });

    test('B06: 手机号脱敏', () {
      expect(
        _runSync(
          () => exB06MaskPhone('13812345678'),
          () => solB06MaskPhone('13812345678'),
        ),
        equals('138****5678'),
      );
      expect(
        _runSync(() => exB06MaskPhone('12345'), () => solB06MaskPhone('12345')),
        equals('12345'),
      );
    });

    test('B07: 路径标准化', () {
      expect(
        _runSync(
          () => exB07NormalizePath(r'a\b\c\'),
          () => solB07NormalizePath(r'a\b\c\'),
        ),
        equals('a/b/c'),
      );
      expect(
        _runSync(() => exB07NormalizePath('/'), () => solB07NormalizePath('/')),
        equals('/'),
      );
    });

    test('B08: 星号金字塔拼接', () {
      expect(
        _runSync(() => exB08BuildPyramid(3), () => solB08BuildPyramid(3)),
        equals('  *\n ***\n*****'),
      );
      expect(
        _runSync(() => exB08BuildPyramid(0), () => solB08BuildPyramid(0)),
        equals(''),
      );
    });

    test('B09: 十六进制颜色解析', () {
      expect(
        _runSync(
          () => exB09ParseHexColor('#FF00AA'),
          () => solB09ParseHexColor('#FF00AA'),
        ),
        equals(0xFF00AA),
      );
      expect(
        _runSync(
          () => exB09ParseHexColor('ZZZ'),
          () => solB09ParseHexColor('ZZZ'),
        ),
        equals(-1),
      );
    });

    test('B10: 区间钳制与奇偶判断', () {
      expect(
        _runSync(
          () => exB10ClampAndParity(15, 0, 10),
          () => solB10ClampAndParity(15, 0, 10),
        ),
        equals('10:even'),
      );
      expect(
        _runSync(
          () => exB10ClampAndParity(3, 0, 10),
          () => solB10ClampAndParity(3, 0, 10),
        ),
        equals('3:odd'),
      );
    });

    test('B11: 可空字符串去空白长度', () {
      expect(
        _runSync(
          () => exB11SafeTrimmedLength(null),
          () => solB11SafeTrimmedLength(null),
        ),
        equals(0),
      );
      expect(
        _runSync(
          () => exB11SafeTrimmedLength('  hi  '),
          () => solB11SafeTrimmedLength('  hi  '),
        ),
        equals(2),
      );
    });

    test('B12: 展示名三级空安全降级', () {
      expect(
        _runSync(
          () => exB12ResolveDisplayName('  ', 'Alice'),
          () => solB12ResolveDisplayName('  ', 'Alice'),
        ),
        equals('Alice'),
      );
      expect(
        _runSync(
          () => exB12ResolveDisplayName(null, null),
          () => solB12ResolveDisplayName(null, null),
        ),
        equals('Anonymous'),
      );
    });

    test('B13: 配置 Map 空值安全兜底', () {
      final Map<String, String?> cfg = <String, String?>{
        'host': 'localhost',
        'port': null,
      };
      expect(
        _runSync(
          () => exB13GetConfigValue(cfg, 'port', '8080'),
          () => solB13GetConfigValue(cfg, 'port', '8080'),
        ),
        equals('8080'),
      );
      expect(
        _runSync(
          () => exB13GetConfigValue(cfg, 'host', '127.0.0.1'),
          () => solB13GetConfigValue(cfg, 'host', '127.0.0.1'),
        ),
        equals('localhost'),
      );
    });

    test('B14: Object? 类型提升描述', () {
      expect(
        _runSync(
          () => exB14DescribeObject(null),
          () => solB14DescribeObject(null),
        ),
        'null',
      );
      expect(
        _runSync(() => exB14DescribeObject(5), () => solB14DescribeObject(5)),
        'int:10',
      );
      expect(
        _runSync(
          () => exB14DescribeObject('abc'),
          () => solB14DescribeObject('abc'),
        ),
        'str:3',
      );
      expect(
        _runSync(
          () => exB14DescribeObject(true),
          () => solB14DescribeObject(true),
        ),
        'bool:true',
      );
      expect(
        _runSync(
          () => exB14DescribeObject(3.14),
          () => solB14DescribeObject(3.14),
        ),
        'other',
      );
    });

    test('B15: 合法整数字符串求和', () {
      expect(
        _runSync(
          () => exB15SumValidInts(<String>['10', 'abc', '-3', '7']),
          () => solB15SumValidInts(<String>['10', 'abc', '-3', '7']),
        ),
        equals(14),
      );
    });

    test('B16: switch 表达式成绩分级', () {
      expect(
        _runSync(() => exB16GradeScore(95), () => solB16GradeScore(95)),
        'A',
      );
      expect(
        _runSync(() => exB16GradeScore(82), () => solB16GradeScore(82)),
        'B',
      );
      expect(
        _runSync(() => exB16GradeScore(71), () => solB16GradeScore(71)),
        'C',
      );
      expect(
        _runSync(() => exB16GradeScore(60), () => solB16GradeScore(60)),
        'D',
      );
      expect(
        _runSync(() => exB16GradeScore(40), () => solB16GradeScore(40)),
        'F',
      );
      expect(
        _runSync(() => exB16GradeScore(120), () => solB16GradeScore(120)),
        'INVALID',
      );
    });

    test('B17: FizzBuzz 序列', () {
      expect(
        _runSync(() => exB17FizzBuzz(5), () => solB17FizzBuzz(5)),
        equals(<String>['1', '2', 'Fizz', '4', 'Buzz']),
      );
    });

    test('B18: 整数各位数字之和', () {
      expect(
        _runSync(() => exB18SumDigits(-1234), () => solB18SumDigits(-1234)),
        equals(10),
      );
    });

    test('B19: 跳过负数遇 0 终止求和', () {
      expect(
        _runSync(
          () => exB19SumUntilZero(<int>[3, -2, 5, 0, 100]),
          () => solB19SumUntilZero(<int>[3, -2, 5, 0, 100]),
        ),
        equals(8),
      );
    });

    test('B20: 可空列表首尾元素求和', () {
      expect(
        _runSync(
          () => exB20FirstPlusLast(null),
          () => solB20FirstPlusLast(null),
        ),
        isNull,
      );
      expect(
        _runSync(
          () => exB20FirstPlusLast(<int>[4, 9, 6]),
          () => solB20FirstPlusLast(<int>[4, 9, 6]),
        ),
        equals(10),
      );
    });

    test('B21: 可选位置参数文本重复', () {
      expect(
        _runSync(() => exB21RepeatText('hi'), () => solB21RepeatText('hi')),
        equals('hi-hi'),
      );
      expect(
        _runSync(
          () => exB21RepeatText('a', 3, ','),
          () => solB21RepeatText('a', 3, ','),
        ),
        equals('a,a,a'),
      );
    });

    test('B22: 命名参数价格格式化', () {
      expect(
        _runSync(
          () => exB22FormatPrice(amount: 19.5, currency: r'$', showSign: true),
          () => solB22FormatPrice(amount: 19.5, currency: r'$', showSign: true),
        ),
        equals(r'+$19.50'),
      );
    });

    test('B23: 摄氏度转华氏度箭头函数', () {
      expect(
        _runSync(
          () => exB23CelsiusToFahrenheit(100),
          () => solB23CelsiusToFahrenheit(100),
        ),
        closeTo(212.0, 1e-6),
      );
    });

    test('B24: 闭包步进计数器', () {
      final int Function() counter = _runSync(
        () => exB24CreateCounter(start: 10, step: 5),
        () => solB24CreateCounter(start: 10, step: 5),
      );
      expect(counter(), equals(15));
      expect(counter(), equals(20));
    });

    test('B25: 高阶函数整数映射', () {
      expect(
        _runSync(
          () => exB25MapInts(<int>[1, 2, 3], (int x) => x * x),
          () => solB25MapInts(<int>[1, 2, 3], (int x) => x * x),
        ),
        equals(<int>[1, 4, 9]),
      );
    });

    test('B26: 函数复合 f(g(x))', () {
      final int Function(int) composed = _runSync(
        () => exB26Compose((int x) => x * 2, (int x) => x + 3),
        () => solB26Compose((int x) => x * 2, (int x) => x + 3),
      );
      expect(composed(4), equals(14));
    });

    test('B27: 闭包区间判定器', () {
      final bool Function(int) inRange = _runSync(
        () => exB27RangeChecker(1, 10),
        () => solB27RangeChecker(1, 10),
      );
      expect(inRange(5), isTrue);
      expect(inRange(11), isFalse);
    });

    test('B28: 高阶字符串过滤', () {
      expect(
        _runSync(
          () => exB28FilterStrings(<String>[
            'dart',
            'java',
            'go',
          ], (String s) => s.length == 4),
          () => solB28FilterStrings(<String>[
            'dart',
            'java',
            'go',
          ], (String s) => s.length == 4),
        ),
        equals(<String>['dart', 'java']),
      );
    });

    test('B29: 递归阶乘与非法负数校验', () {
      expect(
        _runSync(() => exB29Factorial(5), () => solB29Factorial(5)),
        equals(120),
      );
      expect(
        () => _runSync(() => exB29Factorial(-1), () => solB29Factorial(-1)),
        throwsArgumentError,
      );
    });

    test('B30: 闭包记忆化缓存', () {
      int calls = 0;
      final int Function(int) memo = _runSync(
        () => exB30Memoize((int x) {
          calls++;
          return x * 10;
        }),
        () => solB30Memoize((int x) {
          calls++;
          return x * 10;
        }),
      );
      expect(memo(3), equals(30));
      expect(memo(3), equals(30));
      expect(calls, equals(1));
    });
  });

  group('Intermediate 练习自动验证（I01 ~ I30）', () {
    const List<Product> sampleProducts = <Product>[
      Product(
        id: 'p1',
        name: 'Keyboard',
        category: 'Tech',
        price: 120,
        inStock: true,
      ),
      Product(
        id: 'p2',
        name: 'Mouse',
        category: 'Tech',
        price: 45,
        inStock: true,
      ),
      Product(
        id: 'p3',
        name: 'Desk',
        category: 'Office',
        price: 300,
        inStock: false,
      ),
      Product(
        id: 'p4',
        name: 'Notebook',
        category: 'Office',
        price: 15,
        inStock: true,
      ),
    ];

    test('I01: Collection-if 与空感知展开构建菜单', () {
      expect(
        _runSync(
          () => exI01BuildMenu(isAdmin: true, extraItems: <String>['Profile']),
          () => solI01BuildMenu(isAdmin: true, extraItems: <String>['Profile']),
        ),
        equals(<String>['Home', 'Profile', 'AdminPanel', 'Logout']),
      );
    });

    test('I02: 偶数乘 10 转字符串', () {
      expect(
        _runSync(
          () => exI02EvenTimesTenStrings(<int>[1, 2, 3, 4]),
          () => solI02EvenTimesTenStrings(<int>[1, 2, 3, 4]),
        ),
        equals(<String>['20', '40']),
      );
    });

    test('I03: 保序去重差集', () {
      expect(
        _runSync(
          () => exI03UniqueDiff(<String>['a', 'b', 'a', 'c'], <String>['b']),
          () => solI03UniqueDiff(<String>['a', 'b', 'a', 'c'], <String>['b']),
        ),
        equals(<String>['a', 'c']),
      );
    });

    test('I04: 词频统计', () {
      expect(
        _runSync(
          () => exI04WordFrequency(<String>['Dart', ' dart ', '', 'Java']),
          () => solI04WordFrequency(<String>['Dart', ' dart ', '', 'Java']),
        ),
        equals(<String, int>{'dart': 2, 'java': 1}),
      );
    });

    test('I05: 商品过滤与价格升序排序', () {
      expect(
        _runSync(
          () => exI05FilterAndSortProductNames(sampleProducts, 150),
          () => solI05FilterAndSortProductNames(sampleProducts, 150),
        ),
        equals(<String>['Notebook', 'Mouse', 'Keyboard']),
      );
    });

    test('I06: 有库存商品总价 fold 归约', () {
      expect(
        _runSync(
          () => exI06TotalInStockPrice(sampleProducts),
          () => solI06TotalInStockPrice(sampleProducts),
        ),
        closeTo(180.0, 1e-6),
      );
    });

    test('I07: 按分类分组商品名', () {
      expect(
        _runSync(
          () => exI07GroupProductNamesByCategory(sampleProducts),
          () => solI07GroupProductNamesByCategory(sampleProducts),
        ),
        equals(<String, List<String>>{
          'Tech': <String>['Keyboard', 'Mouse'],
          'Office': <String>['Desk', 'Notebook'],
        }),
      );
    });

    test('I08: 二维数组拍平去重排序', () {
      expect(
        _runSync(
          () => exI08FlattenUniqueSorted(<List<int>>[
            <int>[3, 1],
            <int>[2, 1],
          ]),
          () => solI08FlattenUniqueSorted(<List<int>>[
            <int>[3, 1],
            <int>[2, 1],
          ]),
        ),
        equals(<int>[1, 2, 3]),
      );
    });

    test('I09: 配置 Map 合并与剔除空值', () {
      expect(
        _runSync(
          () => exI09MergeConfig(
            <String, String>{'a': '1', 'b': '2'},
            <String, String>{'b': '', 'c': '3'},
          ),
          () => solI09MergeConfig(
            <String, String>{'a': '1', 'b': '2'},
            <String, String>{'b': '', 'c': '3'},
          ),
        ),
        equals(<String, String>{'a': '1', 'c': '3'}),
      );
    });

    test('I10: every / any 库存标记检测', () {
      expect(
        _runSync(
          () => exI10CheckInventoryFlags(sampleProducts),
          () => solI10CheckInventoryFlags(sampleProducts),
        ),
        equals(<String, bool>{'allInStock': false, 'hasExpensive': true}),
      );
    });

    test('I11: 命名工厂构造解析 Person', () {
      expect(
        _runSync(
          () => exI11ParsePersonLabel('Tom:28'),
          () => solI11ParsePersonLabel('Tom:28'),
        ),
        equals('Tom (28)'),
      );
      expect(
        _runSync(
          () => exI11ParsePersonLabel('bad'),
          () => solI11ParsePersonLabel('bad'),
        ),
        equals('INVALID'),
      );
    });

    test('I12: 初始化列表计算矩形指标', () {
      expect(
        _runSync(
          () => exI12RectangleMetrics(4, 5),
          () => solI12RectangleMetrics(4, 5),
        ),
        equals('area=20,perimeter=18'),
      );
    });

    test('I13: 继承与多态薪资计算', () {
      expect(
        _runSync(
          () => exI13CalculatePayroll(
            type: 'fulltime',
            baseSalary: 10000,
            bonus: 2500,
          ),
          () => solI13CalculatePayroll(
            type: 'fulltime',
            baseSalary: 10000,
            bonus: 2500,
          ),
        ),
        closeTo(12500.0, 1e-6),
      );
      expect(
        _runSync(
          () => exI13CalculatePayroll(
            type: 'contractor',
            baseSalary: 200,
            hours: 80,
          ),
          () => solI13CalculatePayroll(
            type: 'contractor',
            baseSalary: 200,
            hours: 80,
          ),
        ),
        closeTo(16000.0, 1e-6),
      );
    });

    test('I14: 抽象类通知分发', () {
      expect(
        _runSync(
          () => exI14SendNotification('email', 'a@b.com', 'hi'),
          () => solI14SendNotification('email', 'a@b.com', 'hi'),
        ),
        equals('[EMAIL] to a@b.com: hi'),
      );
    });

    test('I15: 隐式接口文本策略', () {
      expect(
        _runSync(
          () => exI15ApplyTextStrategy('abc', 'upper'),
          () => solI15ApplyTextStrategy('abc', 'upper'),
        ),
        equals('ABC'),
      );
      expect(
        _runSync(
          () => exI15ApplyTextStrategy('abc', 'reverse'),
          () => solI15ApplyTextStrategy('abc', 'reverse'),
        ),
        equals('cba'),
      );
    });

    test('I16: Mixin 多能力组合日志', () {
      expect(
        _runSync(
          () => exI16ComposeWithMixins('ok', <String>['timestamp', 'audit']),
          () => solI16ComposeWithMixins('ok', <String>['timestamp', 'audit']),
        ),
        equals('[TS][AUDIT] ok'),
      );
    });

    test('I17: factory 缓存实例去重计数', () {
      expect(
        _runSync(
          () => exI17CountCachedLoggers(<String>['api', 'db', 'api']),
          () => solI17CountCachedLoggers(<String>['api', 'db', 'api']),
        ),
        equals(2),
      );
    });

    test('I18: Getter/Setter 账户余额守卫', () {
      expect(
        _runSync(
          () => exI18SimulateAccount(100, <double>[50, -200, -30]),
          () => solI18SimulateAccount(100, <double>[50, -200, -30]),
        ),
        closeTo(120.0, 1e-6),
      );
    });

    test('I19: 增强枚举 HttpStatus 描述', () {
      expect(
        _runSync(
          () => exI19DescribeHttpStatus(200),
          () => solI19DescribeHttpStatus(200),
        ),
        equals('200 OK (SUCCESS)'),
      );
      expect(
        _runSync(
          () => exI19DescribeHttpStatus(404),
          () => solI19DescribeHttpStatus(404),
        ),
        equals('404 Not Found (CLIENT_ERROR)'),
      );
    });

    test('I20: String 扩展方法标题化', () {
      expect(
        _runSync(
          () => exI20ToTitleCase('hello   dart world'),
          () => solI20ToTitleCase('hello   dart world'),
        ),
        equals('Hello Dart World'),
      );
    });

    test('I21: 泛型分页切片', () {
      final PageResult<int> page = _runSync(
        () => exI21Paginate<int>(<int>[1, 2, 3, 4, 5], page: 2, pageSize: 2),
        () => solI21Paginate<int>(<int>[1, 2, 3, 4, 5], page: 2, pageSize: 2),
      );
      expect(page.items, equals(<int>[3, 4]));
      expect(page.total, equals(5));
    });

    test('I22: 泛型上界求最大值', () {
      expect(
        _runSync(
          () => exI22FindMax<String>(<String>['apple', 'pear', 'banana']),
          () => solI22FindMax<String>(<String>['apple', 'pear', 'banana']),
        ),
        equals('pear'),
      );
      expect(
        _runSync(
          () => exI22FindMax<int>(<int>[]),
          () => solI22FindMax<int>(<int>[]),
        ),
        isNull,
      );
    });

    test('I23: 匿名命名 Record 统计 min/max/avg', () {
      final ({int min, int max, double avg}) stats = _runSync(
        () => exI23ComputeStats(<int>[2, 4, 6]),
        () => solI23ComputeStats(<int>[2, 4, 6]),
      );
      expect(stats.min, equals(2));
      expect(stats.max, equals(6));
      expect(stats.avg, closeTo(4.0, 1e-6));
    });

    test('I24: Map 模式匹配与 when 守卫', () {
      expect(
        _runSync(
          () => exI24MatchUserRole(<String, Object?>{
            'role': 'admin',
            'name': 'Root',
          }),
          () => solI24MatchUserRole(<String, Object?>{
            'role': 'admin',
            'name': 'Root',
          }),
        ),
        equals('ADMIN:Root'),
      );
      expect(
        _runSync(
          () => exI24MatchUserRole(<String, Object?>{
            'role': 'user',
            'name': 'Bob',
            'age': 20,
          }),
          () => solI24MatchUserRole(<String, Object?>{
            'role': 'user',
            'name': 'Bob',
            'age': 20,
          }),
        ),
        equals('ADULT:Bob'),
      );
      expect(
        _runSync(
          () => exI24MatchUserRole(<String, Object?>{
            'role': 'user',
            'name': 'Kid',
            'age': 12,
          }),
          () => solI24MatchUserRole(<String, Object?>{
            'role': 'user',
            'name': 'Kid',
            'age': 12,
          }),
        ),
        equals('MINOR:Kid'),
      );
    });

    test('I25: sealed Shape 穷尽面积计算', () {
      expect(
        _runSync(
          () => exI25ShapeArea(const Circle(2)),
          () => solI25ShapeArea(const Circle(2)),
        ),
        closeTo(4 * math.pi, 1e-6),
      );
      expect(
        _runSync(
          () => exI25ShapeArea(const Rectangle(3, 4)),
          () => solI25ShapeArea(const Rectangle(3, 4)),
        ),
        closeTo(12.0, 1e-6),
      );
    });

    test('I26: 级联构建有序查询串', () {
      expect(
        _runSync(
          () => exI26BuildQueryString(<String, String>{'b': '2', 'a': '1'}),
          () => solI26BuildQueryString(<String, String>{'b': '2', 'a': '1'}),
        ),
        equals('a=1&b=2'),
      );
    });

    test('I27: 精确异常捕获 on Type catch', () {
      expect(
        _runSync(
          () => exI27SafeExecute(
            () => throw const AppException('E403', 'denied'),
          ),
          () => solI27SafeExecute(
            () => throw const AppException('E403', 'denied'),
          ),
        ),
        equals('APP_ERR:E403'),
      );
      expect(
        _runSync(
          () => exI27SafeExecute(() => throw const FormatException('bad')),
          () => solI27SafeExecute(() => throw const FormatException('bad')),
        ),
        equals('FORMAT_ERR'),
      );
    });

    test('I28: async/await 串行聚合', () async {
      final String summary = await _runAsync(
        () => exI28LoadUserSummary(() async => 'Tom', (String _) async => 99),
        () => solI28LoadUserSummary(() async => 'Tom', (String _) async => 99),
      );
      expect(summary, equals('Tom:99'));
    });

    test('I29: async* 倒计时流', () async {
      final List<int> ticks = await _runStream(
        () => exI29CountdownStream(3),
        () => solI29CountdownStream(3),
      ).toList();
      expect(ticks, equals(<int>[3, 2, 1]));
    });

    test('I30: Stream 过滤映射求和', () async {
      final int sum = await _runAsync(
        () => exI30SumDoubledPositiveEvens(
          Stream<int>.fromIterable(<int>[-2, 1, 2, 3, 4]),
        ),
        () => solI30SumDoubledPositiveEvens(
          Stream<int>.fromIterable(<int>[-2, 1, 2, 3, 4]),
        ),
      );
      expect(sum, equals(12));
    });
  });

  group('Advanced 练习自动验证（A01 ~ A25）', () {
    test('A01: Future.wait 并发有序执行', () async {
      final List<int> results = await _runAsync(
        () => exA01RunAllParallel<int>(<Future<int> Function()>[
          () async => 1,
          () async => 2,
          () async => 3,
        ]),
        () => solA01RunAllParallel<int>(<Future<int> Function()>[
          () async => 1,
          () async => 2,
          () async => 3,
        ]),
      );
      expect(results, equals(<int>[1, 2, 3]));
    });

    test('A02: 异步失败重试机制', () async {
      int tries = 0;
      final String res = await _runAsync(
        () => exA02RetryAsync<String>(() async {
          tries++;
          if (tries < 3) throw StateError('transient');
          return 'ok';
        }, maxRetries: 3),
        () => solA02RetryAsync<String>(() async {
          tries++;
          if (tries < 3) throw StateError('transient');
          return 'ok';
        }, maxRetries: 3),
      );
      expect(res, equals('ok'));
    });

    test('A03: 超时降级兜底', () async {
      final String res = await _runAsync(
        () => exA03WithTimeoutFallback<String>(
          () => Future<String>.delayed(
            const Duration(milliseconds: 80),
            () => 'slow',
          ),
          timeout: const Duration(milliseconds: 10),
          fallbackValue: 'cached',
        ),
        () => solA03WithTimeoutFallback<String>(
          () => Future<String>.delayed(
            const Duration(milliseconds: 80),
            () => 'slow',
          ),
          timeout: const Duration(milliseconds: 10),
          fallbackValue: 'cached',
        ),
      );
      expect(res, equals('cached'));
    });

    test('A04: 并发上限控制执行器', () async {
      int active = 0;
      int peak = 0;
      List<Future<int> Function()> makeTasks() =>
          List<Future<int> Function()>.generate(
            6,
            (int i) => () async {
              active++;
              if (active > peak) peak = active;
              await Future<void>.delayed(const Duration(milliseconds: 5));
              active--;
              return i * 10;
            },
          );

      final List<int> out = await _runAsync(
        () => exA04RunWithConcurrencyLimit<int>(makeTasks(), maxConcurrency: 2),
        () =>
            solA04RunWithConcurrencyLimit<int>(makeTasks(), maxConcurrency: 2),
      );
      expect(out, equals(<int>[0, 10, 20, 30, 40, 50]));
      expect(peak, lessThanOrEqualTo(2));
    });

    test('A05: 广播流多订阅者事件分发', () async {
      final ({List<String> infos, List<String> errors}) dispatched =
          await _runAsync(
            () => exA05DispatchBroadcastEvents(<String>[
              'INFO:a',
              'ERROR:b',
              'INFO:c',
            ]),
            () => solA05DispatchBroadcastEvents(<String>[
              'INFO:a',
              'ERROR:b',
              'INFO:c',
            ]),
          );
      expect(dispatched.infos, equals(<String>['INFO:a', 'INFO:c']));
      expect(dispatched.errors, equals(<String>['ERROR:b']));
    });

    test('A06: StreamTransformer 分批缓冲', () async {
      final List<List<int>> batches = await _runStream(
        () =>
            exA06BatchStream(Stream<int>.fromIterable(<int>[1, 2, 3, 4, 5]), 2),
        () => solA06BatchStream(
          Stream<int>.fromIterable(<int>[1, 2, 3, 4, 5]),
          2,
        ),
      ).toList();
      expect(
        batches,
        equals(<List<int>>[
          <int>[1, 2],
          <int>[3, 4],
          <int>[5],
        ]),
      );
    });

    test('A07: 连续去重流转换', () async {
      final List<int> deduped = await _runStream(
        () => exA07DistinctConsecutive<int>(
          Stream<int>.fromIterable(<int>[1, 1, 2, 2, 2, 1]),
        ),
        () => solA07DistinctConsecutive<int>(
          Stream<int>.fromIterable(<int>[1, 1, 2, 2, 2, 1]),
        ),
      ).toList();
      expect(deduped, equals(<int>[1, 2, 1]));
    });

    test('A08: Isolate.run 后台质数计算', () async {
      final int count = await _runAsync(
        () => exA08CountPrimesInIsolate(100),
        () => solA08CountPrimesInIsolate(100),
      );
      expect(count, equals(25));
    });

    test('A09: Callable Class 阶梯折扣', () {
      expect(
        _runSync(
          () => exA09ApplyTieredDiscounts(<double>[50, 200, 600]),
          () => solA09ApplyTieredDiscounts(<double>[50, 200, 600]),
        ),
        equals(<double>[50.0, 180.0, 480.0]),
      );
    });

    test('A10: Extension Type 零开销金额分计算', () {
      expect(
        _runSync(
          () => exA10FormatTotalCents(<Cents>[
            const Cents(1250),
            const Cents(750),
          ], discount: const Cents(500)),
          () => solA10FormatTotalCents(<Cents>[
            const Cents(1250),
            const Cents(750),
          ], discount: const Cents(500)),
        ),
        equals('¥15.00'),
      );
    });

    test('A11 & A12: UserDto JSON 双向编解码', () {
      const String jsonText =
          '{"id":1,"name":"Alice","email":"a@b.com","age":30,"roles":["admin"]}';
      final UserDto dto = _runSync(
        () => exA11ParseUserDto(jsonText),
        () => solA11ParseUserDto(jsonText),
      );
      expect(dto.id, equals(1));
      expect(dto.roles, equals(<String>['admin']));

      final Map<String, Object?> map = _runSync(
        () => exA12UserDtoToJson(
          const UserDto(id: 2, name: 'Bob', email: 'b@c.com'),
        ),
        () => solA12UserDtoToJson(
          const UserDto(id: 2, name: 'Bob', email: 'b@c.com'),
        ),
      );
      expect(map.containsKey('age'), isFalse);
      expect(map['name'], equals('Bob'));
    });

    test('A13: 嵌套订单 JSON 解析', () {
      const String raw =
          '{"orderId":"O1","userId":"U1","status":"paid","items":[{"sku":"K1","quantity":2,"unitPrice":50}]}';
      final OrderModel order = _runSync(
        () => exA13ParseOrderModel(raw),
        () => solA13ParseOrderModel(raw),
      );
      expect(order.orderId, equals('O1'));
      expect(order.totalAmount, closeTo(100.0, 1e-6));
    });

    test('A14: 洋葱模型 HTTP 拦截器链', () async {
      final List<String> trace = <String>[];
      final MockHttpResponse resp = await _runAsync(
        () => exA14ExecuteWithInterceptors(
          const MockHttpRequest(method: 'GET', path: '/orders'),
          <
            Future<MockHttpResponse> Function(
              MockHttpRequest,
              Future<MockHttpResponse> Function(MockHttpRequest),
            )
          >[
            (
              MockHttpRequest req,
              Future<MockHttpResponse> Function(MockHttpRequest) next,
            ) async {
              trace.add('before');
              final MockHttpResponse r = await next(
                req.copyWith(
                  headers: <String, String>{...req.headers, 'X-Auth': 'token'},
                ),
              );
              trace.add('after');
              return r;
            },
          ],
          (MockHttpRequest req) async {
            trace.add('send:${req.headers['X-Auth']}');
            return const MockHttpResponse(statusCode: 200, body: 'OK');
          },
        ),
        () => solA14ExecuteWithInterceptors(
          const MockHttpRequest(method: 'GET', path: '/orders'),
          <
            Future<MockHttpResponse> Function(
              MockHttpRequest,
              Future<MockHttpResponse> Function(MockHttpRequest),
            )
          >[
            (
              MockHttpRequest req,
              Future<MockHttpResponse> Function(MockHttpRequest) next,
            ) async {
              trace.add('before');
              final MockHttpResponse r = await next(
                req.copyWith(
                  headers: <String, String>{...req.headers, 'X-Auth': 'token'},
                ),
              );
              trace.add('after');
              return r;
            },
          ],
          (MockHttpRequest req) async {
            trace.add('send:${req.headers['X-Auth']}');
            return const MockHttpResponse(statusCode: 200, body: 'OK');
          },
        ),
      );
      expect(resp.statusCode, equals(200));
      expect(trace, equals(<String>['before', 'send:token', 'after']));
    });

    test('A15: 带确定性时钟的 TTL 缓存加载器', () async {
      DateTime now = DateTime(2026, 1, 1, 12, 0, 0);
      int loads = 0;
      final Future<String> Function(String) cached = _runSync(
        () => exA15CreateTtlCacheLoader<String, String>(
          loader: (String k) async {
            loads++;
            return '$k#$loads';
          },
          ttl: const Duration(seconds: 10),
          clock: () => now,
        ),
        () => solA15CreateTtlCacheLoader<String, String>(
          loader: (String k) async {
            loads++;
            return '$k#$loads';
          },
          ttl: const Duration(seconds: 10),
          clock: () => now,
        ),
      );
      expect(await cached('k1'), equals('k1#1'));
      now = now.add(const Duration(seconds: 5));
      expect(await cached('k1'), equals('k1#1'));
      now = now.add(const Duration(seconds: 10));
      expect(await cached('k1'), equals('k1#2'));
    });

    test('A16: 在途请求合并（In-Flight Deduplication）', () async {
      int loads = 0;
      final Future<String> Function(String) dedup = _runSync(
        () => exA16DeduplicateInFlight<String, String>((String k) async {
          loads++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return 'val:$k';
        }),
        () => solA16DeduplicateInFlight<String, String>((String k) async {
          loads++;
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return 'val:$k';
        }),
      );
      final List<String> res = await Future.wait<String>(<Future<String>>[
        dedup('user_1'),
        dedup('user_1'),
      ]);
      expect(res, equals(<String>['val:user_1', 'val:user_1']));
      expect(loads, equals(1));
    });

    test('A17: 用户有效消费金额聚合', () {
      final List<OrderModel> orders = <OrderModel>[
        const OrderModel(
          orderId: '1',
          userId: 'u1',
          status: 'paid',
          items: <OrderItem>[OrderItem(sku: 'a', quantity: 2, unitPrice: 15.5)],
        ),
        const OrderModel(
          orderId: '2',
          userId: 'u1',
          status: 'cancelled',
          items: <OrderItem>[OrderItem(sku: 'b', quantity: 1, unitPrice: 99)],
        ),
      ];
      expect(
        _runSync(
          () => exA17AggregateUserSpend(orders),
          () => solA17AggregateUserSpend(orders),
        ),
        equals(<String, double>{'u1': 31.0}),
      );
    });

    test('A18: LRU 缓存模拟', () {
      final List<String> ops = <String>[
        'PUT:a:1',
        'PUT:b:2',
        'GET:a',
        'PUT:c:3',
        'GET:b',
        'GET:c',
      ];
      expect(
        _runSync(
          () => exA18SimulateLruCache(2, ops),
          () => solA18SimulateLruCache(2, ops),
        ),
        equals(<String>['1', 'MISS', '3']),
      );
    });

    test('A19 & A20: Sealed 订单状态机转移与事件重放', () {
      final OrderState paid = _runSync(
        () => exA19OrderTransition(
          const OrderPending('O1'),
          const PayOrderEvent('TX1'),
        ),
        () => solA19OrderTransition(
          const OrderPending('O1'),
          const PayOrderEvent('TX1'),
        ),
      );
      expect(paid, isA<OrderPaid>());

      final List<OrderState> history = _runSync(
        () =>
            exA20ReplayOrderEvents(const OrderPending('O1'), const <OrderEvent>[
              PayOrderEvent('TX1'),
              ShipOrderEvent('SF001'),
              DeliverOrderEvent(),
            ]),
        () => solA20ReplayOrderEvents(
          const OrderPending('O1'),
          const <OrderEvent>[
            PayOrderEvent('TX1'),
            ShipOrderEvent('SF001'),
            DeliverOrderEvent(),
          ],
        ),
      );
      expect(history.length, equals(4));
      expect(history.last, isA<OrderDelivered>());
    });

    test('A21: 模拟 Flutter WidgetSpec 树构建', () {
      final WidgetSpec spec = _runSync(
        () => exA21BuildCardWidgetSpec(
          title: '待办',
          subtitle: '今日',
          items: <String>['学 Dart', '学 Flutter'],
        ),
        () => solA21BuildCardWidgetSpec(
          title: '待办',
          subtitle: '今日',
          items: <String>['学 Dart', '学 Flutter'],
        ),
      );
      expect(spec.type, equals('Column'));
      expect(spec.children.length, equals(4));
    });

    test('A22: 不可变 ProfileUiState 更新与显式清空 bio', () {
      const ProfileUiState init = ProfileUiState(
        username: 'haitao',
        followers: 10,
        isFollowing: false,
        bio: 'Java Dev',
      );
      final ProfileUiState updated = _runSync(
        () => exA22UpdateProfileState(init, toggleFollow: true, clearBio: true),
        () =>
            solA22UpdateProfileState(init, toggleFollow: true, clearBio: true),
      );
      expect(updated.isFollowing, isTrue);
      expect(updated.followers, equals(11));
      expect(updated.bio, isNull);
    });

    test('A23: Sealed UiAsyncState 四态渲染', () {
      expect(
        _runSync(
          () => exA23RenderAsyncList(const UiLoading<List<String>>()),
          () => solA23RenderAsyncList(const UiLoading<List<String>>()),
        ),
        equals('LOADING'),
      );
      expect(
        _runSync(
          () => exA23RenderAsyncList(const UiData<List<String>>(<String>[])),
          () => solA23RenderAsyncList(const UiData<List<String>>(<String>[])),
        ),
        equals('EMPTY'),
      );
      expect(
        _runSync(
          () => exA23RenderAsyncList(
            const UiData<List<String>>(<String>['A', 'B']),
          ),
          () => solA23RenderAsyncList(
            const UiData<List<String>>(<String>['A', 'B']),
          ),
        ),
        equals('DATA:A,B'),
      );
    });

    test('A24: 购物车实时总额累加流（下限钳制为 0）', () async {
      final List<double> totals = await _runStream(
        () => exA24RunningCartTotal(
          Stream<double>.fromIterable(<double>[50, -80, 30]),
        ),
        () => solA24RunningCartTotal(
          Stream<double>.fromIterable(<double>[50, -80, 30]),
        ),
      ).toList();
      expect(totals, equals(<double>[50.0, 0.0, 30.0]));
    });

    test('A25: Flutter 回调与单向数据流状态提升', () {
      final List<List<int>> snapshots = <List<int>>[];
      final List<int> finalSelected = _runSync(
        () => exA25SimulateStateLifting(
          initialSelected: <int>{2},
          tappedIndices: <int>[1, 2, 3],
          onChanged: snapshots.add,
        ),
        () => solA25SimulateStateLifting(
          initialSelected: <int>{2},
          tappedIndices: <int>[1, 2, 3],
          onChanged: snapshots.add,
        ),
      );
      expect(finalSelected, equals(<int>[1, 3]));
      expect(
        snapshots,
        equals(<List<int>>[
          <int>[1, 2],
          <int>[1],
          <int>[1, 3],
        ]),
      );
    });
  });

  group('核心教学模块冒烟验证', () {
    test('各代表性模块 Demo 均可正常执行无异常', () async {
      expect(() => basic_variables.runVariablesDemo(), returnsNormally);
      expect(() => adv_sealed.runSealedClassDemo(), returnsNormally);
      expect(() => flt_widget.runWidgetDataModelDemo(), returnsNormally);
      await flt_future.runFutureDataLoadingDemo();
    });
  });
}
