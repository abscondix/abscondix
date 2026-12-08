/// 增强脱敏模型资产清单与下载策略（P4 批1b，2026-09-18 项目决策）。
///
/// 模型：Wismut/nym-pii-multilingual int8（MIT；41 类 PII/23 语种）——
/// 唯一入选模型。SHA256 取自 HuggingFace
/// LFS 权威值（tree API oid）——**硬编码在 app 内**，与下载源无关：
/// hf-mirror 是第三方反代，任何源下载后必须过校验。
///
/// 下载策略（省服务器带宽——镜像免费流量优先）：
/// - 国内设备：hf-mirror 优先 → 超时/失败 → 服务器兜底（国内址 || 国外址 || 同步服务器）
/// - 国外设备：huggingface 优先 → 超时/失败 → 服务器兜底（国外址 || 国内址 || 同步服务器）
/// - 超时判定（config 取参）：首字节 ≤3min；整文件完成 ≤6min
/// - 兜底源走 server 认证路由（x-sync-token；所有档位含 free 可下）；
///   镜像源无 token
library;

class ModelAsset {
  const ModelAsset(this.file, this.sha256, this.sizeBytes);

  /// 落地文件名（Android app 私有目录 models/ 下）
  final String file;

  /// HuggingFace LFS 权威 SHA256（小写 hex）
  final String sha256;

  final int sizeBytes;
}

/// 模型两件套（onnx 375.7MB + tokenizer 12.4MB）
const kModelAssets = <ModelAsset>[
  ModelAsset(
    'model_int8.onnx',
    '07267f6072539bbf3ba67e4653274139fd2219f598befb5c48f237585cf876e3',
    375701127,
  ),
  ModelAsset(
    'tokenizer.json',
    'c299144e68dfec1dc536204a7ae3712710c5c6cade9269a83f5042250d47d8de',
    12389891,
  ),
];

const kRepo = 'Wismut/nym-pii-multilingual';
const kHfMirrorBase = 'https://hf-mirror.com/$kRepo';
const kHuggingFaceBase = 'https://huggingface.co/$kRepo';

/// 镜像源 → 文件 URL（免费源；无 token）
String mirrorFileUrl({required bool domestic, required String file}) =>
    '${domestic ? kHfMirrorBase : kHuggingFaceBase}/resolve/main/int8/$file';

/// 兜底源 → 文件 URL（认证路由；[host] 空=用同步服务器本身）
String hostFileUrl({required String host, required String file}) {
  final base = host.endsWith('/')
      ? host.substring(0, host.length - 1)
      : host;
  return '$base/models/$file';
}

/// 区域判定（时区 UTC+8=国内；非精确地理——仅源选择启发，失败有兜底链）
bool isDomesticRegion(Duration timeZoneOffset) =>
    timeZoneOffset == const Duration(hours: 8);

/// 兜底地址链：本区址 → 异区址 → 同步服务器（「可能只有一个托管服务器」）
String fallbackHostOf({
  required bool domestic,
  required String domesticHost,
  required String overseasHost,
  required String serverBase,
}) {
  final (first, second) =
      domestic ? (domesticHost, overseasHost) : (overseasHost, domesticHost);
  if (first.isNotEmpty) return first;
  if (second.isNotEmpty) return second;
  return serverBase;
}

/// 四件套总字节数（UI 展示用）
int get kModelTotalBytes =>
    kModelAssets.fold(0, (a, e) => a + e.sizeBytes);
