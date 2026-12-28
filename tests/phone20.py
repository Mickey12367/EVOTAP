"""Drive the on-device benchmark UI with emulated Chromium touch."""

import json, tempfile
from playwright.sync_api import sync_playwright
from web20 import launch, visit, saved, url, server

with sync_playwright() as pw, tempfile.TemporaryDirectory() as path:
    b = launch(pw, path, scale=2)
    b.grant_permissions(["clipboard-read", "clipboard-write"], origin=url[:-1])
    b.add_init_script("""(() => {
 window.buffers={}; window.probes=[];
 let active;
 Object.defineProperty(window,"evoProbe",{get(){return active},set(v){active=v;if(v)probes.push(v)}});
 for(const key of ['viewport','texStorage2D','renderbufferStorage','renderbufferStorageMultisample']){
 let proto=WebGL2RenderingContext.prototype,original=proto[key];
 proto[key]=function(...args){
 const dims=args.slice(-2).join('x');
 if(args.at(-1)>200)buffers[key+' '+dims]=(buffers[key+' '+dims]||0)+1;
 return original.apply(this,args);
 }
 }
 })()""")
    p = visit(b)

    def touch(x, y):
        p.touchscreen.tap(x, y)
        p.wait_for_timeout(1700)

    def shot(n):
        p.screenshot(path=f"build/v0.2.0/{n}.png")

    print(
        "DPR",
        p.evaluate(
            "[innerWidth,innerHeight,devicePixelRatio,document.querySelector('canvas').width,document.querySelector('canvas').height]"
        ),
    )
    touch(345, 807)
    touch(180, 548)
    touch(345, 807)
    touch(180, 598)
    shot("demo-web")
    touch(180, 600)
    shot("bench-web")
    touch(300, 375)
    touch(185, 222)
    shot("running-web")
    print("3D viewport", p.evaluate("buffers"))
    p.wait_for_function("() => window.probes.length>0", timeout=17000)
    p.wait_for_function(
        "() => window.probes.length===2 && !window.evoProbe", timeout=110000
    )
    p.wait_for_timeout(1700)
    shot("done-web")
    touch(110, 659)
    print("BUFFERS", p.evaluate("buffers"))
    print("RAF", p.evaluate("probes.map(a=>[a.d.length,a.d.slice(0,6)])"))
    text = p.evaluate("navigator.clipboard.readText()")
    print("REPORT", text)
    rows = [json.loads(line) for line in text.splitlines()]
    assert len(rows) == 2 and rows[1]["hits"] == 300 and rows[0]["hits"] == 0
    assert saved(p)["taps"] == 0
    b.close()
server.shutdown()
