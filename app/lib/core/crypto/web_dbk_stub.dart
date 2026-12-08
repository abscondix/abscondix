/// web_dbk 非 web 兜底（analyze/测试 VM 编译防 dart:html 泄漏）——全 no-op。
library;

Future<bool> webDbkStartupPending() async => false;

Future<List<int>?> webDbkAwait() async => null;

Future<String?> webDbkHexAfterGate() async => null;

Future<void> webDbkOnUnlocked(List<int> dek) async {}

Future<void> webDbkOnEnable(dynamic db, List<int> dek) async {}

Future<void> webDbkOnWipe() async {}

void webDbkOnGateOpen(void Function() cb) {}

String? webMirrorRead(String key) => null;

void webMirrorWrite(String key, String? value) {}
