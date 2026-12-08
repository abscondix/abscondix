// 自定义 flutter_bootstrap（2026-09-02 根治 canvaskit 白屏）：
// 默认 build 在 buildConfig 带 engineRevision 时会从
// https://www.gstatic.com/flutter-canvaskit/<hash>/ 拉 canvaskit——本机该域不可达，
// 引擎静默挂起（无 console 错误、页面空白、请求永久 pending）。
// canvasKitBaseUrl 优先级最高（loader 源码：n.canvasKitBaseUrl ? ... : gstatic 分支），
// 强制本地 /canvaskit/，彻底离线（离线优先原则）。
{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    // 相对路径（2026-10-07 路径挂载批）：loader 以 document.baseURI 解析——
    // 根部署（sync 域）解析为 /canvaskit/ 不变；路径挂载（go/app）解析为
    // /app/canvaskit/。原 "/canvaskit/" 绝对根在 /app 挂载下 404=白屏实锚。
    canvasKitBaseUrl: "canvaskit/",
  },
  onEntrypointLoaded: async function (engineInitializer) {
    const appRunner = await engineInitializer.initializeEngine({
      canvasKitBaseUrl: "canvaskit/",
    });
    await appRunner.runApp();
  },
});
