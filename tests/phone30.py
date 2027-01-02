"""Verify the Pages path and WebGL buffer with a separate stable save sentinel."""
import web30 as w

preview = w.site / "test-0.5.1-rc2"
preview.mkdir(exist_ok=True)
for f in w.site.glob("index.*"):
    link = preview / f.name
    if not link.exists():
        link.symlink_to("../" + f.name)
w.url += "test-0.5.1-rc2/"
with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    b = w.launch(pw, path, scale=2)
    b.add_init_script("""(() => {
        if (!localStorage.getItem("EVOTAP.save.v4")) localStorage.setItem("EVOTAP.save.v4","sentinel");
        if (!localStorage.getItem("preview30rc4.EVOTAP.save.v5")) localStorage.setItem("preview30rc4.EVOTAP.save.v5","rc4-sentinel");
        if (!localStorage.getItem("preview30rc5.EVOTAP.save.v6")) localStorage.setItem("preview30rc5.EVOTAP.save.v6","rc5-sentinel");
        if (!localStorage.getItem("preview30rc6.EVOTAP.save.v6")) localStorage.setItem("preview30rc6.EVOTAP.save.v6","rc6-sentinel");
        if (!localStorage.getItem("preview30rc7.EVOTAP.save.v6")) localStorage.setItem("preview30rc7.EVOTAP.save.v6","rc7-sentinel");
        if (!localStorage.getItem("preview30rc8.EVOTAP.save.v6")) localStorage.setItem("preview30rc8.EVOTAP.save.v6","rc8-sentinel");
        if (!localStorage.getItem("preview40rc1.EVOTAP.save.v7")) localStorage.setItem("preview40rc1.EVOTAP.save.v7","rc1-sentinel");
        if (!localStorage.getItem("preview40rc2.EVOTAP.save.v7")) localStorage.setItem("preview40rc2.EVOTAP.save.v7","rc2-sentinel");
        if (!localStorage.getItem("preview41rc2.EVOTAP.save.v9")) localStorage.setItem("preview41rc2.EVOTAP.save.v9","old412-sentinel");
        if (!localStorage.getItem("preview41rc1.EVOTAP.save.v8")) localStorage.setItem("preview41rc1.EVOTAP.save.v8","rc41-sentinel");
        if (!localStorage.getItem("preview42rc1.EVOTAP.save.v10")) localStorage.setItem("preview42rc1.EVOTAP.save.v10","rc1-untouched");
        if (!localStorage.getItem("preview42rc1.session.latest")) localStorage.setItem("preview42rc1.session.latest","report-untouched");
        if (!localStorage.getItem("preview42rc2.EVOTAP.save.v10")) localStorage.setItem("preview42rc2.EVOTAP.save.v10","rc2-untouched");
        if (!localStorage.getItem("preview50rc1.EVOTAP.save.v11")) localStorage.setItem("preview50rc1.EVOTAP.save.v11","rebirth-rc1");
        localStorage.setItem("preview50rc2.EVOTAP.save.v11","rc2-untouched");
        localStorage.setItem("preview51rc1.EVOTAP.save.v11","metals-untouched");
        window.buffers={};
        const proto=WebGL2RenderingContext.prototype,original=proto.viewport;
        proto.viewport=function(x,y,w,h){
            if(h>200) buffers[w+'x'+h]=(buffers[w+'x'+h]||0)+1;
            return original.apply(this,arguments);
        };
    })()""")
    p = w.visit(b)
    w.tap(p, 1)
    w.flush(p)
    assert p.evaluate("localStorage.getItem('preview51rc1.EVOTAP.save.v11')") == "metals-untouched"
    p.reload(wait_until="domcontentloaded")
    w.ready(p)
    print("WebGL", p.evaluate("buffers"))
    assert p.evaluate("localStorage.getItem('EVOTAP.save.v4')") == "sentinel"
    assert not p.evaluate("localStorage.getItem('EVOTAP.save.v5')")
    assert p.evaluate("JSON.parse(localStorage.getItem('preview51rc2.EVOTAP.save.v11').slice(65)).taps") == 1
    assert p.evaluate("localStorage.getItem('preview30rc4.EVOTAP.save.v5')") == "rc4-sentinel"
    assert not p.evaluate("localStorage.getItem('EVOTAP.save.v6')")
    assert p.evaluate("localStorage.getItem('preview30rc5.EVOTAP.save.v6')") == "rc5-sentinel"
    assert p.evaluate("localStorage.getItem('preview30rc6.EVOTAP.save.v6')") == "rc6-sentinel"
    assert p.evaluate("localStorage.getItem('preview30rc7.EVOTAP.save.v6')") == "rc7-sentinel"
    assert p.evaluate("localStorage.getItem('preview30rc8.EVOTAP.save.v6')") == "rc8-sentinel"
    assert p.evaluate("localStorage.getItem('preview40rc1.EVOTAP.save.v7')") == "rc1-sentinel"
    assert p.evaluate("localStorage.getItem('preview40rc2.EVOTAP.save.v7')") == "rc2-sentinel"
    assert p.evaluate("localStorage.getItem('preview41rc2.EVOTAP.save.v9')") == "old412-sentinel"
    assert p.evaluate("localStorage.getItem('preview41rc1.EVOTAP.save.v8')") == "rc41-sentinel"
    assert p.evaluate("localStorage.getItem('preview42rc1.EVOTAP.save.v10')") == "rc1-untouched"
    assert p.evaluate("localStorage.getItem('preview42rc1.session.latest')") == "report-untouched"
    assert p.evaluate("localStorage.getItem('preview42rc2.EVOTAP.save.v10')") == "rc2-untouched"
    assert p.evaluate("localStorage.getItem('preview50rc1.EVOTAP.save.v11')") == "rebirth-rc1"
    assert p.evaluate("localStorage.getItem('preview50rc2.EVOTAP.save.v11')")=="rc2-untouched"
    print("ISOLATION PASS")
    b.close()
w.server.shutdown()
