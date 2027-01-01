"""Local Chromium / SwiftShader lifecycle check against the exported game."""

import functools
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json, tempfile, threading
from pathlib import Path
from playwright.sync_api import sync_playwright

site = Path("build/v0.5.0-rc1/web")
server = ThreadingHTTPServer(
    ("127.0.0.1", 0), functools.partial(SimpleHTTPRequestHandler, directory=str(site))
)
threading.Thread(target=server.serve_forever, daemon=True).start()
url = f"http://127.0.0.1:{server.server_port}/"
assert "GODOT_THREADS_ENABLED = false" in (site / "index.html").read_text()


def saved(p):
    return p.evaluate(
        """() => JSON.parse((localStorage.getItem('preview50rc1.EVOTAP.save.v10')||'').slice(65)||'{}')"""
    )


def ready(p):
    p.wait_for_function(
        "() => !document.querySelector('#status') && !!document.querySelector('canvas')",
        timeout=120000,
    )
    p.wait_for_timeout(1700)
    assert p.evaluate(
        "window.isSecureContext && !!document.querySelector('canvas').getContext('webgl2')"
    )


def visit(browser):
    p = browser.new_page()
    p.on("pageerror", lambda e: print("ERROR", e))
    p.on(
        "console",
        lambda msg: print(msg.text[:240]) if msg.type in ("error", "warning") else None,
    )
    p.goto(url, wait_until="domcontentloaded")
    ready(p)
    return p


def tap(p, count):
    for j in range(count):
        p.touchscreen.tap(195, 375)
    p.wait_for_timeout(1100)


def flush(p):
    p.evaluate("window.dispatchEvent(new PageTransitionEvent('pagehide'))")
    p.wait_for_timeout(500)


def launch(pw, path, scale=1):
    return pw.chromium.launch_persistent_context(
        path,
        executable_path="/usr/bin/chromium",
        args=["--enable-unsafe-swiftshader", "--use-angle=swiftshader", "--no-sandbox"],
        is_mobile=True,
        has_touch=True,
        device_scale_factor=scale,
        viewport={"width": 390, "height": 844},
    )


if __name__ == "__main__":
    with sync_playwright() as pw, tempfile.TemporaryDirectory() as path:
        b = launch(pw, path)
        p = visit(b)
        p.screenshot(path="build/v0.5.0-rc1/browser.png")
        tap(p, 1)
        p.evaluate("window.dispatchEvent(new Event('blur'))")
        p.wait_for_timeout(550)
        print("BLUR", saved(p).get("taps"))
        assert saved(p)["taps"] == 1
        flush(p)
        assert saved(p)["taps"] == 1 and saved(p)["xp"] == 1 and saved(p)["pets"] == []
        tap(p, 11)
        p.reload(wait_until="domcontentloaded")
        ready(p)
        flush(p)
        print("RELOAD", saved(p)["taps"])
        assert saved(p)["taps"] == 12
        p.set_viewport_size({"width": 390, "height": 680})
        p.wait_for_timeout(1600)
        p.screenshot(path="build/v0.5.0-rc1/short.png")
        tap(p, 3)
        print("DELTA", p.evaluate("localStorage.getItem('preview50rc1.EVOTAP.save.v10.delta')"))
        p.close()
        p = visit(b)
        print("TAB REOPEN", saved(p)["taps"])
        assert saved(p)["taps"] == 15
        tap(p, 2)
        flush(p)
        b.close()
        b = launch(pw, path)
        p = visit(b)
        flush(p)
        print("BROWSER RESTART", saved(p)["taps"])
        assert saved(p)["taps"] == 17
        b.close()
        print("WEB PASS")
    server.shutdown()
