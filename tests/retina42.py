"""Run in the Web export's project directory with PYTHONPATH=tests python -P."""
import hashlib
import json
import web30 as w

version = w.site.parent.name.split("-")[-1]
data = dict(version=6, stage=12, level=100, xp=0, money=[962.98,3], total=[962.98,3],
            levels=[0]*5, pets=[], tutorial=True, cat_notice=True, claimed=list(range(2,101)))
raw = json.dumps(data)
fixture = hashlib.sha256(raw.encode()).hexdigest()+"\n"+raw
with w.sync_playwright() as pw,w.tempfile.TemporaryDirectory() as path:
    context=w.launch(pw,path,scale=3)
    key="preview40"+version+".EVOTAP.save.v6"
    context.add_init_script(f"localStorage.setItem('{key}', {json.dumps(fixture)})")
    page=context.new_page()
    page.set_viewport_size(dict(width=430,height=727))
    page.goto(w.url)
    w.ready(page)
    for i, height in enumerate([727,932,727]):
        page.set_viewport_size(dict(width=430,height=height))
        page.wait_for_timeout(2000)
        dims=page.evaluate("() => [innerWidth,innerHeight,devicePixelRatio,document.querySelector('canvas').width,document.querySelector('canvas').height]")
        print(version, dims)
        assert dims==[430,height,3,1290,height*3]
        page.screenshot(path=f"build/retina{i}.jpg",quality=95)
    assert w.saved(page)["money"][0]==962.98
    context.close()
w.server.shutdown()
