"""Start I-City through the Web UI, with no recording while benchmarking."""
import web30 as w

with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    browser = w.launch(pw, path)
    page = w.visit(browser)
    for x, y in [(346, 805), (190, 526), (346, 805), (193, 578), (112, 699), (184, 192)]:
        page.touchscreen.tap(x, y)
        page.wait_for_timeout(1250)
    page.wait_for_function("() => !!window.evoSession", timeout=25000)
    print("I-City started")
    page.wait_for_function("() => window.evoSession === null", timeout=100000)
    page.wait_for_timeout(2000)
    page.screenshot(path="build/phone-report.jpg", quality=94)
    saved = w.saved(page)
    assert not saved['directors'] and not saved['taps'] and not saved['businesses']
    print("I-City returned, isolated Web profile")
    page.reload(timeout=120000)
    w.ready(page)
    report = page.evaluate("localStorage.getItem('preview42rc1.session.latest')")
    run = w.json.loads(report)[0]
    assert run['case'] == 'I-City' and run['sent'] == run['credited'] == 300
    assert run['rows'][-1]['activeViews'] == 1
    w.Path('build/web421.json').write_text(report)
    print("I-City after reload, hits", run['credited'], "rows", len(run['rows']))
    browser.close()
w.server.shutdown()
