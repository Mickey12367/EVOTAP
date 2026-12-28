"""Check the real Pages URL against the release and launch Godot in a browser."""
import base64
import hashlib
import io
import subprocess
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
                        print("::notice::Matched release", name, response.status, mime, len(body), expected.hex(), flush=True)
                        break
                except (OSError, AssertionError):
                    if attempt == 11:
                        raise
                    time.sleep(10)


def scene_visible(screenshot):
    # Verify both the silver relief at the centre of the v0.1.2 yard
    # and the legacy gold coin while the previous release is still live.
    frame = Image.open(io.BytesIO(screenshot)).convert("RGB").resize((60, 120))
    pixels = list(frame.getdata())
    coin = list(frame.crop((22, 43, 38, 63)).getdata())
    silver = sum(65 < r < 182 and max(r, g, b) - min(r, g, b) < 33
                 for r, g, b in coin) > 65 and sum(min(c) > 185 for c in coin) > 18
    gold = sum(r > 160 and g > 90 and b < 80 for r, g, b in coin) > 65
    return (sum(b > 190 and g > 140 and r < 100 for r,g,b in pixels) > 350
            and (silver or gold)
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


def rendered_frame(driver):
    # WebDriver screenshots can omit a composited GPU layer in Safari.
    # Sample the WebGL canvas before the compositor clears the drawing buffer.
    image = driver.execute_async_script("""
        const done = arguments[arguments.length - 1];
        const src = document.querySelector('#canvas');
        const dst = document.createElement('canvas');
        dst.width = 390;
        dst.height = 844;
        const ctx = dst.getContext('2d');
        let frames = 0;
        function readFrame() {
            try {
                ctx.drawImage(src, 0, 0, dst.width, dst.height);
                const first = ctx.getImageData(190, 8, 1, 1).data;
                if (++frames < 4 && first[2] < 100) {
                    requestAnimationFrame(readFrame);
                } else {
                    done(dst.toDataURL('image/png').split(',')[1]);
                }
            } catch (e) { done({error: String(e)}); }
        }
        requestAnimationFrame(readFrame);
    """)
    if isinstance(image, dict):
        raise RuntimeError(image["error"])
    return base64.b64decode(image)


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
            print("::notice::Godot loader finished, active canvas:", info, flush=True)
            assert "WebGL 2" in info[1] and not info[2]

            if browser == "safari":
                # Safari can pause requestAnimationFrame for occluded runner windows.
                driver.switch_to.window(driver.current_window_handle)
                subprocess.run(["osascript", "-e", 'tell application "Safari" to activate'],
                               timeout=15, check=False)
                driver.find_element("id", "canvas").click()
                driver.execute_script("""
                    window.sampleCount = 0;
                    function count() {
                        if (++window.sampleCount < 60) requestAnimationFrame(count);
                    }
                    requestAnimationFrame(count);
                """)
                time.sleep(4)
                state = driver.execute_script("""
                    return [document.visibilityState, document.hasFocus(), window.sampleCount,
                            innerWidth, innerHeight, document.querySelector('canvas').width];
                """)
                print("::notice::Visibility, focus, frames, viewport and canvas width:", state, flush=True)
                driver.set_script_timeout(45)
                for _ in range(10):
                    if scene_visible(driver.get_screenshot_as_png()):
                        print("::notice::Safari rendered the EVOTAP scene in the viewport")
                        break
                    frame = rendered_frame(driver)
                    if scene_visible(frame):
                        with open("safari-canvas.png", "wb") as file:
                            file.write(frame)
                        print("::notice::Safari rendered the EVOTAP scene in the WebGL canvas")
                        break
                    time.sleep(1)
                else:
                    colors = Image.open(io.BytesIO(frame)).convert("RGB").resize((60, 120)).getcolors(7200)
                    raise RuntimeError(f"Unrecognized canvas colors: {sorted(colors, reverse=True)[:5]}")
            else:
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
