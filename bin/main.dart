import 'dart:io';

import 'package:dart_exercise/01_basic/control_flow.dart' as basic_control_flow;
import 'package:dart_exercise/01_basic/data_types.dart' as basic_data_types;
import 'package:dart_exercise/01_basic/null_safety.dart' as basic_null_safety;
import 'package:dart_exercise/01_basic/operators.dart' as basic_operators;
import 'package:dart_exercise/01_basic/strings.dart' as basic_strings;
import 'package:dart_exercise/01_basic/type_conversion.dart'
    as basic_type_conversion;
import 'package:dart_exercise/01_basic/variables.dart' as basic_variables;
import 'package:dart_exercise/02_functions/arrow_functions.dart'
    as fn_arrow_functions;
import 'package:dart_exercise/02_functions/closures.dart' as fn_closures;
import 'package:dart_exercise/02_functions/function_basic.dart'
    as fn_function_basic;
import 'package:dart_exercise/02_functions/higher_order_functions.dart'
    as fn_higher_order;
import 'package:dart_exercise/02_functions/named_parameters.dart'
    as fn_named_parameters;
import 'package:dart_exercise/02_functions/optional_parameters.dart'
    as fn_optional_parameters;
import 'package:dart_exercise/03_collections/collection_if_for.dart'
    as col_if_for;
import 'package:dart_exercise/03_collections/collection_methods.dart'
    as col_methods;
import 'package:dart_exercise/03_collections/list.dart' as col_list;
import 'package:dart_exercise/03_collections/map.dart' as col_map;
import 'package:dart_exercise/03_collections/set.dart' as col_set;
import 'package:dart_exercise/03_collections/spread_operator.dart'
    as col_spread;
import 'package:dart_exercise/04_oop/abstract_class.dart' as oop_abstract;
import 'package:dart_exercise/04_oop/classes.dart' as oop_classes;
import 'package:dart_exercise/04_oop/constructors.dart' as oop_constructors;
import 'package:dart_exercise/04_oop/enums.dart' as oop_enums;
import 'package:dart_exercise/04_oop/extension_methods.dart' as oop_extensions;
import 'package:dart_exercise/04_oop/factory_constructor.dart' as oop_factory;
import 'package:dart_exercise/04_oop/getters_setters.dart' as oop_getters;
import 'package:dart_exercise/04_oop/inheritance.dart' as oop_inheritance;
import 'package:dart_exercise/04_oop/interfaces.dart' as oop_interfaces;
import 'package:dart_exercise/04_oop/mixins.dart' as oop_mixins;
import 'package:dart_exercise/05_advanced/cascade_operator.dart' as adv_cascade;
import 'package:dart_exercise/05_advanced/exception_handling.dart'
    as adv_exception;
import 'package:dart_exercise/05_advanced/generics.dart' as adv_generics;
import 'package:dart_exercise/05_advanced/isolates.dart' as adv_isolates;
import 'package:dart_exercise/05_advanced/patterns.dart' as adv_patterns;
import 'package:dart_exercise/05_advanced/records.dart' as adv_records;
import 'package:dart_exercise/05_advanced/sealed_class.dart' as adv_sealed;
import 'package:dart_exercise/05_advanced/typedef.dart' as adv_typedef;
import 'package:dart_exercise/06_async/async_await.dart' as async_await;
import 'package:dart_exercise/06_async/future_basic.dart' as async_future_basic;
import 'package:dart_exercise/06_async/future_chaining.dart'
    as async_future_chaining;
import 'package:dart_exercise/06_async/future_error.dart' as async_future_error;
import 'package:dart_exercise/06_async/future_wait.dart' as async_future_wait;
import 'package:dart_exercise/06_async/stream_basic.dart' as async_stream_basic;
import 'package:dart_exercise/06_async/stream_controller.dart'
    as async_stream_controller;
import 'package:dart_exercise/06_async/stream_transform.dart'
    as async_stream_transform;
import 'package:dart_exercise/07_language_features/annotations.dart'
    as feat_annotations;
import 'package:dart_exercise/07_language_features/callable_class.dart'
    as feat_callable;
import 'package:dart_exercise/07_language_features/extension_type.dart'
    as feat_extension_type;
import 'package:dart_exercise/07_language_features/import_export.dart'
    as feat_import_export;
import 'package:dart_exercise/07_language_features/library.dart'
    as feat_library;
import 'package:dart_exercise/08_practical/http_simulation.dart' as prac_http;
import 'package:dart_exercise/08_practical/json_serialization.dart'
    as prac_json;
import 'package:dart_exercise/08_practical/model_conversion.dart' as prac_model;
import 'package:dart_exercise/08_practical/repository_pattern.dart'
    as prac_repo;
import 'package:dart_exercise/08_practical/unit_test_demo.dart' as prac_test;
import 'package:dart_exercise/09_flutter_preparation/callback_practice.dart'
    as flt_callback;
import 'package:dart_exercise/09_flutter_preparation/future_data_loading.dart'
    as flt_future;
import 'package:dart_exercise/09_flutter_preparation/state_immutability.dart'
    as flt_state;
import 'package:dart_exercise/09_flutter_preparation/stream_data_loading.dart'
    as flt_stream;
import 'package:dart_exercise/09_flutter_preparation/widget_data_model.dart'
    as flt_widget;

typedef _DemoRunner = Future<void> Function();

class _TopicEntry {
  const _TopicEntry({
    required this.name,
    required this.title,
    required this.run,
  });

  final String name;
  final String title;
  final _DemoRunner run;
}

class _ModuleEntry {
  const _ModuleEntry({
    required this.key,
    required this.code,
    required this.title,
    required this.topics,
  });

  final String key;
  final String code;
  final String title;
  final List<_TopicEntry> topics;
}

final List<_ModuleEntry> _modules = <_ModuleEntry>[
  _ModuleEntry(
    key: 'basic',
    code: '01_basic',
    title: 'Dart 基础语法与空安全',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'variables',
        title: '变量声明（var / final / const / dynamic / late）',
        run: () async => basic_variables.runVariablesDemo(),
      ),
      _TopicEntry(
        name: 'data_types',
        title: '数据类型（int / double / num / bool / Object / dynamic）',
        run: () async => basic_data_types.runDataTypesDemo(),
      ),
      _TopicEntry(
        name: 'operators',
        title: '运算符（~/ / ?? / ??= / is / as / == vs identical）',
        run: () async => basic_operators.runOperatorsDemo(),
      ),
      _TopicEntry(
        name: 'null_safety',
        title: '空安全机制深度解析（? / ! / ?? / ?. / late / 类型提升）',
        run: () async => basic_null_safety.runNullSafetyDemo(),
      ),
      _TopicEntry(
        name: 'type_conversion',
        title: '类型转换与安全解析（tryParse / 集合转换）',
        run: () async => basic_type_conversion.runTypeConversionDemo(),
      ),
      _TopicEntry(
        name: 'strings',
        title: '字符串插值、多行字符串、原始字符串与 StringBuffer',
        run: () async => basic_strings.runStringsDemo(),
      ),
      _TopicEntry(
        name: 'control_flow',
        title: '流程控制、Dart 3 switch 表达式与 assert',
        run: () async => basic_control_flow.runControlFlowDemo(),
      ),
    ],
  ),
  _ModuleEntry(
    key: 'functions',
    code: '02_functions',
    title: '函数、参数体系与闭包',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'function_basic',
        title: '一等公民函数、顶层函数与 Tear-off 方法引用',
        run: () async => fn_function_basic.runFunctionBasicDemo(),
      ),
      _TopicEntry(
        name: 'optional_parameters',
        title: '可选位置参数（对比 Java 重载）',
        run: () async => fn_optional_parameters.runOptionalParametersDemo(),
      ),
      _TopicEntry(
        name: 'named_parameters',
        title: '命名参数与 required（衔接 Flutter Widget 构造）',
        run: () async => fn_named_parameters.runNamedParametersDemo(),
      ),
      _TopicEntry(
        name: 'arrow_functions',
        title: '箭头函数与单表达式边界',
        run: () async => fn_arrow_functions.runArrowFunctionsDemo(),
      ),
      _TopicEntry(
        name: 'closures',
        title: '词法闭包（对比 Java effectively final）',
        run: () async => fn_closures.runClosuresDemo(),
      ),
      _TopicEntry(
        name: 'higher_order_functions',
        title: '高阶函数与回调函数模式',
        run: () async => fn_higher_order.runHigherOrderFunctionsDemo(),
      ),
    ],
  ),
  _ModuleEntry(
    key: 'collections',
    code: '03_collections',
    title: '集合与声明式 UI 语法糖',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'list',
        title: 'List 列表与不可变列表',
        run: () async => col_list.runListDemo(),
      ),
      _TopicEntry(
        name: 'set',
        title: 'Set 集合与交并差运算',
        run: () async => col_set.runSetDemo(),
      ),
      _TopicEntry(
        name: 'map',
        title: 'Map 映射与常用更新操作',
        run: () async => col_map.runMapDemo(),
      ),
      _TopicEntry(
        name: 'collection_methods',
        title: '集合函数式扩展方法（对比 Java Stream）',
        run: () async => col_methods.runCollectionMethodsDemo(),
      ),
      _TopicEntry(
        name: 'collection_if_for',
        title: '集合内 if / for 与空安全元素',
        run: () async => col_if_for.runCollectionIfForDemo(),
      ),
      _TopicEntry(
        name: 'spread_operator',
        title: '展开运算符（... 与 ...?）',
        run: () async => col_spread.runSpreadOperatorDemo(),
      ),
    ],
  ),
  _ModuleEntry(
    key: 'oop',
    code: '04_oop',
    title: '面向对象、Mixin 与扩展方法',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'classes',
        title: '类定义、库级私有与统一访问原则',
        run: () async => oop_classes.runClassesDemo(),
      ),
      _TopicEntry(
        name: 'constructors',
        title: '构造器体系（命名/初始化列表/const/主构造）',
        run: () async => oop_constructors.runConstructorsDemo(),
      ),
      _TopicEntry(
        name: 'inheritance',
        title: '继承、super 参数与多态',
        run: () async => oop_inheritance.runInheritanceDemo(),
      ),
      _TopicEntry(
        name: 'abstract_class',
        title: '抽象类与类修饰符',
        run: () async => oop_abstract.runAbstractClassDemo(),
      ),
      _TopicEntry(
        name: 'interfaces',
        title: '隐式接口与 implements 机制',
        run: () async => oop_interfaces.runInterfacesDemo(),
      ),
      _TopicEntry(
        name: 'mixins',
        title: 'Mixin 混入与 on 约束（对比 Java 默认方法）',
        run: () async => oop_mixins.runMixinsDemo(),
      ),
      _TopicEntry(
        name: 'factory_constructor',
        title: 'factory 工厂构造函数',
        run: () async => oop_factory.runFactoryConstructorDemo(),
      ),
      _TopicEntry(
        name: 'getters_setters',
        title: 'Getter / Setter 与计算属性',
        run: () async => oop_getters.runGettersSettersDemo(),
      ),
      _TopicEntry(
        name: 'enums',
        title: '增强枚举 Enhanced Enums',
        run: () async => oop_enums.runEnumsDemo(),
      ),
      _TopicEntry(
        name: 'extension_methods',
        title: 'Extension 扩展方法（对比 Java 工具类）',
        run: () async => oop_extensions.runExtensionMethodsDemo(),
      ),
    ],
  ),
  _ModuleEntry(
    key: 'advanced',
    code: '05_advanced',
    title: '泛型、Dart 3 现代语法与 Isolate',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'generics',
        title: '运行时真泛型、约束与协变',
        run: () async => adv_generics.runGenericsDemo(),
      ),
      _TopicEntry(
        name: 'records',
        title: 'Records 匿名元组与多返回值',
        run: () async => adv_records.runRecordsDemo(),
      ),
      _TopicEntry(
        name: 'patterns',
        title: 'Patterns 模式匹配与 JSON 解构',
        run: () async => adv_patterns.runPatternsDemo(),
      ),
      _TopicEntry(
        name: 'sealed_class',
        title: 'Sealed Class 密封类与穷尽 switch',
        run: () async => adv_sealed.runSealedClassDemo(),
      ),
      _TopicEntry(
        name: 'typedef',
        title: 'Typedef 类型别名',
        run: () async => adv_typedef.runTypedefDemo(),
      ),
      _TopicEntry(
        name: 'cascade_operator',
        title: '级联运算符（.. 与 ?..）',
        run: () async => adv_cascade.runCascadeOperatorDemo(),
      ),
      _TopicEntry(
        name: 'exception_handling',
        title: '异常处理（on / catch / stackTrace / rethrow）',
        run: () async => adv_exception.runExceptionHandlingDemo(),
      ),
      _TopicEntry(
        name: 'isolates',
        title: 'Isolate 内存隔离并发模型',
        run: adv_isolates.runIsolatesDemo,
      ),
    ],
  ),
  _ModuleEntry(
    key: 'async',
    code: '06_async',
    title: '异步编程（Future 与 Stream）',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'future_basic',
        title: 'Future 与事件循环双队列机制',
        run: async_future_basic.runFutureBasicDemo,
      ),
      _TopicEntry(
        name: 'async_await',
        title: 'async / await 非阻塞挂起机制',
        run: async_await.runAsyncAwaitDemo,
      ),
      _TopicEntry(
        name: 'future_chaining',
        title: 'Future 链式编排（then / catchError / whenComplete）',
        run: async_future_chaining.runFutureChainingDemo,
      ),
      _TopicEntry(
        name: 'future_error',
        title: '异步异常处理、超时与重试',
        run: async_future_error.runFutureErrorDemo,
      ),
      _TopicEntry(
        name: 'future_wait',
        title: 'Future.wait / Future.any 并发编排',
        run: async_future_wait.runFutureWaitDemo,
      ),
      _TopicEntry(
        name: 'stream_basic',
        title: 'Stream 基础、单订阅与广播流',
        run: async_stream_basic.runStreamBasicDemo,
      ),
      _TopicEntry(
        name: 'stream_controller',
        title: 'StreamController 与 StreamSubscription 生命周期',
        run: async_stream_controller.runStreamControllerDemo,
      ),
      _TopicEntry(
        name: 'stream_transform',
        title: 'StreamTransformer 与响应式管道转换',
        run: async_stream_transform.runStreamTransformDemo,
      ),
    ],
  ),
  _ModuleEntry(
    key: 'features',
    code: '07_language_features',
    title: '库模块、注解与前沿特性',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'library',
        title: 'Library 与库级私有边界',
        run: () async => feat_library.runLibraryDemo(),
      ),
      _TopicEntry(
        name: 'import_export',
        title: 'import / as / show / hide / export 桶文件',
        run: () async => feat_import_export.runImportExportDemo(),
      ),
      _TopicEntry(
        name: 'annotations',
        title: '注解元数据与编译期代码生成理念',
        run: () async => feat_annotations.runAnnotationsDemo(),
      ),
      _TopicEntry(
        name: 'callable_class',
        title: 'Callable Class 可调用对象',
        run: () async => feat_callable.runCallableClassDemo(),
      ),
      _TopicEntry(
        name: 'extension_type',
        title: 'Extension Type 零开销领域包装类型',
        run: () async => feat_extension_type.runExtensionTypeDemo(),
      ),
    ],
  ),
  _ModuleEntry(
    key: 'practical',
    code: '08_practical',
    title: '工程实战模拟',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'json_serialization',
        title: 'JSON 序列化与反序列化',
        run: () async => prac_json.runJsonSerializationDemo(),
      ),
      _TopicEntry(
        name: 'model_conversion',
        title: 'DTO -> Domain -> ViewModel 分层转换',
        run: () async => prac_model.runModelConversionDemo(),
      ),
      _TopicEntry(
        name: 'http_simulation',
        title: '模拟 HTTP 客户端与拦截器链',
        run: prac_http.runHttpSimulationDemo,
      ),
      _TopicEntry(
        name: 'repository_pattern',
        title: '泛型 Repository 与 Cache-Aside 缓存策略',
        run: prac_repo.runRepositoryPatternDemo,
      ),
      _TopicEntry(
        name: 'unit_test_demo',
        title: '可测试设计与 package:test 对照 JUnit',
        run: () async => prac_test.runUnitTestDemo(),
      ),
    ],
  ),
  _ModuleEntry(
    key: 'flutter',
    code: '09_flutter_preparation',
    title: 'Flutter 迁移预备训练（12 大高频场景）',
    topics: <_TopicEntry>[
      _TopicEntry(
        name: 'widget_data_model',
        title: 'Widget 参数、集合过滤与 JSON Model 工厂构造',
        run: () async => flt_widget.runWidgetDataModelDemo(),
      ),
      _TopicEntry(
        name: 'future_data_loading',
        title: 'FutureBuilder 三态、Sealed 状态机、Repository 与并发加载',
        run: flt_future.runFutureDataLoadingDemo,
      ),
      _TopicEntry(
        name: 'stream_data_loading',
        title: 'StreamBuilder 实时消息推送与订阅释放',
        run: flt_stream.runStreamDataLoadingDemo,
      ),
      _TopicEntry(
        name: 'state_immutability',
        title: 'final / const 不可变状态、copyWith 与 ChangeNotifier',
        run: () async => flt_state.runStateImmutabilityDemo(),
      ),
      _TopicEntry(
        name: 'callback_practice',
        title: 'VoidCallback / ValueChanged 与单向数据流状态提升',
        run: () async => flt_callback.runCallbackPracticeDemo(),
      ),
    ],
  ),
];

const String _helpText = '''
Dart 基础与进阶学习项目（面向 Java 开发者）统一启动入口

用法:
  dart run bin/main.dart <模块名> [知识点名]

可用模块:
  basic        01_basic               Dart 基础语法与空安全（7 个知识点）
  functions    02_functions           函数、参数体系与闭包（6 个知识点）
  collections  03_collections         集合与声明式 UI 语法糖（6 个知识点）
  oop          04_oop                 面向对象、Mixin 与扩展（10 个知识点）
  advanced     05_advanced            泛型、Dart 3 特性与 Isolate（8 个知识点）
  async        06_async               Future 与 Stream 异步编程（8 个知识点）
  features     07_language_features   库、注解与前沿语言特性（5 个知识点）
  practical    08_practical           工程实战（JSON / HTTP / Repo，5 个知识点）
  flutter      09_flutter_preparation Flutter 迁移预备训练（5 个知识点）
  all          依次运行全部 9 大模块（60 个知识点）

其他命令:
  --list / -l  列出全部模块与知识点名称
  --help / -h  查看帮助信息
  exercises    显示 85 道分级练习题的刷题与测试说明

示例:
  dart run bin/main.dart basic
  dart run bin/main.dart basic null_safety
  dart run bin/main.dart oop mixins
  dart run bin/main.dart async
  dart run bin/main.dart flutter
  dart run bin/main.dart all
''';

/// 统一 CLI 调度函数（返回 POSIX 退出码，方便单测直接调用验证）。
Future<int> runMainCli(List<String> args) async {
  if (args.isEmpty || args.contains('-h') || args.contains('--help')) {
    stdout.write(_helpText);
    return 0;
  }

  if (args.contains('-l') || args.contains('--list')) {
    stdout.writeln('📚 Dart 学习项目全部模块与知识点清单（共 9 大模块、60 个知识点）：');
    for (final _ModuleEntry module in _modules) {
      stdout.writeln('\n[${module.key}] ${module.code} — ${module.title}');
      for (final _TopicEntry topic in module.topics) {
        stdout.writeln('  - ${topic.name.padRight(24)} ${topic.title}');
      }
    }
    return 0;
  }

  final String command = args.first.toLowerCase();

  if (command == 'exercises') {
    stdout.writeln('''
📝 分级练习题系统（共 85 题）：
  - Beginner（B01 ~ B30）：lib/exercises/beginner/
  - Intermediate（I01 ~ I30）：lib/exercises/intermediate/
  - Advanced（A01 ~ A25）：lib/exercises/advanced/
  - 独立参考答案与 Java 对照解析：lib/exercises/solutions/

自动化验证命令：
  1. 默认校验（已手写的题验你的实现，未作答的题验参考答案）：
     dart test
  2. 严格刷题模式（仅校验你自己在 beginner/intermediate/advanced 中编写的实现）：
     dart test -DSTRICT_PRACTICE=true
''');
    return 0;
  }

  if (command == 'all') {
    for (final _ModuleEntry module in _modules) {
      await _runModule(module);
    }
    stdout.writeln('\n✅ 全部 9 大模块（60 个知识点）运行完毕！');
    return 0;
  }

  final _ModuleEntry? matched = _findModule(command);
  if (matched == null) {
    stderr
      ..writeln('错误：未找到名为 "$command" 的模块。')
      ..writeln('请运行 `dart run bin/main.dart --list` 查看可用模块与知识点。');
    return 64;
  }

  if (args.length == 1) {
    await _runModule(matched);
    return 0;
  }

  final String topicQuery = args[1].toLowerCase();
  for (final _TopicEntry topic in matched.topics) {
    if (topic.name == topicQuery) {
      await _runTopic(matched, topic);
      return 0;
    }
  }

  stderr
    ..writeln('错误：模块 "${matched.key}" 中不存在知识点 "$topicQuery"。')
    ..writeln(
      '可选知识点：${matched.topics.map((_TopicEntry t) => t.name).join(', ')}',
    );
  return 64;
}

_ModuleEntry? _findModule(String query) {
  for (final _ModuleEntry module in _modules) {
    if (module.key == query || module.code == query) {
      return module;
    }
  }
  return null;
}

Future<void> _runModule(_ModuleEntry module) async {
  final String border = '=' * 72;
  stdout
    ..writeln()
    ..writeln(border)
    ..writeln(
      '🚀 模块 [${module.code}] ${module.title}（共 ${module.topics.length} 节）',
    )
    ..writeln(border);
  for (final _TopicEntry topic in module.topics) {
    await _runTopic(module, topic);
  }
}

Future<void> _runTopic(_ModuleEntry module, _TopicEntry topic) async {
  stdout
    ..writeln()
    ..writeln('>>> [${module.key}/${topic.name}] ${topic.title}')
    ..writeln('-' * 72);
  await topic.run();
}

Future<void> main(List<String> args) async {
  exitCode = await runMainCli(args);
}
