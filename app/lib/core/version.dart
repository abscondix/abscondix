/// 语义版本比较（2026-09-19 检查更新）：纯函数、可测。
///
/// 支持 "1.9.5+27" / "1.9.6" 形式；`+N` 为构建号，参与比较。非法/空 → 不可比较。
library;

class AppVersion implements Comparable<AppVersion> {
  const AppVersion(this.major, this.minor, this.patch, this.build);

  final int major;
  final int minor;
  final int patch;
  final int build;

  /// 解析；非法返回 null。
  static AppVersion? parse(String raw) {
    final t = raw.trim();
    if (t.isEmpty) return null;
    final plus = t.indexOf('+');
    final core = plus < 0 ? t : t.substring(0, plus);
    final build = plus < 0 ? 0 : int.tryParse(t.substring(plus + 1));
    if (build == null || build < 0) return null;
    final parts = core.split('.');
    if (parts.length != 3) return null;
    final nums = [for (final p in parts) int.tryParse(p)];
    if (nums.any((n) => n == null || n < 0)) return null;
    return AppVersion(nums[0]!, nums[1]!, nums[2]!, build);
  }

  @override
  int compareTo(AppVersion other) {
    if (major != other.major) return major - other.major;
    if (minor != other.minor) return minor - other.minor;
    if (patch != other.patch) return patch - other.patch;
    return build - other.build;
  }

  @override
  String toString() => '$major.$minor.$patch+$build';
}

/// [latest] 是否比 [current] 新；任一不可解析 → false（宁可漏报不误报）。
bool isNewerVersion(String current, String latest) {
  final c = AppVersion.parse(current);
  final l = AppVersion.parse(latest);
  if (c == null || l == null) return false;
  return l.compareTo(c) > 0;
}
