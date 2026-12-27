"""Independently verify the running game loop in an ephemeral macOS Safari profile."""
import time, base64, io
from PIL import Image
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
    driver.execute_script("""
        const src = document.querySelector('#canvas');
        const temp = document.createElement('canvas');
        temp.width=220; temp.height=454;
        const c = temp.getContext('2d',{willReadFrequently:true});
        let i=0;
        function sample(){
            ++i;
            if (i<300 && !src.dataset.sample) requestAnimationFrame(sample);
            if(i%3) return;
            c.drawImage(src,0,0,220,454);
            const rgb=c.getImageData(0,0,220,454).data;
            let nonblack=0;
            for(let j=2;j<rgb.length;j+=256)if(rgb[j]>120)nonblack++;
            src.dataset.info=JSON.stringify([i,nonblack,src.width,src.height]);
            if (nonblack>35) src.dataset.sample=temp.toDataURL('image/png').split(',')[1];
        }
        requestAnimationFrame(sample);
    """)
    for attempt in range(10):
        time.sleep(3)
        info,data=driver.execute_script("""
            const src=document.querySelector('#canvas');
            const data=src.dataset.sample;
            return [src.dataset.info||'',data||''];
        """)
        if data and not frame:
            shot = base64.b64decode(data)
            frame=scene_visible(shot)
            note("Direct canvas",info,frame)
            with open("safari-scene.png","wb") as file:
                file.write(shot)
        if not frame:
            shot = driver.get_screenshot_as_png()
            frame=scene_visible(shot)
            sizes=Image.open(io.BytesIO(shot)).convert('RGB').resize((60,120)).getcolors(7200)
            note("Frame",info,"viewport colors",sorted(sizes,reverse=True)[:4])
            with open('safari-viewport.png','wb') as file:
                file.write(shot)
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
