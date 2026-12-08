/// 模型下载策略纯函数（P4 批1b：镜像免费优先+服务器兜底超时）
library;

import 'package:flutter_test/flutter_test.dart';

import 'package:abscondix/core/redaction/model_manifest.dart';

void main() {
  group('区域判定', () {
    test('UTC+8=国内（含半小时偏移不算）', () {
      expect(isDomesticRegion(const Duration(hours: 8)), isTrue);
      expect(isDomesticRegion(const Duration(hours: 9)), isFalse);
      expect(isDomesticRegion(const Duration(hours: 0)), isFalse);
      expect(isDomesticRegion(const Duration(hours: 8, minutes: 30)), isFalse);
    });
  });

  group('URL 构建', () {
    test('国内镜像=hf-mirror；国外=huggingface 本体', () {
      expect(mirrorFileUrl(domestic: true, file: 'tokenizer.json'),
          'https://hf-mirror.com/Wismut/nym-pii-multilingual/resolve/main/int8/tokenizer.json');
      expect(mirrorFileUrl(domestic: false, file: 'model_int8.onnx'),
          startsWith('https://huggingface.co/Wismut/'));
    });
    test('兜底地址：尾斜杠归一；空 host=同步服务器本身', () {
      expect(hostFileUrl(host: 'https://a.b/', file: 'f.onnx'),
          'https://a.b/models/f.onnx');
      expect(hostFileUrl(host: '', file: 'f.onnx'), '/models/f.onnx');
    });
  });

  group('兜底地址链（可能只有一个服务器）', () {
    test('国内设备：国内址优先 → 国外址 → 同步服务器', () {
      expect(
          fallbackHostOf(
              domestic: true,
              domesticHost: 'https://cn',
              overseasHost: 'https://us',
              serverBase: 'https://sync'),
          'https://cn');
      expect(
          fallbackHostOf(
              domestic: true,
              domesticHost: '',
              overseasHost: 'https://us',
              serverBase: 'https://sync'),
          'https://us');
      expect(
          fallbackHostOf(
              domestic: true,
              domesticHost: '',
              overseasHost: '',
              serverBase: 'https://sync'),
          'https://sync');
    });
    test('国外设备：国外址优先 → 国内址 → 同步服务器', () {
      expect(
          fallbackHostOf(
              domestic: false,
              domesticHost: 'https://cn',
              overseasHost: 'https://us',
              serverBase: 'https://sync'),
          'https://us');
      expect(
          fallbackHostOf(
              domestic: false,
              domesticHost: 'https://cn',
              overseasHost: '',
              serverBase: 'https://sync'),
          'https://cn');
    });
  });


  test('清单 SHA256 为 64 位小写 hex（HF LFS 权威值硬编码）', () {
    for (final a in kModelAssets) {
      expect(RegExp(r'^[0-9a-f]{64}$').hasMatch(a.sha256), isTrue,
          reason: a.file);
      expect(a.sizeBytes, greaterThan(0));
    }
    expect(kModelTotalBytes, 375701127 + 12389891);
  });
}
