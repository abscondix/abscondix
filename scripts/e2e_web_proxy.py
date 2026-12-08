#!/usr/bin/env python3
"""e2e_web_proxy.py — e2e 同源静态站（静态 + API 反代，2026-10-07 批）。

背景：App web 端不再有「服务器地址」输入（页面域名即服务器，项目决策
2026-10-07）——e2e 页面 origin 必须 == API origin，否则 fetch 全 404。
此前 e2e 靠「表单填 8791 + server CORS_REFLECT 反射」桥接跨源，字段
删除后该路径失效（nightly #112/#113 e2e-nightly 红实锚：注册步骤
「输入框不足: 2 < 3」）。

本件：ThreadingHTTPServer——API 前缀转发到 tsx server（GET/POST/PUT/
DELETE/OPTIONS），其余走 SimpleHTTPRequestHandler 静态（目录注入）。
三个 e2e 脚本共用；不依赖 nginx/npx（CI 就绪窗实锚 2026-09-26）。
"""
import http.client
import http.server
import threading

# 与生产 nginx 根路径反代清单同源（emergency.ts/app.ts 全部公开前缀+app）
API_PREFIXES = frozenset((
    'sync', 'e2ee', 'backup', 'entitlement', 'healthz', 'register', 'whoami',
    'admin', 'flags', 'groups', 'account', 'emergency', 'app', 'feedback',
))

_HOP_HEADERS = frozenset((
    'connection', 'keep-alive', 'proxy-authenticate', 'proxy-authorization',
    'te', 'trailers', 'transfer-encoding', 'upgrade', 'host', 'content-length',
))


def _make_handler(api_port: int, web_dir: str):
    class Handler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *a, **kw):
            super().__init__(*a, directory=web_dir, **kw)

        def _is_api(self) -> bool:
            seg = self.path.split('?', 1)[0].lstrip('/').split('/', 1)
            return bool(seg) and seg[0] in API_PREFIXES

        def _proxy(self):
            length = int(self.headers.get('Content-Length') or 0)
            body = self.rfile.read(length) if length else None
            headers = {k: v for k, v in self.headers.items()
                       if k.lower() not in _HOP_HEADERS}
            conn = http.client.HTTPConnection('127.0.0.1', api_port, timeout=60)
            try:
                conn.request(self.command, self.path, body=body, headers=headers)
                resp = conn.getresponse()
                data = resp.read()
                self.send_response(resp.status)
                for k, v in resp.getheaders():
                    if k.lower() not in _HOP_HEADERS:
                        self.send_header(k, v)
                self.send_header('Content-Length', str(len(data)))
                self.end_headers()
                if self.command != 'HEAD' and data:
                    self.wfile.write(data)
            except (OSError, http.client.HTTPException) as e:
                self.send_error(502, f'e2e proxy: {e}')
            finally:
                conn.close()

        def do_GET(self):
            if self._is_api():
                return self._proxy()
            return super().do_GET()

        def do_POST(self):
            self._proxy()

        def do_PUT(self):
            self._proxy()

        def do_DELETE(self):
            self._proxy()

        def do_OPTIONS(self):
            # 同源部署下浏览器不再发预检；保留直答以防工具端探测
            self.send_response(204)
            self.send_header('Allow', 'GET,HEAD,POST,PUT,DELETE,OPTIONS')
            self.end_headers()

        def log_message(self, fmt, *args):  # 静音访问日志（CI 噪音）
            pass

    return Handler


def serve(port: int, web_dir: str, api_port: int):
    """起同源站（daemon 线程），返回 ThreadingHTTPServer（调用方持有引用）。"""
    httpd = http.server.ThreadingHTTPServer(('127.0.0.1', port),
                                            _make_handler(api_port, web_dir))
    t = threading.Thread(target=httpd.serve_forever, daemon=True,
                         name=f'e2e-web-{port}')
    t.start()
    return httpd
