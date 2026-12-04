/// 工程实战：泛型仓储模式（Repository Pattern）与 Cache-Aside 缓存回源策略
library;

// ============================================================================
// 1. 知识点说明
// ============================================================================
// 仓储模式（Repository Pattern）是连接领域层与数据源层的核心隔离边界：
// - 对上层（UseCase / ViewModel / BLoC）只暴露面向领域的泛型接口 `Repository<T, ID>`。
// - 对下层自由编排多个数据源（内存缓存、本地 SQLite/Isar、远端 REST API），
//   例如经典的 Cache-Aside（旁路缓存）策略：先查缓存 -> 命中直接返回 -> 未命中回源拉取并回写缓存。
// - 写操作时同步更新或失效缓存，保证数据一致性。

// ============================================================================
// 2. Java 对照
// ============================================================================
// | 维度       | Java (Spring Data / DDD)                      | Dart / Flutter (Clean Architecture)            |
// |------------|-----------------------------------------------|------------------------------------------------|
// | 接口抽象   | `interface CrudRepository<T, ID>`             | `abstract interface class Repository<T, ID>`   |
// | 多数据源   | `@Cacheable` + `JpaRepository` / FeignClient  | `LocalDataSource` + `RemoteDataSource` 组合    |
// | 依赖反转   | Spring IoC 容器自动注入实现类                 | 构造函数注入 + `get_it` / `riverpod` Provider  |
// | 异步风格   | 多为同步阻塞（或 WebFlux `Mono<T>`）          | 全面 `Future<T>` 异步非阻塞                    |

// ============================================================================
// 3. 重点语法讲解
// ============================================================================
// 1) Dart 3 推荐使用 `abstract interface class` 定义纯接口（外部只能 `implements`，不能 `extends`），
//    语义与 Java `interface` 高度一致。
// 2) Cache-Aside（旁路缓存）标准流程：
//    - 读：`cache.get(id)` -> 非空则返回 -> 为空则 `await remote.fetchById(id)` -> 非空则写入 cache -> 返回。
//    - 写：`await remote.save(entity)` -> 更新或删除 cache 中的对应条目。
// 3) 支持 `forceRefresh` 参数，便于 Flutter 下拉刷新（`RefreshIndicator`）跳过缓存强制拉取最新数据。

/// 通用泛型仓储接口（对标 Spring Data Repository）。
abstract interface class Repository<T, ID> {
  Future<T?> findById(ID id, {bool forceRefresh = false});
  Future<List<T>> findAll();
  Future<void> save(T entity);
  Future<void> deleteById(ID id);
}

/// 领域实体：商品。
class Product {
  const Product({required this.id, required this.name, required this.price});

  final String id;
  final String name;
  final double price;

  @override
  String toString() =>
      'Product(id: $id, name: $name, price: ¥${price.toStringAsFixed(2)})';
}

/// 远端数据源抽象（可替换为真实 HTTP / GraphQL 客户端）。
abstract interface class ProductRemoteDataSource {
  Future<Product?> fetchById(String id);
  Future<List<Product>> fetchAll();
  Future<void> upsert(Product product);
  Future<void> remove(String id);
}

/// 模拟远端数据源：记录实际网络请求次数，便于观察缓存命中效果。
class MockProductRemoteDataSource implements ProductRemoteDataSource {
  final Map<String, Product> _remoteDb = <String, Product>{
    'P-100': const Product(id: 'P-100', name: '机械键盘', price: 499.0),
    'P-200': const Product(id: 'P-200', name: '4K 显示器', price: 2299.0),
  };

  int remoteCallCount = 0;

  @override
  Future<Product?> fetchById(String id) async {
    remoteCallCount++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _remoteDb[id];
  }

  @override
  Future<List<Product>> fetchAll() async {
    remoteCallCount++;
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return _remoteDb.values.toList();
  }

  @override
  Future<void> upsert(Product product) async {
    remoteCallCount++;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    _remoteDb[product.id] = product;
  }

  @override
  Future<void> remove(String id) async {
    remoteCallCount++;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    _remoteDb.remove(id);
  }
}

/// 带内存缓存的 Cache-Aside 仓储实现。
class CachedProductRepository implements Repository<Product, String> {
  CachedProductRepository(this._remote);

  final ProductRemoteDataSource _remote;
  final Map<String, Product> _memoryCache = <String, Product>{};

  @override
  Future<Product?> findById(String id, {bool forceRefresh = false}) async {
    if (!forceRefresh && _memoryCache.containsKey(id)) {
      print('[Cache HIT] 直接从内存缓存返回 $id');
      return _memoryCache[id];
    }

    print('[Cache MISS] 回源请求远端数据源 $id');
    final product = await _remote.fetchById(id);
    if (product != null) {
      _memoryCache[id] = product;
    }
    return product;
  }

  @override
  Future<List<Product>> findAll() async {
    final products = await _remote.fetchAll();
    for (final product in products) {
      _memoryCache[product.id] = product;
    }
    return products;
  }

  @override
  Future<void> save(Product entity) async {
    await _remote.upsert(entity);
    // 写穿/同步更新缓存，避免读到旧数据
    _memoryCache[entity.id] = entity;
  }

  @override
  Future<void> deleteById(String id) async {
    await _remote.remove(id);
    _memoryCache.remove(id);
  }
}

// ============================================================================
// 4. 完整运行示例
// ============================================================================

Future<void> runRepositoryPatternDemo() async {
  print('=== 08_practical / repository_pattern.dart ===');

  final remote = MockProductRemoteDataSource();
  final Repository<Product, String> repository = CachedProductRepository(
    remote,
  );

  // 第 1 次查询：缓存未命中，触发远端回源
  final first = await repository.findById('P-100');
  print('第 1 次查询结果: $first (远端调用次数=${remote.remoteCallCount})');

  // 第 2 次查询：命中内存缓存，远端调用次数不增加
  final second = await repository.findById('P-100');
  print('第 2 次查询结果: $second (远端调用次数=${remote.remoteCallCount})');

  // 强制刷新：模拟下拉刷新跳过缓存
  final refreshed = await repository.findById('P-100', forceRefresh: true);
  print('强制刷新结果: $refreshed (远端调用次数=${remote.remoteCallCount})');

  // 更新数据后立即读取：缓存已同步更新
  await repository.save(
    const Product(id: 'P-100', name: '机械键盘 Pro', price: 599.0),
  );
  final updated = await repository.findById('P-100');
  print('更新后再查: $updated (远端调用次数=${remote.remoteCallCount})');
}

// ============================================================================
// 5. 容易犯错的地方
// ============================================================================
// 1) 在缓存中长期保存无限增长的数据却没有容量上限（LRU）或过期时间（TTL），导致内存泄漏或脏数据。
// 2) 直接返回内部 `_memoryCache.values` 可变集合，导致外部调用方误修改缓存内部状态。
// 3) 把 DTO 解析与 UI 文案拼接混在同一个 Repository 里，破坏单一职责原则。

// ============================================================================
// 6. 动手练习（请独立完成，不含答案）
// ============================================================================
// 练习 1：为 `CachedProductRepository` 增加 TTL 过期机制（如 30 秒），用内部 `_CacheEntry<T>`
//         包装值与 `DateTime expiresAt`，超时后自动重新回源。
// 练习 2：引入一个 `ProductLocalDataSource` 接口（模拟本地磁盘持久化），把策略升级为
//         「内存缓存 -> 本地磁盘 -> 远端 API」三级缓存。
// 练习 3：为并发请求同一 `id` 增加请求合并（In-Flight Deduplication）：当 `P-100` 正在请求中，
//         同时又来一个 `findById('P-100')` 时复用同一个 `Future<Product?>`，避免缓存击穿。

// ============================================================================
// 7. Flutter 应用场景
// ============================================================================
// - Flutter 官方架构指南（App Architecture Guide）明确推荐「UI Layer -> Domain Layer -> Data Layer (Repository + Service)」。
// - 列表页进入详情页秒开：列表页 `findAll()` 预热内存缓存，点进详情页 `findById()` 直接命中缓存无白屏，
//   下拉刷新时传 `forceRefresh: true` 同步最新数据。
// - 单元测试极度友好：测试 ViewModel / Notifier 时只需注入一个内存 Fake Repository，完全不依赖真实网络。

Future<void> main() async {
  await runRepositoryPatternDemo();
}
