/**
 * sw.js — Abscondix PWA Service Worker（2026-11-22 PWA 增强批；2026-11-24 修复）
 *
 * 缓存策略：
 * - HTML 导航 / JS / WASM / JSON → NetworkFirst：在线时永远从服务器拿最新版，
 *   离线才回落缓存（解决旧 SW CacheFirst 缓存旧版 main.dart.js 的实锚）
 * - 图标（预缓存壳）→ CacheFirst；CSS/字体/图片 → StaleWhileRevalidate
 *
 * 【2026-11-24 重大修复：API 同源不可接管】
 * 实锚（nightly e2e S4.1/S5.1 双红 + 线上同构风险）：本应用 API 与页面
 * 同源（生产 Caddy 根路径反代 / 开发 e2e 同源代理），且 API 路径**没有**
 * /api/ 前缀（/e2ee/* /groups /whoami /account/* …）。旧版用「/api/、
 * /admin/ 前缀排除法」漏掉全部 API → 这些 GET 落入 StaleWhileRevalidate
 * → 200 响应被缓存 → **一切「写后读」立即命中旧缓存**：
 *   - 建组后列表不出现新组（GET /groups 吃到建组前缓存）
 *   - 换号注册时 enable 探测吃到旧账号信封缓存 → 误报「服务器已启用过 E2EE」
 * 修法=正向白名单：SW 只接管「文档导航 + 带静态扩展名的资源」，
 * 其余请求（现在与将来的全部 API，含无扩展名路径）一律不 respondWith，
 * 走浏览器默认直连——API 永远新鲜，新增端点零漏接。
 *
 * 缓存版本管理：CACHE_VERSION 变量——内容变化时递增，activate 阶段清理
 * 旧版缓存（v2：清除 v1 期间被污染的 runtime API 缓存）。
 */

const CACHE_VERSION = 'abscondix-v2';
const CACHE_SHELL = `${CACHE_VERSION}-shell`;
const CACHE_RUNTIME = `${CACHE_VERSION}-runtime`;

// 静态资源（CacheFirst——不频繁变化；相对 sw.js 解析，root/子路径部署通吃）
const SHELL_ASSETS = [
  'favicon.png',
  'icons/Icon-192.png',
  'icons/Icon-512.png',
  'icons/Icon-maskable-192.png',
  'icons/Icon-maskable-512.png',
];

// NetworkFirst 扩展名（构建产物与清单——必须在线取最新）
const NET_FIRST_EXT = new Set(['.js', '.wasm', '.map', '.json', '.html']);
// 静态资源扩展名（CacheFirst/SWR——样式与媒体）
const ASSET_EXT = new Set([
  '.css', '.png', '.jpg', '.jpeg', '.gif', '.webp', '.svg', '.ico',
  '.woff', '.woff2', '.ttf', '.otf',
]);

// 安装：预缓存壳资源
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_SHELL).then((cache) => cache.addAll(SHELL_ASSETS))
  );
  // 立即激活（不等待旧 SW 关闭的 tab）
  self.skipWaiting();
});

// 激活：清理旧版缓存
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) => {
      return Promise.all(
        keys
          .filter((k) => !k.startsWith(CACHE_VERSION))
          .map((k) => caches.delete(k))
      );
    })
  );
  self.clients.claim();
});

// 请求拦截
self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return; // 非 GET（全部写操作）一律直连
  const url = new URL(req.url);
  if (url.origin !== self.location.origin) return; // 跨源直连

  // ---- 正向白名单（2026-11-24 修复核心）----
  // 只接管：①文档导航 ②带静态扩展名的资源。
  // 其余（无扩展名路径=全部 API，含未来新增端点）不 respondWith → 直连。
  const isNavigate = req.mode === 'navigate';
  const dot = url.pathname.lastIndexOf('.');
  const ext = dot >= 0 ? url.pathname.slice(dot).toLowerCase() : '';
  if (!isNavigate && !NET_FIRST_EXT.has(ext) && !ASSET_EXT.has(ext)) return;

  // 壳图标（预缓存清单内）→ CacheFirst
  if (ASSET_EXT.has(ext) && SHELL_ASSETS.some((a) => url.pathname.endsWith(a))) {
    event.respondWith(
      caches.match(req).then(
        (cached) =>
          cached ||
          fetch(req).then((res) => {
            // 2026-12-08 实锚：无闸 put 在 304/缓存竞态下抛 NotFoundError
            //（Chrome「Entry was not found」）——浮空噪音但污染控制台；
            // ok+200 才写且吞 put 异常（同款防护补齐 NetworkFirst/SWR 段）
            if (res.ok && res.status === 200) {
              const copy = res.clone();
              caches.open(CACHE_SHELL)
                .then((c) => c.put(req, copy))
                .catch(() => {});
            }
            return res;
          })
      )
    );
    return;
  }

  // HTML 导航 / JS / WASM / JSON → NetworkFirst（核心：版本永远最新）
  if (isNavigate || NET_FIRST_EXT.has(ext)) {
    event.respondWith(
      fetch(req)
        .then((res) => {
          // 成功：缓存副本供离线用
          if (res.ok && res.status === 200) {
            const copy = res.clone();
            caches.open(CACHE_RUNTIME)
              .then((c) => c.put(req, copy))
              .catch(() => {});
          }
          return res;
        })
        .catch(() => {
          // 离线：回落缓存
          return caches.match(req).then(
            (cached) =>
              cached ||
              new Response('Offline', { status: 503, statusText: 'Offline' })
          );
        })
    );
    return;
  }

  // 其余静态资源（CSS/字体/图片等）→ StaleWhileRevalidate
  // （已过扩展名白名单——不可能命中 API）
  event.respondWith(
    caches.match(req).then((cached) => {
      const fetchPromise = fetch(req)
        .then((res) => {
          if (res.ok && res.status === 200) {
            const copy = res.clone();
            caches.open(CACHE_RUNTIME)
              .then((c) => c.put(req, copy))
              .catch(() => {});
          }
          return res;
        })
        .catch(() => cached);
      return cached || fetchPromise;
    })
  );
});
