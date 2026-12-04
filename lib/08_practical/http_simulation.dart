/// 工程实战：纯 Dart 异步 HTTP 客户端模拟、拦截器链与统一响应体
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 真实客户端/服务端通信层通常围绕三个核心抽象构建：
// 1) 拦截器链（Interceptor Chain）：在请求发出前统一注入 Auth Token / TraceId / 日志，
//    在响应返回后统一打印耗时或处理 401 刷新令牌。
// 2) 统一响应信封 `ApiResponse<T>`：把业务状态码 `code`、提示语 `message`、泛型载荷 `data`
//    收口到统一结构，隔离底层 HTTP 细节。
// 3) 标准化错误码映射：将 401/403/404/500/超时统一映射为领域异常 `ApiException`，
//    避免业务层到处写零散的 `statusCode == ...` 判断。
//
// 本文件使用纯 Dart `Future` 模拟完整异步 HTTP 管线，零外部依赖即可运行体验架构设计；
// 在真实 Flutter/Dart 项目中，只需把最底层的 `MockTransport` 替换为 `package:dio` 或 `package:http` 即可！

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java (OkHttp / Spring WebClient / RestTemplate) | Dart / Flutter (`dio` / `http`)              |
// |------------|-------------------------------------------------|----------------------------------------------|
// | 拦截器     | `okhttp3.Interceptor` (`chain.proceed(req)`)    | `dio.Interceptor` (`onRequest`/`onResponse`) |
// | 统一响应体 | `Result<T>` / `ResponseEntity<ApiResp<T>>`      | `ApiResponse<T>`（常配合 `sealed class`）    |
// | 异步模型   | `CompletableFuture` / Reactor `Mono<T>`         | 原生 `Future<T>` + `async`/`await`           |
// | 真实替换   | OkHttpClient / Retrofit                         | `package:dio`（企业级首选）/ `package:http`  |

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) 责任链拦截器：`typedef HttpNext = Future<HttpRawResponse> Function(HttpRequest request);`
//    每个拦截器接收 `(request, next)`，可以在 `await next(modifiedRequest)` 前后分别插入前置与后置逻辑。
// 2) 泛型响应包装与解析：`ApiResponse<T>` 通过外部传入解析回调 `T Function(Object?) parser`
//    实现强类型反序列化（因为 Dart 没有运行时泛型反射创建 `new T()`）。

class HttpRequest {
  const HttpRequest({
    required this.method,
    required this.path,
    this.headers = const <String, String>{},
    this.body,
  });

  final String method;
  final String path;
  final Map<String, String> headers;
  final Map<String, Object?>? body;

  HttpRequest copyWith({Map<String, String>? headers}) {
    return HttpRequest(
      method: method,
      path: path,
      headers: headers ?? this.headers,
      body: body,
    );
  }
}

class HttpRawResponse {
  const HttpRawResponse({required this.statusCode, required this.payload});

  final int statusCode;
  final Map<String, Object?> payload;
}

class ApiResponse<T> {
  const ApiResponse({
    required this.code,
    required this.message,
    required this.data,
  });

  final int code;
  final String message;
  final T? data;

  bool get isSuccess => code == 0;
}

class ApiException implements Exception {
  const ApiException({
    required this.httpStatus,
    required this.errorCode,
    required this.message,
  });

  final int httpStatus;
  final String errorCode;
  final String message;

  @override
  String toString() =>
      'ApiException(status=$httpStatus, code=$errorCode, msg=$message)';
}

/// 拦截器函数签名（类似 OkHttp Interceptor / Express Middleware）。
typedef HttpNext = Future<HttpRawResponse> Function(HttpRequest request);

abstract interface class HttpInterceptor {
  Future<HttpRawResponse> intercept(HttpRequest request, HttpNext next);
}

/// 拦截器 1：鉴权 Header 自动注入（类似 Dio AuthInterceptor）。
class AuthHeaderInterceptor implements HttpInterceptor {
  const AuthHeaderInterceptor(this._tokenProvider);

  final String Function() _tokenProvider;

  @override
  Future<HttpRawResponse> intercept(HttpRequest request, HttpNext next) {
    final token = _tokenProvider();
    final updatedHeaders = <String, String>{
      ...request.headers,
      'Authorization': 'Bearer $token',
      'X-Client': 'dart-console-demo',
    };
    return next(request.copyWith(headers: updatedHeaders));
  }
}

/// 拦截器 2：统一请求/响应日志与耗时统计。
class LoggingInterceptor implements HttpInterceptor {
  const LoggingInterceptor();

  @override
  Future<HttpRawResponse> intercept(HttpRequest request, HttpNext next) async {
    final stopwatch = Stopwatch()..start();
    print(
      '[HTTP -->] ${request.method} ${request.path} headers=${request.headers}',
    );
    final response = await next(request);
    stopwatch.stop();
    print(
      '[HTTP <--] ${request.path} status=${response.statusCode} '
      '(${stopwatch.elapsedMilliseconds}ms)',
    );
    return response;
  }
}

/// 模拟 HTTP 客户端：真实项目中可将 `_mockTransport` 替换为 `dio.request(...)` 或 `http.Client`。
class SimulatedHttpClient {
  SimulatedHttpClient({
    List<HttpInterceptor> interceptors = const <HttpInterceptor>[],
  }) : _interceptors = List<HttpInterceptor>.unmodifiable(interceptors);

  final List<HttpInterceptor> _interceptors;

  Future<ApiResponse<T>> send<T>(
    HttpRequest request, {
    required T Function(Object? rawData) parser,
  }) async {
    // 组装拦截器洋葱模型（从后向前包裹）
    HttpNext pipeline = _mockTransport;
    for (final interceptor in _interceptors.reversed) {
      final currentNext = pipeline;
      pipeline = (HttpRequest req) => interceptor.intercept(req, currentNext);
    }

    final raw = await pipeline(request);
    _throwIfHttpError(raw);

    final code = (raw.payload['code'] as num).toInt();
    final message = raw.payload['message'] as String;
    final rawData = raw.payload['data'];
    return ApiResponse<T>(
      code: code,
      message: message,
      data: rawData == null ? null : parser(rawData),
    );
  }

  /// 统一 HTTP 状态码 -> 领域异常映射。
  void _throwIfHttpError(HttpRawResponse response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;

    final serverMsg = response.payload['message'] as String? ?? '未知服务端错误';
    switch (response.statusCode) {
      case 401:
        throw ApiException(
          httpStatus: 401,
          errorCode: 'UNAUTHORIZED',
          message: '登录态已失效，请重新登录 ($serverMsg)',
        );
      case 404:
        throw ApiException(
          httpStatus: 404,
          errorCode: 'NOT_FOUND',
          message: '目标资源不存在 ($serverMsg)',
        );
      default:
        throw ApiException(
          httpStatus: response.statusCode,
          errorCode: 'HTTP_ERROR',
          message: serverMsg,
        );
    }
  }

  /// 模拟底层网络传输（真实项目替换为 `package:dio` / `package:http`）。
  Future<HttpRawResponse> _mockTransport(HttpRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 60));

    if (request.path == '/api/v1/profile') {
      return const HttpRawResponse(
        statusCode: 200,
        payload: <String, Object?>{
          'code': 0,
          'message': 'ok',
          'data': <String, Object?>{
            'id': 'U-01',
            'name': '林架构',
            'role': 'Admin',
          },
        },
      );
    }

    if (request.path == '/api/v1/admin/secret') {
      return const HttpRawResponse(
        statusCode: 401,
        payload: <String, Object?>{'code': 40101, 'message': 'token expired'},
      );
    }

    return const HttpRawResponse(
      statusCode: 404,
      payload: <String, Object?>{'code': 40400, 'message': 'route not found'},
    );
  }
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

Future<void> runHttpSimulationDemo() async {
  print('=== 08_practical / http_simulation.dart ===');

  final client = SimulatedHttpClient(
    interceptors: <HttpInterceptor>[
      AuthHeaderInterceptor(() => 'eyJhbGciOiJIUzI1NiJ9.mock-token'),
      const LoggingInterceptor(),
    ],
  );

  // 1. 正常请求：经历 Auth 注入 -> Logging -> MockTransport -> 泛型解析
  final profileResp = await client.send<Map<String, Object?>>(
    const HttpRequest(method: 'GET', path: '/api/v1/profile'),
    parser: (Object? raw) => raw as Map<String, Object?>,
  );
  print('业务响应成功=${profileResp.isSuccess}, data=${profileResp.data}');

  // 2. 异常请求：触发 401 统一错误码映射
  try {
    await client.send<String>(
      const HttpRequest(method: 'GET', path: '/api/v1/admin/secret'),
      parser: (Object? raw) => raw.toString(),
    );
  } on ApiException catch (e) {
    print('捕获标准化异常: $e');
  }

  print(
    '真实项目替换提示：使用 package:dio 的 InterceptorsWrapper 或 package:http 的 BaseClient。',
  );
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 在业务页面或 Repository 中直接捕获裸 `DioException` 或解析 HTTP 状态码：
//    应当在网络层统一转换为 `ApiException`（或 `Result` 密封类），避免 UI 层与具体网络库强耦合。
// 2) 拦截器顺序搞反：
//    如果 `LoggingInterceptor` 放在 `AuthHeaderInterceptor` 前面，日志里将看不到刚注入的 `Authorization` 头。
// 3) 忽略超时与取消令牌（`CancelToken`）：
//    在 Flutter 中用户退出页面时应取消未完成的请求，避免内存泄漏或 `setState() called after dispose()`。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：新增一个 `RetryInterceptor`，当底层返回 503 时自动重试最多 2 次，并在日志中打印重试次数。
// 练习 2：为 `SimulatedHttpClient` 添加 `GET /api/v1/orders` 的模拟分支，返回订单列表并通过
//         强类型 `parser` 解析为 `List<String>`。
// 练习 3：将 `ApiException` 改为 `sealed class NetworkError`，拆分为 `UnauthorizedError`、
//         `NotFoundError`、`ServerError` 三个子类，并用 `switch` 表达式做穷尽提示文案映射。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - `package:dio` 是 Flutter 生态最主流的 HTTP 客户端，原生提供 `InterceptorsWrapper`、
//   `QueuedInterceptorsWrapper`（解决并发请求 401 刷新 Token 竞态）、`CancelToken` 与文件上传进度回调。
// - 官方 `package:http` 轻量简洁，可通过继承 `http.BaseClient` 实现相同的拦截器装饰模式。

Future<void> main() async {
  await runHttpSimulationDemo();
}
