import 'dart:io' show Platform;

/// 桌面/Web 判定默认值（io 档：移动端=false → 走拍照/相册弹层）。
bool get photoSourceDesktopLikeDefault =>
    Platform.isLinux || Platform.isMacOS || Platform.isWindows;
