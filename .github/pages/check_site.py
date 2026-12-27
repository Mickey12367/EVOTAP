"""Check the real Pages URL against the release and launch Godot in a browser."""
import hashlib
import io
import sys
import time
import urllib.request
import zipfile

from PIL import Image
from selenium import webdriver
from selenium.webdriver.support.ui import WebDriverWait

URL = "https://mickey12367.github.io/EVOTAP/"


def verify_release():
    with zipfile.ZipFile("EVOTAP-Web.zip") as archive:
        for name in ("index.html", "index.js", "index.wasm", "index.pck"):
            expected = hashlib.sha256(archive.read(name)).digest()
            for attempt in range(12):
                try:
                    with urllib.request.urlopen(URL + name, timeout=60) as response:
                        mime = response.headers.get_content_type()
                        body = response.read()
                        assert response.status == 200 and response.url.startswith("https:")
                        assert hashlib.sha256(body).digest() == expected, name
                        if name == "index.wasm":
                            assert mime == "application/wasm", mime
                        if name == "index.html":
                            assert b"GODOT_THREADS_ENABLED = false" in body
                        print(name, response.status, mime, len(body), expected.hex(), flush=True)
                        break
                except (OSError, AssertionError):
                    if attempt == 11:
                        raise
                    time.sleep(10)


def scene_visible(screenshot):
    # The sky, coin and lawn must all be visible after the splash screen.
    pixels = list(Image.open(io.BytesIO(screenshot))
                  .convert("RGB").resize((60, 120)).getdata())
    return (sum(b > 190 and g > 140 and r < 100 for r,g,b in pixels) > 400
            and sum(r > 160 and g > 90 and b < 80 for r,g,b in pixels) > 120
            and sum(g > 140 and r < 160 and b < 120 for r,g,b in pixels) > 150)


def open_browser(browser):
    if browser == "safari":
        return webdriver.Safari()
    options = webdriver.ChromeOptions()
    for arg in ("--headless=new", "--enable-unsafe-swiftshader", "--use-angle=swiftshader"):
        options.add_argument(arg)
    options.add_experimental_option("mobileEmulation", {
        "deviceMetrics": {"width": 390, "height": 844, "pixelRatio": 1, "touch": True}
    })
    return webdriver.Chrome(options=options)


def check_render(browser):
    with open_browser(browser) as driver:
        if browser == "safari":
            driver.set_window_size(440, 960)
        driver.get(URL)
        try:
            assert driver.execute_script("return window.isSecureContext")
            info = driver.execute_script("""
                const gl = document.createElement('canvas').getContext('webgl2');
                return [navigator.userAgent, !!gl, !!window.WebAssembly];
            """)
            print("::notice::User agent, WebGL 2 and WASM:", info, flush=True)
            assert info[2], "WebAssembly unavailable"
            WebDriverWait(driver, 90).until(lambda d: d.execute_script(
                "return document.querySelector('#status-notice')?.textContent || "
                "(!document.querySelector('#status') && !!document.querySelector('canvas'))"))
            notice = driver.execute_script("return document.querySelector('#status-notice')?.textContent")
            if notice:
                raise RuntimeError(notice)
            info = driver.execute_script("""
                const gl = document.querySelector('canvas').getContext('webgl2');
                return [navigator.userAgent, gl.getParameter(gl.VERSION), gl.isContextLost()];
            """)
            print(info, flush=True)
            assert "WebGL 2" in info[1] and not info[2]

            WebDriverWait(driver, 60).until(lambda d: scene_visible(d.get_screenshot_as_png()))
            print("PASS: secure context, WebGL 2, Godot scene", flush=True)
        finally:
            driver.save_screenshot(browser + ".png")
            print(driver.execute_script(
                "return document.querySelector('#status-notice')?.textContent || ''"))


if __name__ == "__main__":
    if sys.argv[1] == "chrome":
        verify_release()
    try:
        check_render(sys.argv[1])
    except Exception as error:
        print("::error::", type(error).__name__, str(error).replace("\n", " ")[:350])
        raise
