"""Start I-City through the Web UI, with no recording while benchmarking."""
import web30 as w

with w.sync_playwright() as pw, w.tempfile.TemporaryDirectory() as path:
    browser = w.launch(pw, path)
    browser.grant_permissions(['clipboard-read', 'clipboard-write'])
    page = w.visit(browser)
    for x, y in [(346, 805), (190, 526), (346, 805), (193, 578), (112, 699), (184, 192)]:
        page.touchscreen.tap(x, y)
        page.wait_for_timeout(1250)
    page.wait_for_function("() => !!window.evoSession", timeout=25000)
    print("I-City started")
    page.wait_for_function("() => window.evoSession === null", timeout=100000)
    page.wait_for_timeout(2000)
    page.screenshot(path="build/phone-report.jpg", quality=94)
    def copy_report():
        page.touchscreen.tap(111, 674)
        page.wait_for_timeout(1200)
        text = page.evaluate('navigator.clipboard.readText()')
        assert "300/300" in text and "I-City" in text
        assert 'только в памяти' not in text and 'memory only' not in text
        return text

    first = copy_report()
    print(first)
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
    page.evaluate("navigator.clipboard.writeText('')")
    for x, y in [(346, 805), (190, 526), (346, 805), (193, 578), (268, 598)]:
        page.touchscreen.tap(x, y)
        page.wait_for_timeout(1400)
    restored = copy_report()
    assert first.splitlines()[1:6] == restored.splitlines()[1:6]
    print('PASS I-City clipboard before and after reload')
    browser.close()
w.server.shutdown()
