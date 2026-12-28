"""Reproduce the session through Chromium touch on the local release export."""
import tempfile
from playwright.sync_api import sync_playwright
from web21 import launch, visit, saved, url

with sync_playwright() as pw, tempfile.TemporaryDirectory() as path:
    b = launch(pw, path)
    b.grant_permissions(["clipboard-read", "clipboard-write"], origin=url[:-1])
    p = visit(b)
    def touch(x,y):
        p.touchscreen.tap(x,y)
        p.wait_for_timeout(1900)
    def shot(name):
        p.screenshot(path=f"build/v0.2.1/{name}.png")
    touch(345,807)
    touch(180,548)
    touch(345,807)
    touch(180,598)
    shot("menu")
    touch(263,600)
    shot("panel")
    touch(185,268)
    shot("test")
    p.wait_for_function("() => !!window.evoSession",timeout=35000)
    p.wait_for_function("() => !window.evoSession", timeout=185000)
    p.wait_for_timeout(2300)
    shot("result")
    touch(118,662)
    report=p.evaluate("navigator.clipboard.readText()")
    print(report)
    assert '340/340' in report and 'stage 5-6' in report and 'rAF' in report
    assert saved(p).get('taps',0)==0
    b.close()
