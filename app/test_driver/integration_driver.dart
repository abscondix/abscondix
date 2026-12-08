// 模拟器/真机截图驱动（验收批 2026-10-18 App 截图测试机制）：binding.takeScreenshot
// 帧数据经 reportData 回传——flt 3.47 格式 `_callback_io`：
// {'screenshots': [ {'screenshotName': ..., 'bytes': List<int>} ]}——落盘
// build/device_shots/。
import 'dart:io';
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() async {
  await integrationDriver(
    // 失败也回传截图（诊断「锚找不到」时至少有一帧现场）
    writeResponseOnFailure: true,
    responseDataCallback: (Map<String, dynamic>? data) async {
      final raw = data?['screenshots'];
      if (raw is! List) {
        // ignore: avoid_print
        print('[driver] 无截图数据（可用键=${data?.keys.toList()}）');
        return;
      }
      final dir = Directory('${Directory.current.path}/build/device_shots');
      await dir.create(recursive: true);
      for (final e in raw) {
        final m = (e as Map).cast<String, dynamic>();
        final name = (m['screenshotName'] as String).split('/').first;
        final bytes = (m['bytes'] as List).cast<int>();
        await File('${dir.path}/$name.png')
            .writeAsBytes(bytes, flush: true);
        // ignore: avoid_print
        print('[driver] 截图 ← $name.png (${bytes.length} B)');
      }
    },
  );
}
