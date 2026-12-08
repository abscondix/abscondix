/// 照片来源统一选取模块锚（2026-10-02 问题②批）。
///
/// 覆盖：移动端底部弹层（拍照/相册两源）→ image_picker 委托调用 →
/// (bytes, ext) 返回；扩展名提取纯函数（小写化/回落）。桌面/Web 分支=
/// 旧 openFile 行为原样迁移不另测（平台通道不进单测，行为由 e2e 兜）。
///
/// 注意：testWidgets 是 FakeAsync 区——真实文件 IO（dart:io）在其中永不
/// 完成（挂死实锚），故 XFile 用 fromData 构造（name 为空→模块回落 jpg，
/// 真机 pickImage 必带路径名不受此影响）；小写化逻辑走纯函数单测。
library;

import 'package:flutter/foundation.dart' show Uint8List;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import 'package:abscondix/core/photo_source.dart';
import 'package:abscondix/l10n/app_localizations.dart';

void main() {
  test('扩展名提取：小写化/无扩展回落/尾点回落', () {
    expect(photoExtOf('IMG_20261002.JPG'), 'jpg');
    expect(photoExtOf('pic.HEIC'), 'heic');
    expect(photoExtOf('a.b.webp'), 'webp');
    expect(photoExtOf('noext'), 'jpg');
    expect(photoExtOf('trailing.'), 'jpg');
  });

  testWidgets('移动端弹层：拍照/相册两源，拍照返回字节+回落扩展名', (tester) async {
    final picked = <ImageSource>[];
    photoSourceDesktopLike = () => false;
    imagePickerDelegate = (source) async {
      picked.add(source);
      return XFile.fromData(Uint8List.fromList([1, 2, 3]),
          mimeType: 'image/jpeg'); // fromData 不保留 name→回落 jpg
    };
    addTearDown(() {
      photoSourceDesktopLike =
          () => true; // Mac 测试机默认桌面分支，恢复现场防污染他测
      imagePickerDelegate = (source) => ImagePicker().pickImage(source: source);
    });

    PickedPhoto? result;
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (ctx) => TextButton(
            onPressed: () async {
              result = await pickPhotoSource(ctx);
            },
            child: const Text('pick'),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    // 中文环境弹层两源
    expect(find.text('拍照'), findsOneWidget, reason: '拍照入口缺失');
    expect(find.text('从相册选择'), findsOneWidget, reason: '相册入口缺失');

    await tester.tap(find.text('拍照'));
    await tester.pumpAndSettle();
    expect(picked, [ImageSource.camera], reason: '拍照应走 camera 源');
    expect(result, isNotNull, reason: '选取结果为空');
    expect(result!.bytes, Uint8List.fromList([1, 2, 3]));
    expect(result!.ext, 'jpg');
  });

  testWidgets('相册源走 gallery；取消弹层返回 null 不调委托', (tester) async {
    final picked = <ImageSource>[];
    photoSourceDesktopLike = () => false;
    imagePickerDelegate = (source) async {
      picked.add(source);
      return XFile.fromData(Uint8List.fromList([9]));
    };
    addTearDown(() {
      photoSourceDesktopLike = () => true;
      imagePickerDelegate = (source) => ImagePicker().pickImage(source: source);
    });

    PickedPhoto? result = PickedPhoto(Uint8List.fromList([0]), 'x');
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (ctx) => TextButton(
            onPressed: () async {
              result = await pickPhotoSource(ctx);
            },
            child: const Text('pick'),
          ),
        ),
      ),
    ));

    // 相册源
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('从相册选择'));
    await tester.pumpAndSettle();
    expect(picked, [ImageSource.gallery]);
    expect(result, isNotNull);

    // 取消（点弹层外屏障）→ null、零委托调用
    await tester.tap(find.text('pick'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(result, isNull, reason: '取消应返回 null');
    expect(picked.length, 1, reason: '取消不应触发选取委托');
  });
}
