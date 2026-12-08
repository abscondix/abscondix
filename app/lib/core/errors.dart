/// 领域错误（P4 错误码化，2026-09-27）：
/// dao/service 抛 **错误码** 而非硬编码中文文案——UI 层经
/// `errorMessageOf(l10n, e)` 映射为当前语言文案。
///
/// 设计要点：**继承 ArgumentError**——存量 `on ArgumentError` 捕获与
/// 字段级内联映射（err.name）零破坏；`message` 保留中文兜底文案
/// （迁移期兼容，未接线 errorMessageOf 的显示点不退化）。
library;

/// 错误码注册表（唯一事实源）——护栏 check_error_codes.py 扫描本表
/// 校验 arb 双语键齐全（命名约定：code snake_case → arb 键 errCamelCase）。
/// code → 中文兜底文案（唯一事实源）——护栏 check_error_codes.py 校验
/// 与 arb 双语键对齐。AppException.message 取此映射：未走 errorMessageOf
/// 的存量裸 '$e' 显示点行为与迁移前逐字兼容（英文用户在这些路径看中文，
/// 直至显示点逐步接入统一出口）。
const kErrorMessagesZh = <String, String>{
  'sch_title_empty': '标题不能为空',
  'sch_date_format': '日期须为 yyyy-MM-dd',
  'sch_time_format': '时间须为 HH:mm',
  'sch_kind_unknown': '未知类型',
  'sch_repeat_unknown': '未知重复',
  'vlt_site_empty': '名称不能为空',
  'vlt_user_empty': '账号不能为空',
  'vlt_secret_empty': '密钥/号码不能为空',
  'vlt_type_unknown': '未知条目类型',
  'vlt_totp_base32': 'TOTP 密钥须为 Base32 格式',
  'item_kind_empty': '种类不能为空',
  'item_ref_empty': '物品不能为空',
  'item_name_empty': '物品名不能为空',
  'item_category_empty': '分类不能为空',
  'item_quantity_min': '数量必须 ≥ 1',
  'item_return_days_min': '退货/试用期天数必须 ≥ 1',
  'item_status_empty': '状态不能为空',
  'item_not_found': '物品不存在或已删除',
  'event_type_empty': '事件类型不能为空',
  'event_date_format': '日期须为 yyyy-MM-dd',
  'event_return_date_format': '约定归还日须为 yyyy-MM-dd',
  'icat_name_empty': '分类名不能为空',
  'icat_kind_empty': '种类不能为空',
  'visit_date_format': '就诊日期须为 yyyy-MM-dd',
  'visit_followup_date_format': '复诊日期须为 yyyy-MM-dd',
  'metric_date_format': '测量日期须为 yyyy-MM-dd',
  'metric_type_empty': '指标类型不能为空',
  'metric_value_empty': '数值不能为空',
  'med_name_empty': '药品名不能为空',
  'med_times_count': '每日时刻须 1~{max} 个',
  'med_time_format': '时刻须为 HH:mm',
  'med_start_date_format': '起始日期须为 yyyy-MM-dd',
  'med_end_date_format': '结束日期须为 yyyy-MM-dd',
  'med_end_before_start': '结束日期不能早于起始日期',
  'exam_date_format': '检查日期须为 yyyy-MM-dd',
  'exam_kind_empty': '检查种类不能为空',
  'acc_name_empty': '账户名不能为空',
  'acc_kind_unknown': '未知账户类型',
  'acc_currency_unknown': '未知币种（常用集）',
  'acc_not_found': '账户不存在或已删除',
  'acc_transfer_same': '转出转入不能是同一账户',
  'acc_amount_positive': '金额必须为正',
  'acc_to_amount_positive': '到账金额必须为正',
  'txn_kind_invalid': '必须为 expense|income',
  'txn_amount_positive_int': '金额必须为正整数（分）',
  'txn_ref_missing': '账本/分类不能为空',
  'book_name_empty': '账本名不能为空',
  'cat_name_empty': '分类名不能为空',
  'cat_kind_invalid': '分类类型必须为 expense|income',
  'share_conflict_ancestor': '该内容已由上级共享范围（域/分类）覆盖——请先在共享范围树取消上级，再调整单条',
  'hibp_key_invalid': 'HIBP API key 无效（检查订阅与 key）',
  'hibp_rate_limited': 'HIBP 限流，稍后再试',
  'hibp_query_failed': '泄露查询失败（HTTP {status}）',
  'hibp_password_check_failed': '密码检查失败（HTTP {status}）',
  'hibp_email_invalid': '邮箱格式不正确',
  'kit_contacts_range': '联系人须为 1-{max} 个',
  'kit_slot_duplicate': '联系人槽位重复，请调整后重试',
  'kit_config_unavailable': '本地配置不可用（密钥未解锁或未配置）',
  'fc_direction_unknown': '方向必须为支出|收入',
  'fc_amount_positive': '金额必须为正整数（分）',
  'fc_date_format': '日期须为 yyyy-MM-dd',
  'fc_repeat_unknown': '未知重复',
  'fc_until_format': '重复截止须为 yyyy-MM-dd',
  'fc_until_before_date': '重复截止不能早于预期日期',
  'fc_certainty_unknown': '未知确定性档位',
  'net_unreachable': '网络错误（服务器不可达）',
  'member_name_empty': '成员名不能为空',
  'sync_not_configured': '请先配置服务器地址与 Token',
  'e2ee_already_enabled': '服务器已启用过 E2EE——直接点「输入主口令解锁」输入原口令即可，重新启用会生成新密钥导致旧数据无法解密',
  'e2ee_local_data_no_envelope': '本机存在旧密钥加密的数据，而服务器上没有对应的密钥信封：重新启用会让这些数据永久无法解密。请先连接原服务器恢复密钥（更换账号并输入原主口令），或确认放弃后「清空本机数据」',
  'e2ee_other_device_enabled': '另一台设备已先启用 E2EE。请点「输入主口令解锁」并用原主口令恢复，重新启用会导致旧数据无法解密',
  'e2ee_envelope_missing': '服务器上没有密钥信封（先在原设备启用）',
  'e2ee_envelope_incomplete': '服务器密钥信封不完整（缺 wrapped_dek）',
  'e2ee_recovery_unsupported': '服务器版本不支持恢复码，请先升级 server',
  'e2ee_recovery_envelope_missing': '服务器上没有恢复码信封（先在原设备生成恢复码）',
  'e2ee_recovery_envelope_incomplete': '服务器恢复码信封不完整（缺 wrapped_dek）',
  'e2ee_no_local_recovery_envelope': '本机没有恢复码信封',
  'e2ee_key_mismatch_server': '本机密钥与服务器信封不一致，且该口令无法解开服务器信封。本机旧钥匙已停用；请用服务器当前主口令解锁或走恢复码',
  'e2ee_pass_wrong': '口令不正确（已同时尝试服务器信封）。若最近在其他设备改过口令，请输入最新口令；仍失败请检查网络后重试',
  'e2ee_locked_hint': '已锁定，输入主口令解锁后自动同步',
  'e2ee_decrypt_mismatch': '解密失败：本机密钥与服务器密文不匹配——若在新设备/重装后，请用「输入主口令解锁」恢复密钥',
  'group_key_envelope_missing': '本机缺少该组密钥信封，请用邀请码重新加入',
  'group_member_keys_missing': '成员身份公钥缺失（{count} 人），轮换中止',
  'group_member_keys_unavailable': '无法获取成员身份公钥，暂不能轮换',
  'group_invite_envelope_missing': '邀请缺少密钥信封',
  'group_key_not_ready': '已加入组，但组密钥未就绪',
  'group_key_unavailable': '组密钥不可用，请重新进入该组',
  'sub_category_create_failed': '分类创建失败',
};

/// 领域错误：code=注册表成员；field 供表单逐字段内联（InlineFormErrors）；
/// params 供文案插值（如上限值）。
class AppException extends ArgumentError {
  final String code;
  final Map<String, String> params;

  AppException(this.code, {String? field, this.params = const {}})
      : super.value(null, field, kErrorMessagesZh[code]);
}

/// 领域异常公共基类（审查 CR-A1a-009 / CR-A1b-008 收口）：加密/传输/备份
/// 五类异常近同构（message + 可选 code）——单一实现，子类仅声明类型。
/// 与 [AppException]（错误码注册表体系）互补：本类为「带码类型化异常」的
/// 最小基座；`is` 判定与 errorMessageOf 映射不受继承影响。
abstract class DomainException implements Exception {
  const DomainException(this.message, {this.code});

  final String message;

  /// P4.5 错误码（errorMessageOf 映射 l10n；null=动态 message 原文）
  final String? code;

  @override
  String toString() => message;
}
