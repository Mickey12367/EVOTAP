"""Fresh mobile test context, real touch path to demo and back."""
import web30 as w
with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    ctx=w.launch(pw,path)
    p=w.visit(ctx)
    def press(name,x,y):
        p.touchscreen.tap(x,y)
        p.wait_for_timeout(1450)
        p.screenshot(path="build/step-"+name+".jpg")
    for args in [("menu",350,806),("demo",195,523),("more",350,806),("tools",195,573),("panel",280,701),("confirm",195,292),("film",195,602),("skip",319,33),("yard",195,604),("map",350,152),("shop",298,251),("tap",290,307),("back",343,176)]:
        press(*args)
    assert w.saved(p)["rebirths"]==0 and not w.saved(p)["perks"]
    print("PASS demo isolation")
    ctx.close()
w.server.shutdown()
