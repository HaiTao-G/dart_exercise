/// 初级练习 Part 1（B01 ~ B10）：变量、final/const、数据类型、运算符与字符串。
///
/// 请完成以下每个函数的实现，然后使用 `dart test` 检验作答结果。
library;

/// 题目编号：B01
/// 知识点：String 字符串方法（trim、插值）
/// 题目描述：去除姓名首尾空白字符，返回问候语 `'Hello, <name>!'`。若去除空白后为空字符串，返回 `'Hello, Guest!'`。
/// 输入输出要求：
/// - 输入：`String rawName`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB01TrimAndGreet('  Tom ') == 'Hello, Tom!'`
/// - `exB01TrimAndGreet('   ') == 'Hello, Guest!'`
String exB01TrimAndGreet(String rawName) {
  throw UnimplementedError('B01 尚未作答');
}

/// 题目编号：B02
/// 知识点：整数除法 `~/` 与取模 `%`
/// 题目描述：将给定的总秒数转换为 `'MM:SS'` 格式（分钟与秒数均补零至至少两位）。
/// 输入输出要求：
/// - 输入：`int totalSeconds`（非负整数）
/// - 输出：`String`
/// 参考测试用例：
/// - `exB02FormatDuration(65) == '01:05'`
/// - `exB02FormatDuration(3605) == '60:05'`
String exB02FormatDuration(int totalSeconds) {
  throw UnimplementedError('B02 尚未作答');
}

/// 题目编号：B03
/// 知识点：`num` / `double` 数值计算与 `toStringAsFixed`
/// 题目描述：根据体重（kg）和身高（m）计算 BMI 指数（`weight / (height * height)`），保留两位小数返回字符串。
/// 输入输出要求：
/// - 输入：`double weightKg`, `double heightMeters`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB03FormatBmi(70.0, 1.75) == '22.86'`
String exB03FormatBmi(double weightKg, double heightMeters) {
  throw UnimplementedError('B03 尚未作答');
}

/// 题目编号：B04
/// 知识点：`const` 编译期常量与字符串模板
/// 题目描述：使用编译期常量税率 `0.13` 计算含税总价（`price * (1 + taxRate)`），四舍五入保留两位小数并拼接人民币符号，如 `'¥113.00'`。
/// 输入输出要求：
/// - 输入：`double netPrice`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB04PriceWithTax(100.0) == '¥113.00'`
String exB04PriceWithTax(double netPrice) {
  throw UnimplementedError('B04 尚未作答');
}

/// 题目编号：B05
/// 知识点：布尔逻辑与闰年判断
/// 题目描述：判断给定年份是否为闰年（能被 4 整除且不能被 100 整除，或能被 400 整除）。
/// 输入输出要求：
/// - 输入：`int year`
/// - 输出：`bool`
/// 参考测试用例：
/// - `exB05IsLeapYear(2024) == true`
/// - `exB05IsLeapYear(1900) == false`
/// - `exB05IsLeapYear(2000) == true`
bool exB05IsLeapYear(int year) {
  throw UnimplementedError('B05 尚未作答');
}

/// 题目编号：B06
/// 知识点：字符串切片 `substring` 与拼接
/// 题目描述：对 11 位中国大陆手机号脱敏，隐藏中间 4 位为 `****`；若长度不足 7 位则原样返回。
/// 输入输出要求：
/// - 输入：`String phone`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB06MaskPhone('13812345678') == '138****5678'`
/// - `exB06MaskPhone('12345') == '12345'`
String exB06MaskPhone(String phone) {
  throw UnimplementedError('B06 尚未作答');
}

/// 题目编号：B07
/// 知识点：原始字符串 `r'...'` 与正则/字符串替换
/// 题目描述：将 Windows 风格路径中的反斜杠 `\` 全部替换为正斜杠 `/`，并去除末尾多余的 `/`（根路径 `/` 除外）。
/// 输入输出要求：
/// - 输入：`String path`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB07NormalizePath(r'C:\Users\Dev\') == 'C:/Users/Dev'`
/// - `exB07NormalizePath('/') == '/'`
String exB07NormalizePath(String path) {
  throw UnimplementedError('B07 尚未作答');
}

/// 题目编号：B08
/// 知识点：`StringBuffer` 高效字符串拼接与 `*` 重复运算符
/// 题目描述：生成高度为 `rows` 的居中星号金字塔，每行无尾随空格，各行之间用 `\n` 连接；若 `rows <= 0` 返回空字符串 `''`。
/// 输入输出要求：
/// - 输入：`int rows`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB08BuildPyramid(3) == '  *\n ***\n*****'`
String exB08BuildPyramid(int rows) {
  throw UnimplementedError('B08 尚未作答');
}

/// 题目编号：B09
/// 知识点：`int.tryParse` 与进制转换
/// 题目描述：解析十六进制颜色字符串（如 `'#FF00AA'` 或 `'FF00AA'`，不区分大小写）的整数值；若格式非法（长度非 6 位有效十六进制）则返回 `-1`。
/// 输入输出要求：
/// - 输入：`String hexColor`
/// - 输出：`int`
/// 参考测试用例：
/// - `exB09ParseHexColor('#FF00AA') == 0xFF00AA`
/// - `exB09ParseHexColor('ZZZZZZ') == -1`
int exB09ParseHexColor(String hexColor) {
  throw UnimplementedError('B09 尚未作答');
}

/// 题目编号：B10
/// 知识点：位运算与数值范围钳制 `clamp`
/// 题目描述：将输入整数 `value` 钳制在 `[minVal, maxVal]` 区间内，并判断钳制后的值是否为偶数（建议用位运算或取模），返回 `'<clamped>:even'` 或 `'<clamped>:odd'`。
/// 输入输出要求：
/// - 输入：`int value`, `int minVal`, `int maxVal`
/// - 输出：`String`
/// 参考测试用例：
/// - `exB10ClampAndParity(120, 0, 100) == '100:even'`
/// - `exB10ClampAndParity(-5, 1, 10) == '1:odd'`
String exB10ClampAndParity(int value, int minVal, int maxVal) {
  throw UnimplementedError('B10 尚未作答');
}
