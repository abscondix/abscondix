#!/usr/bin/env python3
"""check_dup_blocks.py — 重复代码块扫描（lib+test 双域，2026-09-29 沉淀）。

口径：连续 N=8 行非平凡内容完全一致且出现在 ≥2 处 = 重复块组。
默认**报告模式**（exit 0）；--strict = 未入 ALLOW 名单的组即 fail
（供甄别完成后固化）。
输出按组聚合（同文件相邻块的展开不重复计），含位置与首行预览。
"""
import re
import sys
from collections import defaultdict
from pathlib import Path

REPO = Path(__file__).resolve().parent.parent
N = 8

# 甄别后的豁免（组指纹前 60 字符: 理由）——严格模式用
# 甄别基线（2026-10-04，fix-D3-freeze 固化）：豁免=测试/种子/DTO/结构样板；
# 待合并=fix-D3-merge（M1 逻辑/M3 工具/M2 UI）。合并一项即删对应条目；
# 新增重复（--strict 门禁）需在此登记理由。甄别依据 docs/code-review/dup-triage.md。
ALLOW = {
    '),\nSizedBox(height: blockGap()),\n],\n),\n),\n),\n);\n}': '豁免：结构样板（EmptyTaskCard/提示表单收尾，业务互异）',
    'shrinkWrap: true,\nphysics: const NeverScrollableScrollPhysic': '豁免：GridView 嵌 ListView 的固有收缩写法（资料页批A2 媒体网格与 album 同构——A3 迁移合并后自然消）',
    'final l10n = AppLocalizations.of(context)!;\nfinal kind = awa': '豁免：showDtSheet 类型选择弹窗样板（资料格 FAB 选择器批A3 与 addAlbumPhoto 四选同构——选择弹窗两行开头必然同形，批B 收纳化后并入统一选择件）',
    'physics: const NeverScrollableScrollPhysics(),\npadding: Edge': '豁免：同上（嵌套网格禁滚动标准参数的第二窗口位）',
    ']);\naddTearDown(c.dispose);\nawait tester.pumpWidget(Uncontro': '豁免：测试宿主搭建样板（资料页测试与 prefs_and_kinds 同构——测试样板豁免先例）',
    "import 'helpers.dart';\nvoid main() {\nlate AppDb db;\nsetUp(()": '豁免：测试公共宿主 import+main 头样板（place_fav 批A2 改直泡组件后与 form_inline 同头）',
    "onPreview: () => _previewPhoto(p, photoSvc),\nplaceholder: (l": '附件跨域批：thumb 闭包注入位两处同形（域差异=groupId 绑定），非逻辑重复',

    'maxLines: 1,\noverflow: TextOverflow.ellipsis,\nstyle: textCap': 'UI/UX 批②语义样式迁移产物（2026-10-07）：回收站页两处行末省略小字同款（caption+单行省略=列表行标准形态），抽取收益低于登记成本',
    'note: _note.text,\n);\n}\n});\n}\n@override\nWidget build(BuildCon': '豁免：表单保存尾部/构建头结构样板（runFormSave 已抽公共件）',
    '],\n),\n),\n),\nactions: formDialogActions(context,\nonDelete: wi': '豁免：公共件调用点样板（M2 抽取后留存）',
    '),\n),\n),\nactions: formDialogActions(context,\nonDelete: widge': '豁免：公共件调用点样板（M2 抽取后留存）',
    '),\n),\nactions: formDialogActions(context,\nonDelete: widget.e': '豁免：公共件调用点样板（M2 抽取后留存）',
    'OutlinedButton(\nonPressed: () async {\nfinal d = await pickLo': '豁免：公共件调用点样板（M2 抽取后留存）',
    'SizedBox(height: formGap()),\nnoteField(_note, l10n),\n],\n),\n)': '豁免：公共件调用点样板（M2 抽取后留存）',
    'noteField(_note, l10n),\n],\n),\n),\n),\nactions: formDialogActio': '豁免：公共件调用点样板（M2 抽取后留存）',
    'onPressed: () async {\nfinal ok = await confirmDangerous(dctx': '豁免：公共件调用点样板（M2 抽取后留存）',
    'final ok = await confirmDangerous(dctx,\ntitle: l10n.photoDel': '豁免：公共件调用点样板（M2 抽取后留存）',
    'title: l10n.photoDeleteTitle,\nmessage: l10n.photoDeleteConfi': '豁免：公共件调用点样板（M2 抽取后留存）',
    'message: l10n.photoDeleteConfirm,\nconfirmLabel: l10n.photoDe': '豁免：公共件调用点样板（M2 抽取后留存）',
    'confirmLabel: l10n.photoDelete,\nconfirmColor: context.tokens': '豁免：公共件调用点样板（M2 抽取后留存）',
    'confirmColor: context.tokens.dangerBright);\nif (!ok) return;': '豁免：公共件调用点样板（M2 抽取后留存）',
    'final d = await pickLocalDate(context,\ninitialDate: DateTime': '豁免：公共件调用点样板（M2 抽取后留存）',
    "'created_at': '2026-09-14T00:00:00.000000Z',\n'updated_at': '": '豁免：测试样板',
    "'created_at': t,\n'updated_at': t,\n'deleted': false,\n'domain'": '豁免：测试样板',
    "'ok';\n}\nvoid main() {\nlate AppDb db;\nlate _FakeModel fake;\ns": '豁免：测试样板',
    "'owner_id': 'u_alice_owner',\n'created_at': t,\n'updated_at': ": '豁免：测试样板',
    "'updated_at': t,\n'deleted': false,\n'domain': 'schedules',\n'l": '豁免：测试样板',
    '\'{"user_id":"u_bbb","display_name":"B名"}\', 200,\nheaders: {\'c': '豁免：测试样板',
    '(db, container) = await bootTestEnv(healthConsent: true, ext': '豁免：测试样板',
    '),\n),\n),\nactions: [\nTextButton(\nonPressed: () => Navigator.p': '豁免：弹层行动区结构样板（两对话框业务互异）',
    '),\n),\n);\n},\n);\n}\nreturn Column(\ncrossAxisAlignment: CrossAxi': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'late AppDb db;\nlate ProviderContainer container;\nsetUp(() {\n': '豁免：测试环境搭建样板（2026-10-24 键盘全量守卫与 album 同构——测试样板豁免）',
  'late ProviderContainer container;\nsetUp(() {\ndb = AppDb.test': '豁免：测试环境搭建样板（同上）',
  'setUp(() {\ndb = AppDb.test(NativeDatabase.memory());\ncontain': '豁免：测试环境搭建样板（同上）',
  '),\nTextButton(\nonPressed: () => showSwitchAccountDialog(cont': '豁免：键盘守卫测试宿主样板（2026-10-24 截图+Rect 双守卫与其他测试同构）',
  'TextButton(\nonPressed: () => showRegisterAccountDialog(conte': '豁免：键盘守卫测试宿主样板（2026-10-24 截图+Rect 双守卫与其他测试同构）',
  'TextButton(\nonPressed: () => showSwitchAccountDialog(context': '豁免：键盘守卫测试宿主样板（2026-10-24 截图+Rect 双守卫与其他测试同构）',
  'Widget host() {\nreturn UncontrolledProviderScope(\ncontainer:': '豁免：键盘守卫测试宿主样板（2026-10-24 截图+Rect 双守卫与其他测试同构）',
  'body: Builder(\nbuilder: (context) => Column(\nchildren: [\nTex': '豁免：键盘守卫测试宿主样板（2026-10-24 截图+Rect 双守卫与其他测试同构）',
  'late ProviderContainer container;\nsetUp(() {\n(db, container)': '豁免：键盘守卫测试 setUp 样板（两个守卫文件共用 helper 后残留同构）',
  "borderRadius: BorderRadius.vertical(top: Radius.circular(28)": '豁免：bottomSheet 参数样板（统一——刻意同构）',
  "clipBehavior: Clip.antiAlias,\\nshape: const RoundedRectangleB": '豁免：bottomSheet 参数样板',
  "context: context,\\nisScrollControlled: true,\\nuseSafeArea: tru": '豁免：bottomSheet 参数样板',
  "isScrollControlled: true,\\nuseSafeArea: true,\\nclipBehavior: C": '豁免：bottomSheet 参数样板',
  "return showModalBottomSheet<T>(\\ncontext: context,\\nisScrollCo": '豁免：bottomSheet 参数样板',
  "useSafeArea: true,\\nclipBehavior: Clip.antiAlias,\\nshape: cons": '豁免：bottomSheet 参数样板',
  "}) {\\nreturn showModalBottomSheet<T>(\\ncontext: context,\\nisScr": '豁免：bottomSheet 参数样板',
  '{super.key, this.title, required this.child, this.actions,\nt': '豁免：弹窗容器构造样板（2026-10-24 双轨分流：FormSheet=AlertDialog 与 FormSheetViewportLayout 同签名构造——刻意同构供调用方无痛切换）',
  ']);\naddTearDown(c.dispose);\nawait tester.pumpWidget(\nUncontr': '豁免：测试宿主搭建样板（2026-10-23 换号恢复码回归测试与 helpers 泛化宿主同构，甄别基线=测试样板豁免）',
  '),\n),\nactions: [\nTextButton(\nonPressed: () => Navigator.pop(': '豁免：弹层行动区结构样板（两对话框业务互异）',
    '],\n),\nactions: [\nTextButton(\nonPressed: () async {\nawait cop': '豁免：token 复制弹窗结构样板（2026-10-22 剪贴板统一批：admin token 弹与换号 token 弹同构，复制已收口 core/clipboard）',
    '),\n);\nif (ok != true) return;\nawait photoSvc.delete(p);\nif (': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '),\n);\n},\n);\n}\nreturn Column(\ncrossAxisAlignment: CrossAxisAl': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '),\n],\n),\n),\n),\nactions: [\nTextButton(\nonPressed: () => Navig': '豁免：弹层行动区结构样板（两对话框业务互异）',
    '),\n],\n),\n);\nif (ok != true) return;\nawait photoSvc.delete(p)': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '),\nactions: [\nTextButton(\nonPressed: () => Navigator.pop(ctx': '豁免：弹层行动区结构样板（两对话框业务互异）',
    '),\ntrailingText: trailingText,\ntrailingStyle: TextStyle(\nfon': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    ");\nMap<String, Object?> toWire() => {\n'uuid': uuid,\n'owner_i": '豁免：DTO/结构样板',
    ');\naddTearDown(() async {\ncontainer.dispose();\nawait db.clos': '豁免：测试样板',
    ');\nif (ok != true) return;\nawait photoSvc.delete(p);\nif (!mo': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    ');\n}\nreturn Column(\ncrossAxisAlignment: CrossAxisAlignment.s': '豁免：照片条带壳样板（预览/确认公共件已抽，列表状态各自管理）',
    ');\n},\n);\n}\nreturn Column(\ncrossAxisAlignment: CrossAxisAlign': '豁免：照片条带壳样板（预览/确认公共件已抽，列表状态各自管理）',
    # B3-008 参数化（thumbSize()+photoRowPad()*2 / radiusThumb）后，item_form 照片条带
    # 与 exam_photo_section 的窗口位移产生的同族结构壳（2026-10-05，理由同上一族）
    ');\n}\nfinal bytes = snap.data;\nreturn InkWell(\nonTap: bytes =': '豁免：照片条带壳样板（B3-008 参数化后窗口位移，族同 dup-triage.md）',
    '}\nfinal bytes = snap.data;\nreturn InkWell(\nonTap: bytes == n': '豁免：照片条带壳样板（B3-008 参数化后窗口位移，族同 dup-triage.md）',
    'final bytes = snap.data;\nreturn InkWell(\nonTap: bytes == nul': '豁免：照片条带壳样板（B3-008 参数化后窗口位移，族同 dup-triage.md）',
    'crossAxisAlignment: CrossAxisAlignment.start,\nchildren: [\nTe': '豁免：照片条带壳样板（B3-008 参数化后窗口位移，族同 dup-triage.md）',
    'children: [\nText(l10n.photoSectionTitle,\nstyle: TextStyle(fo': '豁免：照片条带壳样板（B3-008 参数化后窗口位移，族同 dup-triage.md）',
    'Text(l10n.photoSectionTitle,\nstyle: TextStyle(fontSize: font': '豁免：照片条带壳样板（B3-008 参数化后窗口位移，族同 dup-triage.md）',
    '.byType(Text)\n.evaluate()\n.map((e) => (e.widget as Text).dat': '豁免：测试样板',
    '.evaluate()\n.map((e) => (e.widget as Text).data)\n.whereType<': '豁免：测试样板',
    ".join(' | ');\nfail('滚动未找到 $f\\n当前页面文本：$texts');\n}\nfinal targe": '豁免：测试样板',
    '.map((e) => (e.widget as Text).data)\n.whereType<String>()\n.t': '豁免：测试样板',
    ".take(20)\n.join(' | ');\nfail('滚动未找到 $f\\n当前页面文本：$texts');\n}\nf": '豁免：测试样板',
    ".whereType<String>()\n.take(20)\n.join(' | ');\nfail('滚动未找到 $f\\": '豁免：测试样板',
    '@override\nFuture<SavedPhoto> save(Uint8List bytes, {required': '豁免：测试样板',
    '@override\nFuture<String> chat({\nrequired String baseUrl,\nreq': '豁免：测试样板',
    '@override\nFuture<String> testConnection({required String bas': '豁免：测试样板',
    '@override\nFuture<Uint8List?> read(String fileName, {String? ': '豁免：测试样板',
    '@override\nFuture<bool> exists(String fileName) async => file': '豁免：测试样板',
    '@override\nFuture<void> delete(String fileName) async => file': '豁免：测试样板',
    '@override\nFuture<void> delete(String fileName) async {\n_file': '豁免：测试样板',
    '@override\nFuture<void> wipeAll() async => files.clear();\n@ov': '豁免：测试样板',
    '@override\nFuture<void> writeRaw(String fileName, Uint8List b': '豁免：测试样板',
    '@override\nWidget build(BuildContext context) {\nfinal l10n = ': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '@override\nvoid dispose() {\n_ctrl.dispose();\nsuper.dispose();': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "DropdownMenuItem(\nvalue: '${u['user_id']}',\nchild: Text(\n'${": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'Future<SavedPhoto> save(Uint8List bytes, {required String ex': '豁免：测试样板',
    'Future<String> chat({\nrequired String baseUrl,\nrequired Stri': '豁免：测试样板',
    'Future<String> testConnection({required String baseUrl, requ': '豁免：测试样板',
    'Future<Uint8List?> read(String fileName, {String? fek}) asyn': '豁免：测试样板',
    'Future<bool> exists(String fileName) async => files.contains': '豁免：测试样板',
    'Future<void> delete(String fileName) async => files.remove(f': '豁免：测试样板',
    'Future<void> delete(String fileName) async {\n_files.remove(f': '豁免：测试样板',
    'Future<void> wipeAll() async => files.clear();\n@override\nFut': '豁免：测试样板',
    'Future<void> writeRaw(String fileName, Uint8List bytes) asyn': '豁免：测试样板',
    'LocaleNotifier(ref.watch(dbProvider), initial: const Locale(': '豁免：测试样板',
    'MasterKeyService _mk({MemoryKeyVault? vault}) => MasterKeySe': '豁免：测试样板',
    "String reply = '好的';\n@override\nFuture<String> chat({\nrequire": '豁免：测试样板',
    'String? cur = cat;\nwhile (cur != null && cur.isNotEmpty && !': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'String? org,\nString? department,\nString? doctor,\nString? chi': '豁免：visit/exam 姊妹实体参数列表天然同构（附件统一批 2026-10-16 补 photoMeta 后窗口成组；字段列表无合并价值）',
    'UncontrolledProviderScope(\ncontainer: container,\nchild: cons': '豁免：测试样板',
    'Widget app(Widget home) => UncontrolledProviderScope(\ncontai': '豁免：测试样板',
    'Widget build(BuildContext context) {\nfinal l10n = AppLocaliz': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    ']);\n});\ntearDown(() async {\ncontainer.dispose();\nawait db.cl': '豁免：测试样板',
    '],\n),\n),\n),\nactions: [\nTextButton(\nonPressed: () => Navigato': '豁免：弹层行动区结构样板（两对话框业务互异）',
    '],\n),\n);\nif (ok != true) return;\nawait photoSvc.delete(p);\ni': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '],\n),\nactions: [\nTextButton(\nonPressed: () async {\nawait Cli': '豁免：弹层行动区结构样板（两对话框业务互异）',
    '],\n);\naddTearDown(() async {\ncontainer.dispose();\nawait db.c': '豁免：测试样板',
    '_MemStore(this.cipherGetter);\nfinal Future<FieldCipher?> Fun': '豁免：测试样板',
    '_feks.remove(fileName);\n}\n@override\nFuture<bool> exists(Stri': '豁免：测试样板',
    '_files.remove(fileName);\n_feks.remove(fileName);\n}\n@override': '豁免：测试样板',
    '_note.dispose();\nsuper.dispose();\n}\nString _fmt(DateTime d) ': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '_working = false;\n});\n} catch (e) {\nif (!mounted) return;\nse': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'acquiredDate: _acquiredDate,\npriceCents: price,\nlocationRoom': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'addTearDown(() async {\ncontainer.dispose();\nawait db.close()': '豁免：测试样板',
    'addTearDown(c.dispose);\nawait tester.pumpWidget(\nUncontrolle': '豁免：测试样板',
    'applied++;\n}\n}\nreturn (applied: applied, skipped: skipped);\n': '豁免：测试样板',
    'argon2Memory: 16 * 1024,\nargon2Iters: 1,\nargon2Par: 1,\n);\nvo': '豁免：测试样板',
    'await PhotoFekCodec(cipher).encrypt(bytes);\nfiles[fileName] ': '豁免：测试样板',
    "await _rs.put('item_events', ItemEventEntry(\nuuid: uuid,\ncre": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "await db.rs.put('categories', Category(\nuuid: c.uuid,\ncreate": '豁免：业务种子样板',
    "await db.rs.put('item_categories', ItemCategory(\nuuid: c.uui": '豁免：业务种子样板',
    "await db.setMeta('ui_locale', 'zh');\nawait seedIfEmpty(db, l": '豁免：测试样板',
    "await seedIfEmpty(db, lang: 'zh', catalog: loadTestSeedCatal": '豁免：测试样板',
    "await seedItemsIfEmpty(db, lang: 'zh', catalog: loadTestSeed": '豁免：测试样板',
    'await setup(metaUser: uid);\nfinal book = (await db.ledgerDao': '豁免：测试样板',
    'await tester.pumpAndSettle(const Duration(milliseconds: 250)': '豁免：测试样板',
    'await tester.pumpWidget(\nUncontrolledProviderScope(\ncontaine': '豁免：测试样板',
    "await tester.pumpWidget(MaterialApp(\nlocale: const Locale('z": '豁免：测试样板',
    'await tester.pumpWidget(MaterialApp(\nlocalizationsDelegates:': '豁免：测试样板',
    'await tester.pumpWidget(host(mock));\nfor (var i = 0; i < 5; ': '豁免：测试样板',
    'backgroundColor: Colors.white,\neyeStyle: const QrEyeStyle(\ne': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "behaviorPassed: {\n'email2fa': true,\n'passwordManager': true,": '豁免：测试样板',
    'body: Builder(\nbuilder: (ctx) => TextButton(\nonPressed: () a': '豁免：测试样板',
    'bool _busy = false;\n@override\nvoid dispose() {\n_ctrl.dispose': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'border: const OutlineInputBorder()),\nitems: [\nfor (final u i': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'builder: (context) => Scaffold(\nbody: TextButton(\nonPressed:': '豁免：测试样板',
    'builder: (ctx) => TextButton(\nonPressed: () async {\nresult =': '豁免：测试样板',
    'calls.add((messages: messages));\nreturn reply;\n}\n@override\nF': '豁免：测试样板',
    'child: Text(title,\nstyle: TextStyle(\nfontSize: fontSizeSm(),': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'class _FakeModel implements ModelClient {\nfinal calls = <({L': '豁免：测试样板',
    'class _MemStore implements ItemPhotoStore {\n_MemStore(this.c': '豁免：测试样板',
    'container = ProviderContainer(overrides: [\ndbProvider.overri': '豁免：测试样板',
    'container.dispose();\nawait db.close();\n});\nFuture<void> pump': '豁免：测试样板',
    'container.dispose();\nawait db.close();\n});\nawait tester.pump': '豁免：测试样板',
    'container: container,\nchild: MaterialApp(\nlocalizationsDeleg': '豁免：测试样板',
    'context: context,\ninitialDate: DateTime.now(),\nfirstDate: Da': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "createdAt: j['created_at'] as String,\nupdatedAt: j['updated_": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'createdAt: now,\nupdatedAt: now,\nitemUuid: itemUuid,\neventTyp': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'createdAt: now,\nupdatedAt: now,\nname: zh ? c.zh : c.en,\nkind': '豁免：业务种子样板',
    'crossAxisAlignment: CrossAxisAlignment.start,\nmainAxisSize: ': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "db = AppDb.test(NativeDatabase.memory());\nawait db.setMeta('": '豁免：测试样板',
    'db = AppDb.test(NativeDatabase.memory());\nawait seedIfEmpty(': '豁免：测试样板',
    'db, () async => MemPhotoStore(), NoopPhotoClient())),\n]);\n})': '豁免：测试样板',
    'dbProvider.overrideWithValue(db),\nlocaleProvider.overrideWit': '豁免：测试样板',
    'dbProvider.overrideWithValue(db),\ntokenStoreProvider.overrid': '豁免：测试样板',
    'decoration: InputDecoration(\nlabelText: f.label,\nhelperText:': '豁免：输入装饰样板（PromptForm 与账号动作 _FormDialog 返回形态不同）',
    "deviceSelfLevel: 3,\nbehaviorPassed: {\n'email2fa': true,\n'pas": '豁免：测试样板',
    "expect(\nlogic.rowEffective(\ndomain: 'schedules',\ntable: 'sch": '豁免：测试样板',
    "fail('滚动未找到 $f\\n当前页面文本：$texts');\n}\nfinal target = f.first;\na": '豁免：测试样板',
    'files[fileName] = fileBytes;\nreturn SavedPhoto(file: fileNam': '豁免：测试样板',
    'files[name] = bytes;\nreturn SavedPhoto(file: name);\n}\n@overr': '豁免：测试样板',
    'final (fileBytes, fileName, fekEnv) =\nawait PhotoFekCodec(ci': '豁免：测试样板',
    'final Future<FieldCipher?> Function()? cipherGetter;\nfinal f': '豁免：测试样板',
    'final GroupInfo group;\nfinal List<ShareScopeEntry> scopes;\nf': '豁免：DTO/结构样板',
    'final List<ShareScopeEntry> scopes;\nfinal bool isOwner;\nfina': '豁免：DTO/结构样板',
    'final _ctrl = TextEditingController();\nbool _busy = false;\n@': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'final b = files[fileName];\nif (b == null) return null;\nif (f': '豁免：测试样板',
    'final bool isOwner;\nfinal String? myUid;\n@override\nWidget bu': '豁免：DTO/结构样板',
    'final c = ProviderContainer(overrides: [dbProvider.overrideW': '豁免：测试样板',
    'final calls = <({List<Map<String, String>> messages})>[];\nSt': '豁免：测试样板',
    "final cat = (await db.rs.scan('categories')).first;\nfinal tx": '豁免：测试样板',
    'final cipher = await cipherGetter?.call();\nif (cipher != nul': '豁免：测试样板',
    'final cipher = await cipherGetter?.call();\nif (cipher == nul': '豁免：测试样板',
    'final container = ProviderContainer(\noverrides: [\ndbProvider': '豁免：测试样板',
    'final db = AppDb.test(NativeDatabase.memory());\nawait db.set': '豁免：测试样板',
    "final e = ext.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'),": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'final files = <String, Uint8List>{};\nint _n = 0;\n@override\nF': '豁免：测试样板',
    "final group = GroupInfo(\ngroupId: 'g_1', name: '测试组', role: ": '豁免：测试样板',
    'final hit = chainCache[cat];\nif (hit != null) return hit;\nfi': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'final l10n = AppLocalizations.of(context)!;\nreturn Card(\nmar': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'final lines = f.readAsLinesSync();\nfor (var i = 0; i < lines': '豁免：测试样板',
    'final mock = MockClient((req) async => http.Response(\n\'{"use': '豁免：测试样板',
    "final name = 'plain-${_n++}.$ext';\nfiles[name] = bytes;\nretu": '豁免：测试样板',
    'final out = <String>{};\nString? cur = cat;\nwhile (cur != nul': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "final parentName = _nz(m['父分类']);\nfinal updated = _nz(m['upd": '豁免：DTO/结构样板',
    "final raw = lines[i];\nif (raw.contains('lint-ignore:')) {\nif": '豁免：测试样板',
    'final texts = find\n.byType(Text)\n.evaluate()\n.map((e) => (e.': '豁免：测试样板',
    "final updated = _nz(m['updated_at']) ?? _nowIso();\nreturn {\n": '豁免：DTO/结构样板',
    "final uuid = _nz(m['uuid']);\nif (uuid == null) return null;\n": '豁免：DTO/结构样板',
    "final uuid = newUuid();\nawait _rs.put('item_events', ItemEve": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'firstDate: DateTime(1990),\nlastDate: DateTime.now().add(cons': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'fontSize: fontSizeSm(),\ncolor: Theme.of(ctx).colorScheme.err': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "for (final u in widget.users)\nDropdownMenuItem(\nvalue: '${u[": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'for (var i = 0; i < lines.length; i++) {\nfinal raw = lines[i': '豁免：测试样板',
    'found: hashes.where(blobs.containsKey).toList(),\nmissing: ha': '豁免：测试样板',
    'group: group,\nscopes: scopes,\nisOwner: isOwner,\nmyUid: myUid': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "groupId: j['group_id'] as String?,\n);\nMap<String, Object?> t": '豁免：DTO/结构样板',
    "headers: {'content-type': 'application/json; charset=utf-8'}": '豁免：测试样板',
    'helperText: f.helper,\nhelperMaxLines: 2,\nborder: const Outli': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'home: Builder(\nbuilder: (context) => Scaffold(\nbody: TextBut': '豁免：测试样板',
    'home: Scaffold(\nbody: Builder(\nbuilder: (ctx) => TextButton(': '豁免：测试样板',
    "icon: j['icon'] as String?,\n);\nMap<String, Object?> toWire()": '豁免：DTO/结构样板',
    'if (!found) {\nfinal texts = find\n.byType(Text)\n.evaluate()\n.': '豁免：测试样板',
    'if (b == null) return null;\nif (fek == null) return b;\nfinal': '豁免：测试样板',
    'if (cat == null) return const {};\nfinal hit = chainCache[cat': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'if (cipher != null) {\nfinal (fileBytes, fileName, fekEnv) =\n': '豁免：测试样板',
    'if (cipher == null) return null;\nreturn PhotoFekCodec(cipher': '豁免：测试样板',
    'if (f.evaluate().isNotEmpty) found = true;\nif (!found) {\nfin': '豁免：测试样板',
    'if (fek == null) return b;\nfinal cipher = await cipherGetter': '豁免：测试样板',
    "if (fileName.length != 64 || !RegExp(r'^[a-f0-9]{64}$').hasM": '豁免：测试样板',
    'if (hit != null) return hit;\nfinal out = <String>{};\nString?': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "if (mounted) {\n_errs.set('form', errorMessageOf(AppLocalizat": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "if (uuid == null) return null;\nfinal updated = _nz(m['update": '豁免：DTO/结构样板',
    'initialDate: DateTime.now(),\nfirstDate: DateTime(1990),\nlast': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'int _n = 0;\n@override\nFuture<SavedPhoto> save(Uint8List byte': '豁免：测试样板',
    'isOwner: isOwner,\nmyUid: myUid,\ndata: e.data),\n),\n]);\n},\n);\n': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'itemPhotoStoreProvider.overrideWith((ref) => MemPhotoStore()': '豁免：测试样板',
    'items: [\nfor (final u in widget.users)\nDropdownMenuItem(\nval': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'labelText: f.label,\nhelperText: f.helper,\nhelperMaxLines: 2,': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'lastDate: DateTime.now().add(const Duration(days: 365 * 5)),': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'late AppDb db;\nlate ProviderContainer container;\nsetUp(() as': '豁免：测试样板',
    'late AppDb db;\nsetUp(() async {\ndb = AppDb.test(NativeDataba': '豁免：测试样板',
    'late ProviderContainer container;\nsetUp(() async {\n(db, cont': '豁免：测试样板',
    "locale: const Locale('zh'),\nhome: Scaffold(\nbody: Builder(\nb": '豁免：测试样板',
    "locale: const Locale('zh'),\nlocalizationsDelegates: AppLocal": '豁免：测试样板',
    'localeProvider.overrideWith((ref) =>\nLocaleNotifier(ref.watc': '豁免：测试样板',
    'localizationsDelegates: AppLocalizations.localizationsDelega': '豁免：测试样板',
    'locationRoom: _roomCtrl.text.trim().isEmpty ? null : _roomCt': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'locationSpot: _spotCtrl.text.trim().isEmpty ? null : _spotCt': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'mainAxisSize: MainAxisSize.min,\nchildren: [\nText(label,\nstyl': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'myUid: myUid,\ndata: e.data),\n),\n]);\n},\n);\n}\n}': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "note: j['note'] as String?,\n);\nMap<String, Object?> toWire()": '豁免：DTO/结构样板',
    "note: j['note'] as String?,\ngroupId: j['group_id'] as String": '豁免：DTO/结构样板',
    # v1.3 N3 事务清单批（2026-10-05）：指纹=多行块，与 head 展示不同
    "final t = title.trim();\nif (t.isEmpty) throw ArgumentError('": '豁免：checklist_dao insert/save 同构校验',
    "final now = nowUtcIso();\nfinal uuid = newUuid();\nawait _rs.p": '豁免：DAO insert 样板（forget/place_fav/checklist 共用形态）',
    "),\n]),\n],\n),\n),\n);\n},\n),": '豁免：弹层嵌套收尾括号样板（forget/checklist 编辑器同构）',
    "]),\n],\n),\n),\n);\n},\n),\n);": '豁免：弹层 children 收尾括号样板（同上）',

    'onPressed: () async {\nresult = await pickPhotoSource(ctx);\n}': '豁免：测试样板',
    'onPressed: _busy\n? null\n: () async {\nsetState(() => _busy = ': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'overrides: [\ndbProvider.overrideWithValue(db),\nlocaleProvide': '豁免：测试样板',
    'photoServiceProvider.overrideWith((ref) => PhotoService(\ndb,': '豁免：测试样板',
    'priceCents: price,\nlocationRoom: _roomCtrl.text.trim().isEmp': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'quantity: qty,\nreturnDays: returnDays,\nnote: _noteCtrl.text.': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'required List<Map<String, String>> messages,\n}) async {\ncall': '豁免：测试样板',
    'required String apiKey,\nrequired String model,\nrequired List': '豁免：测试样板',
    'required String baseUrl,\nrequired String apiKey,\nrequired St': '豁免：测试样板',
    'required String domain,\nrequired String level,\nString? table': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'required String eventType,\nrequired String eventDate,\nString': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'required String itemUuid,\nrequired String eventType,\nrequire': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'required String model,\nrequired List<Map<String, String>> me': '豁免：测试样板',
    'required this.isOwner,\nrequired this.myUid});\nfinal GroupInf': '豁免：DTO/结构样板',
    'required this.myUid});\nfinal GroupInfo group;\nfinal List<Sha': '豁免：DTO/结构样板',
    'required this.scopes,\nrequired this.isOwner,\nrequired this.m': '豁免：DTO/结构样板',
    "result = await pickPhotoSource(ctx);\n},\nchild: const Text('p": '豁免：测试样板',
    'return (\nfound: hashes.where(blobs.containsKey).toList(),\nmi': '豁免：测试样板',
    'return Column(\ncrossAxisAlignment: CrossAxisAlignment.start,': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'return PhotoFekCodec(cipher).decrypt(b, fek);\n}\n@override\nFu': '豁免：测试样板',
    'return SavedPhoto(file: fileName, fek: fekEnv);\n}\nfinal name': '豁免：测试样板',
    'return SavedPhoto(file: name);\n}\n@override\nFuture<Uint8List?': '豁免：测试样板',
    "return _allowedExt.contains(e) ? e : 'jpg';\n}\nstatic String ": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'return _files[fileName];\n}\n@override\nFuture<void> delete(Str': '豁免：测试样板',
    'return http.Response(\'{"error":{}}\', 401);\n});\ncontainer = P': '豁免：测试样板',
    'return reply;\n}\n@override\nFuture<String> testConnection({req': '豁免：测试样板',
    'returnDays: returnDays,\nnote: _noteCtrl.text.trim().isEmpty ': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'scopes: scopes,\nisOwner: isOwner,\nmyUid: myUid,\ndata: e.data': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'setUp(() async {\n(db, container) = await bootTestEnv(healthC': '豁免：测试样板',
    'setUp(() async {\ndb = AppDb.test(NativeDatabase.memory());\na': '豁免：测试样板',
    "sortOrder: (j['sort_order'] as num?)?.toInt() ?? 0,\nicon: j[": '豁免：DTO/结构样板',
    'static String _safeExt(String ext) {\nfinal e = ext.toLowerCa': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "static const _allowedExt = {'jpg', 'jpeg', 'png', 'webp', 'g": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'style: TextStyle(\nfontSize: fontSizeSm(),\ncolor: Theme.of(ct': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'style: TextStyle(\nfontWeight: FontWeight.w600, color: contex': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'super.dispose();\n}\n@override\nWidget build(BuildContext conte': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'supportedLocales: AppLocalizations.supportedLocales,\nhome: B': '豁免：测试样板',
    'supportedLocales: AppLocalizations.supportedLocales,\nhome: S': '豁免：测试样板',
    'supportedLocales: AppLocalizations.supportedLocales,\nlocale:': '豁免：测试样板',
    'tearDown(() async {\ncontainer.dispose();\nawait db.close();\n}': '豁免：测试样板',
    'this.note,\nthis.groupId,\n});\nfinal String uuid;\nfinal String': '豁免：DTO/结构样板',
    'this.note,\n});\nfinal String uuid;\nfinal String ownerId;\nfina': '豁免：DTO/结构样板',
    'this.sortOrder = 0,\nthis.icon,\n});\nfinal String uuid;\nfinal ': '豁免：DTO/结构样板',
    'tokenStoreProvider.overrideWithValue(tokens),\n]);\nawait db.s': '豁免：测试样板',
    'updatedAt: now,\nitemUuid: itemUuid,\neventType: eventType,\nev': '豁免：DTO/结构样板',
    'updater: _MockUpdater(),\ndestDirOverride: () async =>\nDirect': '豁免：测试样板',
    'uuid: c.uuid,\ncreatedAt: now,\nupdatedAt: now,\nkind: c.kind,\n': '豁免：业务种子样板',
    'uuid: c.uuid,\ncreatedAt: now,\nupdatedAt: now,\nname: zh ? c.z': '豁免：业务种子样板',
    "uuid: j['uuid'] as String,\ncreatedAt: j['created_at'] as Str": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'uuid: uuid,\ncreatedAt: now,\nupdatedAt: now,\nitemUuid: itemUu': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    'var found = false;\nouter:\nfor (final dir in [-260.0, 260.0])': '豁免：测试样板',
    'void main() {\nlate AppDb db;\nlate ProviderContainer containe': '豁免：测试样板',
    'void main() {\nlate AppDb db;\nlate TokenStore tokens;\nlate Pr': '豁免：测试样板',
    # ---- 2026-10-13 补登：2.0.0 重构批（P4b/P5/验收批）存量未登记组 ----
    # strict 在凭据规范批 verify 时暴露（此前批只跑了 analyze+test，未过本闸全链）。
    'message: l10n.schEmpty,\ntasks: [\n(\nicon: Icons.event_note_ou': '豁免：日程页两组相似空态构造（2026-09 P4b 批存量，2.0.0 已发版）',
    'tasks: [\n(\nicon: Icons.event_note_outlined,\nlabel: l10n.schA': '豁免：日程页两组相似空态构造（2026-09 P4b 批存量，2.0.0 已发版）',
    '),\nSizedBox(height: blockGap()),\n]),\n),\n);\n}\n@override\nWidge': '豁免：items/ledger 首页相似段尾结构（2026-09 验收批存量，2.0.0 已发版）',
    "onAskAi: (_) {},\naskAiLabel: '问 AI',\nsearchLabel: '搜索',\nsear": '豁免：面板测试两处相似构造（2026-09 验收批⑥ 存量）',
    "askAiLabel: '问 AI',\nsearchLabel: '搜索',\nsearchHint: 'hint'),\n": '豁免：面板测试两处相似构造（2026-09 验收批⑥ 存量）',
    'await tester.tap(find.descendant(\nof: find.byType(DtGlobalBa': '豁免：全局栏搜索钮 tap 测试样板（跨文件两用例同手势）',
    'of: find.byType(DtGlobalBar), matching: find.byIcon(Icons.se': '豁免：全局栏搜索钮 tap 测试样板（跨文件两用例同手势）',
    'void main() {\nlate AppDb db;\nlate _FakeModel fake;\nsetUp(() ': '豁免：测试样板',
    'void main() {\nlate AppDb db;\nsetUp(() async {\ndb = AppDb.tes': '豁免：测试样板',
    'void main() {\nlate AppDb db;\nsetUp(() {\ndb = AppDb.test(Nati': '豁免：测试样板',
    'while (cur != null && cur.isNotEmpty && !out.contains(cur)) ': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '{required this.group,\nrequired this.scopes,\nrequired this.is': '豁免：DTO/结构样板',
    '}\n@override\nvoid dispose() {\nif (!_committed) {\nunawaited(di': '豁免：exams/visits 姊妹表单 dispose 回收样板（CR-B4-013 同源模式；visits 附件补挂 2026-10-16 后同构成组）',
    'final deleted = <String>[];\n@override\nFuture<void> delete(It': '豁免：测试样板（捕获式 PhotoService fake——album/vault 测试同构）',
    '}\n@override\nFuture<String> testConnection({required String b': '豁免：测试样板',
    '}\n@override\nFuture<Uint8List?> read(String fileName, {String': '豁免：测试样板',
    '}\n@override\nFuture<void> delete(String fileName) async => fi': '豁免：测试样板',
    '}\n@override\nFuture<void> delete(String fileName) async {\n_fi': '豁免：测试样板',
    '}\n@override\nWidget build(BuildContext context) {\nfinal l10n ': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "}\nIconData _iconFor(String kind) => switch (kind) {\n'savings": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "}\nfinal name = 'plain-${_n++}.$ext';\nfiles[name] = bytes;\nre": '豁免：测试样板',
    '}\nif (f.evaluate().isNotEmpty) found = true;\nif (!found) {\nf': '豁免：测试样板',
    '}\nreturn Column(\ncrossAxisAlignment: CrossAxisAlignment.star': '豁免：照片条带壳样板（预览/确认公共件已抽，列表状态各自管理）',
    '}\nreturn http.Response(\'{"error":{}}\', 401);\n});\ncontainer =': '豁免：测试样板',
    "}\nstatic const _allowedExt = {'jpg', 'jpeg', 'png', 'webp', ": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '}\nvoid main() {\nlate AppDb db;\nlate _FakeModel fake;\nsetUp((': '豁免：测试样板',
    '}\nvoid noOverflow(WidgetTester tester, String where, String ': '豁免：测试样板',
    "}\n}\nIconData _iconFor(String kind) => switch (kind) {\n'savin": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '}\n}\nif (f.evaluate().isNotEmpty) found = true;\nif (!found) {': '豁免：测试样板',
    "} catch (e) {\nif (!mounted) return;\nsetState(() {\n_error = '": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '} catch (e) {\nif (!mounted) return;\nsetState(() {\n_error = e': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    "} on ArgumentError catch (err) {\nif (mounted) {\n_errs.set('f": '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '}) async {\ncalls.add((messages: messages));\nreturn reply;\n}\n': '豁免：测试样板',
    '});\nWidget app(Widget home) => UncontrolledProviderScope(\nco': '豁免：测试样板',
    '});\ncontainer = ProviderContainer(overrides: [\ndbProvider.ov': '豁免：测试样板',
    '});\ntearDown(() async {\ncontainer.dispose();\nawait db.close(': '豁免：测试样板',
    '});\n} catch (e) {\nif (!mounted) return;\nsetState(() {\n_error': '豁免：结构样板（人工甄别见 docs/code-review/dup-triage.md）',
    '},\n);\n}\nreturn Column(\ncrossAxisAlignment: CrossAxisAlignmen': '豁免：照片条带壳样板（预览/确认公共件已抽，列表状态各自管理）',
    "},\nchild: const Text('pick'),\n),\n),\n),\n));\nawait tester.tap(": '豁免：测试样板',
    # ---- 2026-10-08 P1 批登记（原型沙盒样板）----
    '@override\nWidget build(BuildContext context) {\nreturn Column': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'showModalBottomSheet<void>(\ncontext: context,\nisScrollContro': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'context: context,\nisScrollControlled: true,\nshowDragHandle: ': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'isScrollControlled: true,\nshowDragHandle: true,\nbackgroundCo': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'showDragHandle: true,\nbackgroundColor: ProtoTokens.surfaceCo': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'fontSize: 13,\nfontWeight: FontWeight.w800,\nheight: 1.0)),\n),': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'fontWeight: FontWeight.w800,\nheight: 1.0)),\n),\n),\n),\n),\n);\n}': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'borderSide: BorderSide.none),\ncontentPadding:\nconst EdgeInse': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'contentPadding:\nconst EdgeInsets.symmetric(horizontal: 16, v': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'const EdgeInsets.symmetric(horizontal: 16, vertical: 13),\n),': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    '),\n),\n),\nif (q.isNotEmpty)\nPadding(\npadding: const EdgeInset': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    ': ConstrainedBox(\nconstraints: const BoxConstraints(maxHeigh': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'constraints: const BoxConstraints(maxHeight: 300),\nchild: Li': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'child: ListView.builder(\nshrinkWrap: true,\nitemCount: items.': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    '),\nPadding(\npadding: const EdgeInsets.fromLTRB(20, 4, 20, 8)': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'Padding(\npadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),\nc': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),\nchild: Row': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'ListTile(\nonTap: () {},\nleading: Container(\nwidth: 46,\nheigh': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'onTap: () {},\nleading: Container(\nwidth: 46,\nheight: 46,\ndec': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'leading: Container(\nwidth: 46,\nheight: 46,\ndecoration: BoxDe': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'width: 46,\nheight: 46,\ndecoration: BoxDecoration(\ncolor: t.u': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'height: 46,\ndecoration: BoxDecoration(\ncolor: t.urgent\n? Pro': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'decoration: BoxDecoration(\ncolor: t.urgent\n? ProtoTokens.cor': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'color: t.urgent\n? ProtoTokens.coralContainer\n: ProtoTokens.s': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    '? ProtoTokens.coralContainer\n: ProtoTokens.surfaceContainerL': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'backgroundColor: ProtoTokens.surfaceContainerLow,\nshape: con': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    'shape: const RoundedRectangleBorder(\nborderRadius: BorderRad': '豁免：原型沙盒业务表单/列表样板（2026-10-08 P1 批；律 10 dogfood 改造后剩余，P3 逐域替换随沙盒退役）',
    # 2026-10-20 存量清零：结构性样板/平台双实现按族登记（真逻辑重复已合并——
    # confirmDangerous/confirmDialog、PhotoFekCodec、album 打开链、mime 推断、
    # vault 体检图标、textNotice）。
    '),\nFilledButton(\nonPressed: () => Navigator.pop(dctx, true),': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    'TextButton(\nonPressed: () => Navigator.pop(c),\nchild: Text(l': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    'TextButton(\nonPressed: () => Navigator.pop(dctx, false),\nchi': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    'actions: [\nTextButton(\nonPressed: () => Navigator.pop(c),\nch': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    'actions: [\nTextButton(\nonPressed: () => Navigator.pop(dctx, ': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    'child: Text(l10n.cancel),\n),\nFilledButton(\nonPressed: () => ': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    'onPressed: () => Navigator.pop(c),\nchild: Text(l10n.confirm)': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    'onPressed: () => Navigator.pop(dctx, false),\nchild: Text(l10': 'AlertDialog 行动区结构样板（业务确认动作/文案各异；sheet 族已走 formDialogActions）',
    '),\n],\nSizedBox(height: blockGap()),\n],\n),\n);\nreturn FormShee': 'FormSheet 收尾结构样板（blockGap/字段区后固定壳）',
    'actions: formDialogActions(\ncontext,\nonDelete: widget.existi': 'formDialogActions 统一件调用点样板（保存/删除动作回调各表单不同）',
    'if (context.mounted) Navigator.pop(context);\n},\nonConfirm: _': 'formDialogActions 统一件调用点样板（保存/删除动作回调各表单不同）',
    'final cipher = await _cipherGetter?.call();\nreturn await Pho': 'io/web 双实现 readThumb 同构（平台存储通道差异，非逻辑重复）',
    'return await PhotoFekCodec(cipher).decrypt(bytes, fek);\n} ca': 'io/web 双实现 readThumb 同构（平台存储通道差异，非逻辑重复）',
    '} catch (_) {\nreturn null; // 缩略图是缓存：损坏即 miss 重生成，不阻断\n}\n}\n@o': 'io/web 双实现 readThumb 同构（平台存储通道差异，非逻辑重复）',
    'final d = await pickLocalDate(\ncontext,\ninitialDate: _date,\n': 'pickLocalDate 统一件调用点样板（日期格 initial/first/last 逐点常量）',
    'onPressed: () async {\nfinal d = await pickLocalDate(\ncontext': 'pickLocalDate 统一件调用点样板（日期格 initial/first/last 逐点常量）',
    'latE6: f.latE6,\nlngE6: f.lngE6,\n),\nchild: Padding(\npadding: ': '位置行坐标/地址两分支同构（点击目标与展示内容不同）',
    'lngE6: f.lngE6,\n),\nchild: Padding(\npadding: EdgeInsets.only(': '位置行坐标/地址两分支同构（点击目标与展示内容不同）',
    'padding: EdgeInsets.only(bottom: listBottomPadding()),\nchild': '回收站列表底部内边距样板（两分页同构）',
    'Text(\nl10n.importPickDomains,\nstyle: const TextStyle(fontWei': '导入双模式域选择卡结构样板（备份三域 vs 外部单域，选项集合不同）',
    'FilledButton(\nonPressed: () => Navigator.pop(ctx),\nchild: Te': '帮助弹层行动区结构样板（l10n.done 收尾；内容为富文本帮助，按钮组合唯一）',
    'actions: [\nFilledButton(\nonPressed: () => Navigator.pop(ctx)': '帮助弹层行动区结构样板（l10n.done 收尾；内容为富文本帮助，按钮组合唯一）',
    'onPressed: () => Navigator.pop(ctx),\nchild: Text(l10n.done),': '帮助弹层行动区结构样板（l10n.done 收尾；内容为富文本帮助，按钮组合唯一）',
    '),\n),\n],\n),\n),\nactions: [\nTextButton(\nonPressed: () => Navig': '弹层内容/行动区收尾结构样板（富内容弹层）',
    'showAppSnackBar(\ncontext,\nmessage: l10n.attachBadType(ext),\n': '文件类型/缺失提示调用样板（附件区与珍藏区各持文案键）',
    'title: _title.text,\ndate: ymd,\ntime: _time,\nkind: _kind,\nrep': '日程 insert/update 参数同构（DAO 双入口 API，无命名参数展开语法）',
    '}\n}\n@override\nWidget build(BuildContext context) {\nfinal l10': '表单 build 头/字段区结构样板（各表单字段不同）',
    '}\n}\n}\n@override\nWidget build(BuildContext context) {\nfinal l': '表单 build 头/字段区结构样板（各表单字段不同）',
    'SizedBox(height: formGap()),\nRow(\nchildren: [\nExpanded(\nchil': '表单字段间距/日期格调用样板（formGap 统一取参）',
    '@override\nvoid dispose() {\nif (!_committed) {\nunawaited(\ndis': '表单未提交照片回滚调用样板（discardAddedPhotos 统一件；_committed/_photos 状态各自持有）',
    'if (!_committed) {\nunawaited(\ndiscardAddedPhotos(\n_photoSvc,': '表单未提交照片回滚调用样板（discardAddedPhotos 统一件；_committed/_photos 状态各自持有）',
    'unawaited(\ndiscardAddedPhotos(\n_photoSvc,\nparsePhotoMeta(wid': '表单未提交照片回滚调用样板（discardAddedPhotos 统一件；_committed/_photos 状态各自持有）',
    'void dispose() {\nif (!_committed) {\nunawaited(\ndiscardAddedP': '表单未提交照片回滚调用样板（discardAddedPhotos 统一件；_committed/_photos 状态各自持有）',
    'border: const OutlineInputBorder(),\n),\n),\nSizedBox(height: b': '表单输入框统一描边样板（InputDecoration 无共享 const；全库 57 处同值）',
    'border: const OutlineInputBorder(),\n),\n),\nSizedBox(height: f': '表单输入框统一描边样板（InputDecoration 无共享 const；全库 57 处同值）',
    'Padding(\npadding: EdgeInsets.fromLTRB(\nsectionPadding(),\nrow': '页面 section 头部/内边距结构样板（sectionPadding/rowGap 统一取参；各页内容不同）',
    'children: [\nPadding(\npadding: EdgeInsets.fromLTRB(\nsectionPa': '页面 section 头部/内边距结构样板（sectionPadding/rowGap 统一取参；各页内容不同）',
    'crossAxisAlignment: CrossAxisAlignment.start,\nchildren: [\nPa': '页面 section 头部/内边距结构样板（sectionPadding/rowGap 统一取参；各页内容不同）',
    # 2026-10-20 恢复码批新增结构样板（端点读取/启用收尾调用点）
    'await _markEnabled();\nreturn const E2eeEnableResult(ok: true': '启用/恢复收尾统一件调用点样板（口令/恢复码两入口）',
    'final base = await _base();\nfinal token = await _token();\nif': 'E2EE 端点读取前置样板（各信封操作统一）',
    'final token = await _token();\nif (base == null || token == n': 'E2EE 端点读取前置样板（各信封操作统一）',
    "),\n(\nkey: 'pass',\nlabel: l10n.accFieldMasterPass,\nobscure: t": '登录表单字段结构样板（更换账号/配对登录字段业务不同）',
    # 2026-10-22 AppListTile 迁移批新增结构样板（列壳/扫码页/弹层行动区）
    'return Column(\ncrossAxisAlignment: CrossAxisAlignment.stretc': '列壳结构样板（AppListTile 迁移后各页字段不同）',
    'crossAxisAlignment: CrossAxisAlignment.stretch,\nchildren: [\n': '列壳结构样板（AppListTile 迁移后各页字段不同）',
    'body: Stack(\nchildren: [\nMobileScanner(\ncontroller: _control': '扫码页结构样板（邀请码/迁移码业务不同）',
    'color: Theme.of(ctx).colorScheme.error,\n),\n),\n),\n),\nonDetect': '扫码页错误色样板（邀请码/迁移码业务不同）',
    '}\n},\n),\n],\n),\n);\n}\n}': '弹层收尾结构样板（AppListTile 迁移后格式化窗口对齐）',
    'actions: [\nTextButton(\nonPressed: () => Navigator.pop(ctx),\n': '弹层行动区结构样板（按钮组合业务不同）',
    'TextButton(\nonPressed: () => Navigator.pop(ctx),\nchild: Text': '弹层行动区结构样板（按钮组合业务不同）',
    # 2026-10-22 AppListTile 迁移批补登（管理台结构样板）
    "]) {\nawait widget.api.putFeature(\nkey: key,\nscope: 'global',": '管理台 flag 保存调用样板（App 信息/模型源两区各持字段）',
    "await widget.api.putFeature(\nkey: key,\nscope: 'global',\nenab": '管理台 flag 保存调用样板（App 信息/模型源两区各持字段）',
    'return Card(\nmargin: EdgeInsets.only(bottom: blockGap()),\nch': '管理台分区卡结构样板（App 信息/模型源两区字段不同）',
    "value: '${u['user_id']}',\nchild: Text(\n'${u['display_name'] ": '管理台用户下拉项结构样板（作用范围/目标选择两处业务不同）',

    # 2026-10-26 打开链统一批新增（openAlbumEntry 统一件调用点——资料格
    # 与 album 格同款 InkWell 网格 cell 收尾，滑动窗口跨调用量产）
    '),\n),\n);\n}\nreturn InkWell(\nonTap: () => openAlbumEntry(conte': 'openAlbumEntry 统一件调用点样板（两网格 cell 同构收尾）',
    '),\n);\n}\nreturn InkWell(\nonTap: () => openAlbumEntry(context,': '同上（窗口位次平移）',
    ');\n}\nreturn InkWell(\nonTap: () => openAlbumEntry(context, re': '同上（窗口位次平移）',
    # 2026-10-27 AI 关闭完善批（命令面板两输入框同文件样式窗口——
    # 搜索框/聊天输入框同款 fill+border 样板；聊天视图 AI 关闭期不可达）
    'filled: true,\nfillColor: context.dt.surfaceContainerHigh,\nbo': '命令面板输入框样式样板（搜索/聊天两输入框同构）',
    # 2026-10-27 设备管理批（测试宿主样板——MaterialApp+l10n 装配，
    # 各测试文件独立宿主，装配行必然同形）
    'child: MaterialApp(\nlocalizationsDelegates: AppLocalizations': '测试宿主装配样板（l10n delegate 固定三件套）',
    # 2026-10-28 二维码配对码批（同一文件两个弹层函数的收尾括号窗口——
    # 单字符结构巧合，非逻辑重复）
    '}\nreturn;\n}\n} catch (e) {\nif (mounted) showAppSnackBar(conte': '二维码/配对码弹层错误处理收尾样板（同文件两函数结构同形）',
}

# 2026-10-29 设备页发码弹窗 AlertDialog actions（与 AI 区同形，惯用写法）
_n = chr(10); _q = chr(39)
ALLOW[f"),{_n}actions: [{_n}TextButton({_n}onPressed: () => Navigator.pop(dct"] = "AlertDialog actions 惯用结构（设备页发码+AI 区同形）"
ALLOW[f"actions: [{_n}TextButton({_n}onPressed: () => Navigator.pop(dctx),"] = "同上"


def scan(root: Path, label: str):
    blocks = defaultdict(set)
    skip_file = re.compile(
        r'\.g\.dart$|l10n[/\\]|[/\\]\.dart_tool[/\\]|[/\\]generated[/\\]')
    for f in root.rglob('*.dart'):
        if skip_file.search(str(f)):
            continue
        raw_lines = f.read_text(encoding='utf-8', errors='replace').splitlines()
        # 跳过文件头 import/library 区（纯噪声）
        start = 0
        for k, l in enumerate(raw_lines):
            s = l.strip()
            if s.startswith(('import ', 'part ', 'library')) or not s:
                continue
            if s.startswith('//') or s.startswith('///') or not s:
                continue
            start = k
            break
        lines = [l.strip() for l in raw_lines[start:]
                 if l.strip() and not l.strip().startswith('//')
                 and not l.strip().startswith('///')]
        for i in range(len(lines) - N):
            key = '\n'.join(lines[i:i + N])
            if len(set(key.splitlines())) < 5:  # 重复行本身（括号/闭括号串）不算
                continue
            blocks[key].add(f'{f.relative_to(REPO)}:{i + 1}')
    cross = {k: v for k, v in blocks.items() if len(v) > 1}
    # 聚合：位置相近（同文件 <N*2 行内）的块并为一组
    groups = []
    for key, locs in sorted(cross.items(), key=lambda x: -len(x[1])):
        head = key.splitlines()[0][:70]
        groups.append((len(locs), sorted(locs), head, key[:60]))
    return groups


def main() -> int:
    strict = '--strict' in sys.argv
    for s in (sys.stdout, sys.stderr):
        if hasattr(s, 'reconfigure'):
            s.reconfigure(encoding='utf-8', errors='replace')
    total = 0
    unallowed = []
    for sub, label in [('app/lib', 'lib'), ('app/test', 'test')]:
        groups = scan(REPO / sub, label)
        print(f'== {label}: 重复块组 {len(groups)}（显示前 25）')
        for idx, (cnt, locs, head, fp) in enumerate(groups):
            total += 1
            allowed = fp in ALLOW
            # 审查 CR-D1-015 族（2026-10-04 fix-D3-freeze 补漏）：strict 必须检查
            # **全量**组——旧实现只查展示的前 25 组，存量之外的新重复基本漏网。
            if strict and not allowed:
                unallowed.append(f'{head} @ {locs}')
            if idx >= 25:
                continue
            print(f'  [{"豁免" if allowed else "待甄别"}] {cnt} 份 | {head!r}')
            for l in locs[:3]:
                print(f'      {l}')
    if strict and unallowed:
        print(f'\n[dup-blocks] {len(unallowed)} 组未豁免——合并或入 ALLOW 写理由')
        return 1
    print(f'\n[dup-blocks] {"strict 通过" if strict else "报告模式"}（{total} 组；'
          f'ALLOW {len(ALLOW)} 条）')
    return 0



# 2026-10-29/30 同形结构豁免（截取 fingerprint 前 60 字符）
ALLOW['final preErr = await preflightAndWipe(container, db, url, to'] = '同形结构豁免（preflight/AlertDialog 惯用模式）'
ALLOW['if (preErr != null) {\nif (ctx.mounted) _toast(ctx, preErr, e'] = '同形结构豁免（preflight/AlertDialog 惯用模式）'
ALLOW['if (ctx.mounted) _toast(ctx, preErr, error: true);\nreturn;\n}'] = '同形结构豁免（preflight/AlertDialog 惯用模式）'
ALLOW['return;\n}\ntry {\nawait switchAccountCore(container, url: url,'] = '同形结构豁免（preflight/AlertDialog 惯用模式）'
ALLOW['}\ntry {\nawait switchAccountCore(container, url: url, token: '] = '同形结构豁免（preflight/AlertDialog 惯用模式）'
ALLOW['),\nactions: [\nTextButton(\nonPressed: () => Navigator.pop(dct'] = '同形结构豁免（preflight/AlertDialog 惯用模式）'
ALLOW['actions: [\nTextButton(\nonPressed: () => Navigator.pop(dctx),'] = '同形结构豁免（preflight/AlertDialog 惯用模式）'

# 2026-10-30 admin features page DropdownMenuItem (two instances same pattern)
_n = chr(10)
_d = chr(36)
_q = chr(39)
_k1 = 'DropdownMenuItem(' + _n + 'value: ' + _d + 'u[' + _q + 'user_id' + _q + '],' + _n + 'child: Selectabl'
_k2 = 'value: ' + _d + 'u[' + _q + 'user_id' + _q + '],' + _n + 'child: SelectableText(' + _n + _d + 'u[' + _q + 'displ'
ALLOW[_k1] = 'DropdownMenuItem user selector (same pattern two instances)'
ALLOW[_k2] = 'same'


# 2026-10-30 admin DropdownMenuItem (auto-generated from scan)
ALLOW["DropdownMenuItem(\nvalue: '${u['user_id']}',\nchild: Selectabl"] = "DropdownMenuItem selector (same pattern)"
ALLOW["value: '${u['user_id']}',\nchild: SelectableText(\n'${u['displ"] = "DropdownMenuItem selector (same pattern)"

if __name__ == '__main__':
    raise SystemExit(main())
