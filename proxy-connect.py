#!/usr/bin/env python3
import os, socket, sys, base64
from urllib.parse import urlparse
proxy = urlparse(os.environ.get("https_proxy") or os.environ.get("HTTPS_PROXY"))
host, port = sys.argv[1], int(sys.argv[2])
s = socket.create_connection((proxy.hostname, proxy.port or 3128))
req = f"CONNECT {host}:{port} HTTP/1.1\r\nHost: {host}:{port}\r\n"
if proxy.username:
    cred = base64.b64encode(f"{proxy.username}:{proxy.password or ''}".encode()).decode()
    req += f"Proxy-Authorization: Basic {cred}\r\n"
req += "\r\n"
s.sendall(req.encode())
resp = b""
while b"\r\n\r\n" not in resp:
    chunk = s.recv(4096)
    if not chunk: sys.exit(1)
    resp += chunk
if b" 200" not in resp.split(b"\r\n")[0]:
    sys.stderr.write(resp.decode(errors="ignore")); sys.exit(1)
import select
s.setblocking(False); sys.stdin.buffer.raw if hasattr(sys.stdin.buffer,'raw') else None
os.set_blocking(0, False)
while True:
    r,_,_ = select.select([s, sys.stdin.buffer], [], [])
    if s in r:
        d = s.recv(65536)
        if not d: break
        os.write(1, d)
    if sys.stdin.buffer in r:
        d = os.read(0, 65536)
        if not d: break
        s.sendall(d)
