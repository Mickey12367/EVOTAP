"""Existing v3 player with sufficient earnings. Run against the local Web export."""

import hashlib
import json
import tempfile
from playwright.sync_api import sync_playwright
from web20 import launch, visit, saved, server

legacy = dict(
    version=3,
    stage=1,
    denomination=0,
    money=[12, 0],
    total=[5, 2],
    level=4,
    xp=41,
    taps=1030,
    pets=[0, 1],
    active=[1],
    levels=[2, 1, 0, 0, 0],
    slots=2,
    tutorial=True,
    cat_notice=True,
    last=123,
)
body = json.dumps(legacy, separators=(",", ":"))
payload = hashlib.sha256(body.encode()).hexdigest() + "\n" + body
with sync_playwright() as pw, tempfile.TemporaryDirectory() as path:
    b = launch(pw, path)
    b.add_init_script(
        "if (!localStorage.getItem('EVOTAP.save.v4')) localStorage.setItem('EVOTAP.save.v3',"
        + json.dumps(payload)
        + ")"
    )
    p = visit(b)
    assert p.evaluate("localStorage.getItem('EVOTAP.pre-v4')") == payload
    state = saved(p)
    assert state["stage"] == 1 and state["active"] == [1] and state["xp"] == 41
    print("Web v3 → v4 backup and XP PASS")

    def tap(x, y):
        p.touchscreen.tap(x, y)
        p.wait_for_timeout(1700)

    def growth():
        tap(267, 808)

    growth()
    tap(196, 585)
    assert saved(p)["stage"] == 9, saved(p)
    print("Web skip to banknote PASS")
    p.screenshot(path="build/v0.2.0/bill.png")
    p.reload(wait_until="domcontentloaded")
    from web20 import ready

    ready(p)
    assert saved(p)["stage"] == 9
    tap(96, 375)
    p.evaluate("window.dispatchEvent(new Event('blur'))")
    assert saved(p)["taps"] == 1031
    print("Web reload and note hit PASS")
    b.close()
server.shutdown()
