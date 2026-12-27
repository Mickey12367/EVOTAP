"""Independently verify the running game loop in an ephemeral macOS Safari profile."""
import time
from selenium import webdriver
from selenium.webdriver.support.ui import WebDriverWait
from check_site import URL, scene_visible

def note(*args):
    print("::notice::", *args, flush=True)

note("Starting Safari")
driver = webdriver.Safari()
try:
    note(driver.capabilities.get("browserVersion"))
    driver.set_page_load_timeout(55)
    driver.set_window_size(440, 960)
    driver.get(URL)
    note("Opened", driver.current_url)
    WebDriverWait(driver, 90).until(lambda d: d.execute_script(
        "return !document.querySelector('#status') && !!document.querySelector('#canvas')"))
    info = driver.execute_script("""
        const gl = document.querySelector('#canvas').getContext('webgl2');
        return [window.isSecureContext,gl.getParameter(gl.VERSION),gl.isContextLost(),
                document.visibilityState,innerWidth,innerHeight];
    """)
    note("Live canvas",info)
    assert info[0] and 'WebGL 2' in info[1] and not info[2]
    frame = False
    for attempt in range(12):
        time.sleep(4)
        shot = driver.get_screenshot_as_png()
        if scene_visible(shot):
            if not frame:
                with open("safari-scene.png","wb") as file:
                    file.write(shot)
                note("Rendered game, sky, coin and lawn detected")
            frame = True
        income = driver.execute_script("""
            const raw=localStorage.getItem('EVOTAP.save.v2');
            if (!raw) return null;
            const state=JSON.parse(raw.slice(65));
            return [state.version, state.total[0], state.total[1], state.taps];
        """)
        note("Autosaved progress (version, total mantissa, exponent, taps)",income)
        if income and income[0]==2 and income[1]>0:
            note("The game initialized, ran and earned passive income on the deployed site")
            if frame:
                break
    assert income and income[1]>0 and frame
finally:
    driver.quit()
