"""CDP touch through Chromium, never inject a game action. Isolated manual F."""
import web30 as w
import json
from pathlib import Path
out=Path('build/f')
out.mkdir(exist_ok=True,parents=True)
preview=w.site/'test-0.5.1-rc2'
preview.mkdir(exist_ok=True)
for f in w.site.glob('index.*'):
 if not (preview/f.name).exists(): (preview/f.name).symlink_to('../'+f.name)
w.url+='test-0.5.1-rc2/'
with w.sync_playwright() as pw,w.tempfile.TemporaryDirectory() as path:
 b=w.launch(pw,path)
 p=w.visit(b)
 def tap(x,y,delay=600):
  p.touchscreen.tap(x,y)
  p.wait_for_timeout(delay)
 def ready(test):
  try: p.wait_for_function('()=>window.evoF && ('+test+')',timeout=25000)
  except Exception:
   snap('failure');print(p.evaluate('window.evoF'));raise
 def snap(n):p.screenshot(path=str(out/(str(n)+'.jpg')))
 def test_menu():
  for x,y in [(350,806),(195,573),(118,603),(195,482)]:tap(x,y,1500)
 for x,y in [(345,807),(180,526)]:tap(x,y,1500)
 test_menu()
 snap('start')
 ready('evoF.egg===0')
 c=b.new_cdp_session(p)
 for i in range(50):
  sign=1 if i%10<5 else -1
  y=[285,321,369,420,310][i%5]
  for j in range(5):
   c.send('Input.dispatchTouchEvent',{'type':'touchStart' if not j else 'touchMove','touchPoints':[{'x':195+sign*(2-j)*20,'y':y}]})
  c.send('Input.dispatchTouchEvent',{'type':'touchEnd','touchPoints':[]})
  dest=5-abs(5-(i+1)%10)
  ready(f'evoF.gestures==={i+1} && evoF.egg==={dest} && !evoF.bought')
  print(i,dest,flush=True)
 for i in range(20):
  j=(i+1)%3
  tap([92,195,299][j],547,50)
  ready(f'evoF.qty==={j}')
 for j,count in enumerate([1,3,10]):
  tap([92,195,299][j],547)
  tap(195,650,0)
  tap(195,650,0)
  ready(f'evoF.bought==={j+1} && evoF.page===15')
  if j==0:
   tap(333,185,900)
   tap(111,801,900)
  elif j==1: tap(195,458)
  ready("evoF.ready")
  p.wait_for_timeout(500)
  snap('reward%d'%count)
  tap(195,599)
  ready('evoF.page===1')
 p.mouse.move(235,390)
 p.mouse.down()
 p.mouse.move(150,390,steps=4)
 p.mouse.up()
 ready('evoF.egg===1')
 p.keyboard.press('ArrowLeft')
 ready('evoF.egg===0')
 tap(340,176,1000)
 test_menu()
 result=p.evaluate('evoF')
 print(result,flush=True)
 assert result['opened']==14 and result['revision']==3
 (out/'report.json').write_text(json.dumps(result,indent=2))
 b.close()
