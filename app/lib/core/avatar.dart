/// 用户身份件（2026-10-14 件⑥）：内置矢量头像集 + 随机昵称生成。
///
/// 设计与合规：
/// - **零上传**：头像=内置 12 组合（Material 图标 Apache-2.0 × 色盘），只存
///   id（users.avatar_id '1'..'12'）——无图片文件、无上传通道、无版权负担。
/// - **随机昵称**=业务数据种子（词表组合，同位置词典性质——非 UI 文案，
///   不走 l10n：各语言用户名常为本地语汇，随机名仅注册默认值可随时改）。
/// - 身份位语义：右上角全局条盾标 → 用户头像（身份位替换品牌位）；未登录/
///   未设置头像回落盾标（导航语义不变=打开设置）。
library;

import 'dart:convert' show base64Decode;
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;

import 'config.dart' show avatarPickerExtent, avatarPickerItem, avatarImageSize;
import 'brand_mark.dart' show BrandMark;
import 'photo_source.dart' show pickPhotoSource;

/// 头像条目：图标 + 底色（纯色底+白图标——深浅主题均和谐）
class AvatarSpec {
  final IconData icon;
  final Color color;
  const AvatarSpec(this.icon, this.color);
}

/// 内置 12 头像（index 0 = id '1'）
const kAvatarSpecs = <AvatarSpec>[
  AvatarSpec(Icons.pets, Color(0xFF3949AB)), // 爪印·靛蓝
  AvatarSpec(Icons.cruelty_free, Color(0xFF00897B)), // 兔·teal
  AvatarSpec(Icons.flutter_dash, Color(0xFF5E35B1)), // 雀·深紫
  AvatarSpec(Icons.eco, Color(0xFF43A047)), // 叶·绿
  AvatarSpec(Icons.local_florist, Color(0xFF7CB342)), // 花束·浅绿（grass 不在当前 MaterialIcons 字体集）
  AvatarSpec(Icons.filter_vintage, Color(0xFFD81B60)), // 花·洋红
  AvatarSpec(Icons.wb_sunny, Color(0xFFF4511E)), // 日·橙红
  AvatarSpec(Icons.nights_stay, Color(0xFF1E88E5)), // 月·蓝
  AvatarSpec(Icons.auto_awesome, Color(0xFFFDD835)), // 星·琥珀
  AvatarSpec(Icons.rocket_launch, Color(0xFF6D4C41)), // 火箭·棕
  AvatarSpec(Icons.directions_bike, Color(0xFF039BE5)), // 单车·天蓝
  AvatarSpec(Icons.emoji_nature, Color(0xFF8E24AA)), // 蜂花·紫
];

/// 合法头像 id 集（'1'..'12'）
final kAvatarIds = kAvatarSpecs.asMap().entries.map((e) => '${e.key + 1}').toSet();

/// id → spec（null=未知 id）
AvatarSpec? avatarSpecOf(String? id) {
  if (id == null) return null;
  final i = int.tryParse(id);
  if (i == null || i < 1 || i > kAvatarSpecs.length) return null;
  return kAvatarSpecs[i - 1];
}

/// 随机头像 id
String randomAvatarId() => '${Random().nextInt(kAvatarSpecs.length) + 1}';

/// 头像徽标（身份位统一件）：内置 id → 图标×色盘；'data:...' → 内嵌
/// base64 图（账号体系批 2026-10-16：自定义头像入密文——公开 URL 链路
/// 已撤；历史 'custom:ts' 值无 URL 可拼=回落盾标，用户重设即迁移）。
/// id 缺失/未知 → 回落盾标（设置入口语义不变）。
/// [size]=直径；[fallbackShield]=true 显盾标回落（全局条身份位），
/// false 显中性 person 图标（表单选择器等非导航场景）。
class AvatarBadge extends StatelessWidget {
  const AvatarBadge(
      {super.key, this.avatarId, this.size = 32, this.fallbackShield = true});

  final String? avatarId;
  final double size;
  final bool fallbackShield;

  @override
  Widget build(BuildContext context) {
    // 内嵌 base64（密文 profile 里的自定义头像）
    final id = avatarId;
    if (id != null && id.startsWith('data:')) {
      final b64 = id.substring(id.indexOf(',') + 1);
      final bytes = base64TryDecode(b64);
      if (bytes != null) {
        return CircleAvatar(
          radius: size / 2,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
          backgroundImage: MemoryImage(bytes),
        );
      }
    }
    final spec = avatarSpecOf(avatarId);
    if (spec == null) {
      final fg = Theme.of(context).colorScheme.onSurfaceVariant;
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
        // 品牌标回落（2026-11-07 图标批：盾形退役→双凹夹菱，商标同几何）
        child: fallbackShield
            ? BrandMark(size: size * 0.5, color: fg)
            : Icon(Icons.person_outline, size: size * 0.6, color: fg),
      );
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: spec.color,
      child: Icon(spec.icon, size: size * 0.58, color: Colors.white),
    );
  }
}

/// 自定义头像图片处理（验收批）：centerCrop 方形 → 256px → Jpeg(85)。
/// 返回 null=解码失败（调用方提示重选）；输出 ≤256KB 由 server 双重把关。
Uint8List? processAvatarImage(Uint8List bytes) {
  final src = img.decodeImage(bytes);
  if (src == null) return null;
  final side = src.width < src.height ? src.width : src.height;
  final cropped = img.copyCrop(src,
      x: (src.width - side) ~/ 2,
      y: (src.height - side) ~/ 2,
      width: side,
      height: side);
  final resized = img.copyResize(cropped,
      width: avatarImageSize(), height: avatarImageSize());
  return Uint8List.fromList(img.encodeJpg(resized, quality: 85));
}
/// base64 容错解码（损坏 data URL → null 回落）
Uint8List? base64TryDecode(String s) {
  try {
    return Uint8List.fromList(base64Decode(s));
  } catch (_) {
    return null;
  }
}

/// 随机昵称词表（形容词 × 名物，144 组合）——注册默认值，可随时改
const _nickAdjectives = [
  '安静的', '勇敢的', '温柔的', '快乐的', '机智的', '好奇的',
  '沉稳的', '灵动的', '认真的', '浪漫的', '活泼的', '淡然的',
];
const _nickNouns = [
  '海豚', '山雀', '云杉', '萤火虫', '鲸鱼', '北极星',
  '蒲公英', '小狐狸', '橘猫', '信天翁', '苔藓', '温泉',
];

/// 随机昵称（如「安静的海豚」）
String randomDisplayName() {
  final r = Random();
  return '${_nickAdjectives[r.nextInt(_nickAdjectives.length)]}'
      '${_nickNouns[r.nextInt(_nickNouns.length)]}';
}

/// 头像选择器统一件（件⑥+验收批；账号体系批 2026-10-16 改内嵌）：内置
/// 12 头像 +「拍照/相册」格（自定义——[onCustomPick] 注入处理链：收原始
/// 字节，返回**头像值**（data URL）或 null=失败/取消；null 回调=不显示
/// 相机格，如注册弹层（尚无本地存储上下文））。横向滚动，选中=主色描边
/// 圈；custom 当前值（data URL）显示为「自定义」格。
class AvatarPicker extends StatelessWidget {
  const AvatarPicker(
      {super.key,
      required this.selectedId,
      required this.onChanged,
      this.onCustomPick,
      this.busy = false});

  final String selectedId;
  final ValueChanged<String?> onChanged;

  /// 自定义头像处理链（拍照/相册→处理→返回 data URL）；null=不显示入口
  final Future<String?> Function(Uint8List bytes)? onCustomPick;

  /// 上传处理中（相机格转圈、禁点）
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final hasCustom = selectedId.startsWith('data:');
    return SizedBox(
      height: avatarPickerExtent(),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // 拍照/相册格（照片来源统一件 pickPhotoSource 在处理链内调度——
          // 本格只管触发；来源选取纪律：UI 禁止直连 image_picker）
          if (onCustomPick != null)
            _pickerCell(
              context,
              selected: false,
              child: busy
                  ? SizedBox(
                      width: avatarPickerItem() * 0.5,
                      height: avatarPickerItem() * 0.5,
                      child: const CircularProgressIndicator(strokeWidth: 2))
                  : Icon(Icons.add_a_photo_outlined,
                      size: avatarPickerItem() * 0.45,
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
              onTap: () async {
                // 来源选取（拍照/相册）统一入口
                final picked = await pickPhotoSource(context);
                if (picked == null) return;
                final v = await onCustomPick!(picked.bytes);
                if (v != null) onChanged(v);
              },
            ),
          // 当前自定义头像格（选中态；可再点相机格换新——内嵌 data URL）
          if (hasCustom)
            _pickerCell(
              context,
              selected: true,
              child: AvatarBadge(
                  avatarId: selectedId,
                  size: avatarPickerItem(),
                  fallbackShield: false),
              onTap: () {},
            ),
          for (var i = 0; i < kAvatarSpecs.length; i++)
            _pickerCell(
              context,
              selected: '${i + 1}' == selectedId,
              child: AvatarBadge(
                  avatarId: '${i + 1}',
                  size: avatarPickerItem(),
                  fallbackShield: false),
              onTap: () => onChanged('${i + 1}'),
            ),
        ],
      ),
    );
  }

  Widget _pickerCell(BuildContext context,
      {required bool selected, required Widget child, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(avatarPickerItem()),
        child: Container(
          width: avatarPickerExtent() - 4,
          height: avatarPickerExtent() - 4,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 2,
              color: selected
                  ? Theme.of(context).colorScheme.primary
                  : Colors.transparent,
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
