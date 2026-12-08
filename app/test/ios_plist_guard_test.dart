/// iOS Info.plist 权限键守卫（2026-12-04 扫码登录实锚立档）：
///
/// 实锚：iPhone 连局域网服务器报「网络错误（服务器不可达）」——根因是
/// iOS 14+ 本地网络权限：连接私有网段（192.168.x 等）触发权限检查，
/// **Info.plist 缺 NSLocalNetworkUsageDescription = 系统静默拒绝**
/// （不弹窗、连接直接失败、ClientException）。Android 无此机制故同 URL
/// 正常——两端差异掩盖了缺失。
///
/// 同类问题的共同形态：**权限键缺失 = 无报错静默故障**（编译过、测试绿、
/// 真机挂）。本守卫钉死 App 实际用到的全部 iOS 权限键；新功能用到新权限
/// （定位/蓝牙/通讯录…）时同步加断言——删键/漏键在 CI 即红。
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 轻量 plist 值提取（不引 xml 依赖）：`<key>K</key>` 后首个 `<string>V</string>`。
String? plistString(String src, String key) {
  final m = RegExp(
    '<key>$key</key>\\s*<string>([^<]*)</string>',
    dotAll: true,
  ).firstMatch(src);
  return m?.group(1)?.trim();
}

/// bool 键：`<key>K</key>` 后首个 `<true/>`。
bool plistBool(String src, String key) {
  final m = RegExp('<key>$key</key>\\s*<true/>').firstMatch(src);
  return m != null;
}

void main() {
  final src = File('ios/Runner/Info.plist');
  TestWidgetsFlutterBinding.ensureInitialized();

  test('plist 文件存在且可读（防止路径挪动后守卫静默失效）', () {
    expect(src.existsSync(), isTrue,
        reason: 'ios/Runner/Info.plist 不存在——守卫本身失效需先修路径');
    expect(src.readAsStringSync(), contains('CFBundleIdentifier'));
  });

  test('本地网络权限键（2026-12-04 扫码登录实锚：缺键=连局域网服务器静默失败）',
      () {
    final v = plistString(src.readAsStringSync(), 'NSLocalNetworkUsageDescription');
    expect(v, isNotNull,
        reason: '缺 NSLocalNetworkUsageDescription：iOS 14+ 连私有网段被系统'
            '静默拒绝，不弹权限框——App 连局域网服务器必失败');
    expect(v!.isNotEmpty, isTrue, reason: '用途描述不能为空串（App 审核也要求非空）');
  });

  test('ATS 本地网络豁免（防御走系统网络栈的未来组件）', () {
    final s = src.readAsStringSync();
    expect(s, contains('<key>NSAppTransportSecurity</key>'));
    expect(plistBool(s, 'NSAllowsLocalNetworking'), isTrue,
        reason: '本地网络明文豁免缺失：用户配置 http:// 局域网基址时'
            '走 ATS 的组件会被拦');
    expect(s.contains('<key>NSAllowsArbitraryLoads</key>'), isFalse,
        reason: '禁开 NSAllowsArbitraryLoads 大门（公网仍必须 https）');
  });

  test('既有权限键完整性（相机/麦克风/相库/FaceID——防误删）', () {
    final s = src.readAsStringSync();
    for (final k in [
      'NSCameraUsageDescription',
      'NSMicrophoneUsageDescription',
      'NSPhotoLibraryUsageDescription',
      'NSFaceIDUsageDescription',
    ]) {
      expect(plistString(s, k), isNotNull, reason: '权限键 $k 被删——对应功能将静默故障');
    }
  });
}
