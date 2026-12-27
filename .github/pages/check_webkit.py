"""Run a second, mobile-sized WebKit check with software GL on Linux."""
from playwright.sync_api import sync_playwright
from check_site import URL, scene_visible


with sync_playwright() as pw:
    browser = pw.webkit.launch(headless=False)
    page = browser.new_page(viewport={"width": 390, "height": 844},
                            is_mobile=True, has_touch=True, device_scale_factor=1)
    page.on("pageerror", lambda error: print("::error::", str(error).splitlines()[0]))
    try:
        page.goto(URL, wait_until="domcontentloaded")
        assert page.evaluate("window.isSecureContext")
        page.wait_for_function("""() => !document.querySelector('#status') ||
            document.querySelector('#status-notice')?.textContent""", timeout=90000)
        notice = page.locator("#status-notice").all_text_contents()
        if notice:
            raise RuntimeError(" ".join(notice))
        version = page.evaluate("""() => {
            const gl = document.querySelector('canvas').getContext('webgl2');
            return gl && gl.getParameter(gl.VERSION);
        }""")
        assert version and "WebGL 2" in version, version
        for attempt in range(30):
            if scene_visible(page.screenshot()):
                break
            page.wait_for_timeout(1000)
        else:
            raise RuntimeError("WebKit did not render the EVOTAP scene")
        print("::notice::Mobile-sized Linux WebKit rendered the game using", version)
    except Exception as error:
        print("::error::", str(error).replace("\n", " ")[:350])
        raise
    finally:
        page.screenshot(path="webkit.png")
        browser.close()
