import json
import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

MENU = [
    {"id": 1, "name": "아메리카노", "price": 4500, "options": ["HOT", "ICE"]},
    {"id": 2, "name": "카페라떼", "price": 5000, "options": ["HOT", "ICE"]},
    {"id": 3, "name": "바닐라라떼", "price": 5500, "options": ["ICE"]},
    {"id": 4, "name": "치즈케이크", "price": 6500},
]


class Handler(SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/api/menu":
            if "session=demo-token" not in self.headers.get("Cookie", ""):
                self.send_error(401)
                return
            body = json.dumps(MENU, ensure_ascii=False).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        else:
            super().do_GET()

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


os.chdir(os.path.dirname(os.path.abspath(__file__)))
print("http://localhost:8000")
ThreadingHTTPServer(("127.0.0.1", 8000), Handler).serve_forever()
