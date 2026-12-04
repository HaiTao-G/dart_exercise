// ============================================================================
// 05_advanced / isolates.dart
// 主题：Isolate 并发模型：`Isolate.run`、`SendPort`/`ReceivePort` 与 Java 线程深度对比
// ============================================================================
//
// 【1. 知识点说明】
// Dart 的并发模型基于 **Actor 模型的 Isolate（隔离区）**，而非 Java 的共享内存多线程：
//   - 每个 Isolate 拥有**完全独立的内存堆（Heap）**和**独立的单线程事件循环（Event Loop）**；
//   - Isolate 之间**不共享任何可变对象**，所有通信只能通过异步消息传递（`SendPort` / `ReceivePort`）；
//   - 因此在 Dart 中：**彻底没有锁（`synchronized`/`ReentrantLock`）、没有 `volatile`、没有死锁与数据竞争（Data Race）**！
//   - 主 Isolate 负责 UI 渲染与轻异步 I/O；当遇到 CPU 密集型任务（大 JSON 解析、加密、图像处理）时，
//     使用 `Isolate.run()` 或常驻 Worker Isolate 将计算卸载到后台多核执行，避免掉帧卡顿。
//
// 【2. Java 对照】
// ┌────────────────────────────────────┬──────────────────────────────────────┐
// │ Java 多线程并发模型                 │ Dart Isolate Actor 模型              │
// ├────────────────────────────────────┼──────────────────────────────────────┤
// │ 多线程共享同一份堆内存（Shared Heap）│ 每个 Isolate 独立堆内存（零共享）     │
// │ 需要锁、CAS、`ConcurrentHashMap`   │ 无需锁，彻底杜绝数据竞争与死锁        │
// │ `ExecutorService.submit(Callable)` │ `Isolate.run(() => heavyWork())`     │
// │ `BlockingQueue` 线程间传递消息      │ `ReceivePort` / `SendPort` 消息通道   │
// │ `ThreadLocal` 线程私有状态          │ 整个 Isolate 的顶层变量天然隔离       │
// └────────────────────────────────────┴──────────────────────────────────────┘
// 注：Dart 2.15+ 引入了 Isolate Groups，同组 Isolate 共享代码段且支持不可变数据与
// `TransferableTypedData` 的零拷贝/极速消息传递，启动一个 Isolate 仅需数毫秒。
//
// 【3. 重点语法讲解】
// 1) 一次性后台计算（最常用，Dart 2.19+）：
//    `final result = await Isolate.run(() => computeHeavy(data));`
//    自动创建新 Isolate -> 执行闭包 -> 传回结果 -> 自动销毁 Isolate 并传递异常。
// 2) 常驻双向通信 Worker（`Isolate.spawn` + `ReceivePort` / `SendPort`）：
//    - 主 Isolate 创建 `ReceivePort`，把 `receivePort.sendPort` 传给子 Isolate；
//    - 子 Isolate 创建自己的 `ReceivePort`，先把自己的 `SendPort` 发回主 Isolate 完成握手；
//    - 双方即可持续双向收发消息；任务结束后务必调用 `receivePort.close()` 和 `isolate.kill()`，
//      否则事件循环会一直挂起导致进程无法退出！

import 'dart:async';
import 'dart:isolate';

/// CPU 密集型计算示例：统计指定范围内素数个数（纯函数，无外部可变状态）
int _countPrimes(int limit) {
  int count = 0;
  for (int n = 2; n <= limit; n++) {
    bool isPrime = true;
    for (int d = 2; d * d <= n; d++) {
      if (n % d == 0) {
        isPrime = false;
        break;
      }
    }
    if (isPrime) count++;
  }
  return count;
}

/// 常驻 Worker Isolate 入口函数（必须是顶层函数或静态方法）
void _workerEntry(SendPort mainSendPort) {
  final ReceivePort workerReceivePort = ReceivePort();
  // 第一步：把 Worker 自己的 SendPort 发给主 Isolate 完成握手
  mainSendPort.send(workerReceivePort.sendPort);

  workerReceivePort.listen((Object? message) {
    if (message == 'STOP') {
      workerReceivePort.close();
      return;
    }
    if (message is int) {
      final int result = _countPrimes(message);
      mainSendPort.send('limit=$message -> 素数个数=$result（由后台 Worker 计算）');
    }
  });
}

/// 【4. 完整运行示例】
Future<void> runIsolatesDemo() async {
  print('=== 05_advanced / isolates.dart ===\n');

  // 1. 使用 Isolate.run() 执行一次性多核并行计算（推荐 90% 的场景）
  print('1. Isolate.run() 并行计算两个 CPU 密集任务：');
  final Stopwatch sw = Stopwatch()..start();
  final List<int> counts = await Future.wait<int>(<Future<int>>[
    Isolate.run<int>(() => _countPrimes(30000)),
    Isolate.run<int>(() => _countPrimes(40000)),
  ]);
  sw.stop();
  print(
    '   结果：<=30000 有 ${counts[0]} 个素数，<=40000 有 ${counts[1]} 个素数（耗时 ${sw.elapsedMilliseconds}ms）',
  );

  // 2. 使用 Isolate.spawn + SendPort/ReceivePort 建立双向通信 Worker
  print('\n2. SendPort / ReceivePort 双向通信示例：');
  final ReceivePort mainReceivePort = ReceivePort();
  final Isolate worker = await Isolate.spawn<SendPort>(
    _workerEntry,
    mainReceivePort.sendPort,
  );

  final Completer<void> doneCompleter = Completer<void>();
  SendPort? workerSendPort;
  int receivedReplies = 0;

  mainReceivePort.listen((Object? message) {
    if (message is SendPort) {
      // 收到握手端口后，连续派发两个计算任务
      workerSendPort = message;
      workerSendPort!.send(10000);
      workerSendPort!.send(20000);
    } else if (message is String) {
      print('   主 Isolate 收到消息：$message');
      receivedReplies++;
      if (receivedReplies == 2) {
        // 通知 Worker 退出并关闭本地 ReceivePort，防止进程挂起
        workerSendPort?.send('STOP');
        mainReceivePort.close();
        worker.kill(priority: Isolate.beforeNextEvent);
        doneCompleter.complete();
      }
    }
  });

  await doneCompleter.future;
  print('   Worker Isolate 已安全关闭，所有资源已释放。');
}

Future<void> main() async => await runIsolatesDemo();

// 【5. 容易犯错的地方】
// 1) 忘记关闭 `ReceivePort`：
//    只要有一个打开的 `ReceivePort`，Dart 进程就会认为还有待接收的事件而**永不退出**！
// 2) 试图把不可发送的对象（如打开的 `Socket`、`ReceivePort`、带不可捕获闭包的类）传给 Isolate：
//    跨 Isolate 通信只能传递可序列化/可发送的值（基本类型、List、Map、Record、普通不可变/纯数据类、SendPort 等），
//    否则运行时会抛出 `ArgumentError: Invalid argument(s): Illegal argument in isolate message`。
// 3) 误以为所有异步 I/O 都需要开 Isolate：
//    HTTP 请求、文件读写等 I/O 操作底层由 Dart VM 的 C++ 线程池异步完成，主 Isolate 直接 `await` 即可，
//    **不需要**为此手动创建 Isolate！只有纯 CPU 重计算才需要 Isolate。
// 4) 在 `Isolate.run()` 闭包中不小心捕获了包含巨大对象或 `BuildContext` 的外部上下文：
//    尽量将计算抽成顶层纯函数或静态函数，只传入最小必要参数。
//
// 【6. 动手练习（不含答案）】
// 1) 使用 `Isolate.run()` 在后台解析一个包含 10,000 条记录的 JSON 字符串（可用 `dart:convert` 的 `jsonDecode`），
//    并返回解析后的统计结果。
// 2) 改造本文件的 `_workerEntry`，让它支持接收一个 Record `(int id, String payload)`，
//    将 `payload` 反转后以 `(int id, String reversed)` 形式发回主 Isolate。
// 3) 测试在 `Isolate.run()` 中抛出一个自定义异常，验证主 Isolate 能否直接用 `try / on / catch` 捕获它。
//
// 【7. Flutter 应用场景】
// - **防 UI 掉帧（保 60/120fps）**：Flutter 每一帧的渲染预算仅有 16.6ms（60Hz）或 8.3ms（120Hz）。
//   解析超大 JSON、图片压缩/裁剪、数据库加解密、大列表模糊搜索等耗时超过 16ms 的计算，
//   必须使用 `Isolate.run()`（或 Flutter 封装的 `compute()`）放到后台 Isolate 执行。
// - **长连接后台 Worker**：在后台常驻一个 Isolate 专门处理高频 WebSocket 解包与 Protobuf 反序列化。
