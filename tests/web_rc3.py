"""Drive local single-threaded Web export using Chromium synthetic touch."""
import web30 as w
import json
w.url+="test-0.3.0-rc3/"
with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    b=w.launch(pw,path)
    b.grant_permissions(["clipboard-read","clipboard-write"],origin=w.url.split('/test-')[0])
    p=w.visit(b)
    def tap(x,y,name):
        p.touchscreen.tap(x,y)
        p.wait_for_timeout(1450)
        p.screenshot(path=f"/tmp/rc3-{name}.jpg")
    tap(345,807,"menu")
    tap(180,526,"demo")
    tap(345,807,"menu2")
    tap(180,574,"panel")
    tap(275,598,"suite")
    tap(180,223,"start")
    p.wait_for_function("() => !!window.evoSession",timeout=35000)
    p.wait_for_function("() => window.evoSession===null",timeout=150000)
    p.wait_for_timeout(3000)
    p.screenshot(path="/tmp/rc3-done.jpg")
    tap(264,674,"details")
    tap(116,674,"copied")
    report=json.loads(p.evaluate("navigator.clipboard.readText()"))[0]
    assert report["sent"]==report["credited"]==160
    assert len(report["rows"])==55
    print(report["rows"][10]["web"],report["events"])
    w.Path('/tmp/e-web.json').write_text(json.dumps(report,ensure_ascii=False))
    assert p.evaluate("JSON.parse(localStorage['preview30rc3.EVOTAP.save.v5'].slice(65)).taps") == 0
    b.close()
w.server.shutdown()
