import bpy as b, os
from math import *
op=b.ops.object
root=os.getcwd()
font=b.data.fonts.load(root+'/assets/Nunito.ttf')
cream='fff1cd'; pink='ff8689'; ink='291620'; gold='ffbf0b'
def finish(p,d,c,name='Part',r=0):
 o=b.context.object;o.name=name;o.location=p
 if d:
  o.dimensions=d;op.transform_apply(location=False,rotation=False,scale=True)
 if r:
  m=o.modifiers.new('Round','BEVEL');m.width=r;m.segments=3 if r<.05 else 5
  o.modifiers.new('Normals','WEIGHTED_NORMAL')
 for f in o.data.polygons:f.use_smooth=True
 mat=b.data.materials.get(c)
 if not mat:
  mat=b.data.materials.new(c);mat.diffuse_color=[(v/255)**2.2 for v in bytes.fromhex(c)]+[1];mat.roughness=.34;mat.metallic=.21 if c in (gold,'ffde37') else 0
 o.data.materials.append(mat)
 return o
def ball(x,y,z,w,h,l,c,n='Part'):
 b.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10)
 return finish((x,y,z),(w,h,l),c,n)
def box(p,d,c,r,n='Part'):
 b.ops.mesh.primitive_cube_add()
 return finish(p,d,c,n,r)
def begin():
 op.select_all(action='SELECT');op.delete()
def save(n):
 # Batch static geometry while keeping animation pivots independent.
 op.select_all(action="DESELECT")
 for obj in b.context.scene.objects:
  if obj.name.startswith("Part"):
   b.context.view_layer.objects.active=obj
   for mod in list(obj.modifiers):op.modifier_apply(modifier=mod.name)
   obj.select_set(True)
 op.join()
 b.ops.export_scene.gltf(filepath=root+'/assets/'+n+'.glb',export_apply=True,export_yup=True,export_cameras=False,export_lights=False)
for i,n in enumerate(['cat','dog','ham']):
 begin();c=['ff941b','ffac42','eda56d'][i];ham=i==2
 box((0,0,0),(1.72,1.36,1.46),c,.63)
 ball(0,-.52,-.24,1.57,.52,.96,cream)
 if i==1:ball(0,-.645,.25,.32,.13,.95,cream)
 for s in (-1,1):
  x=s*.48
  if ham:
   ball(x,0,.68,.49,.32,.48,c,'Ear');ball(x,-.1,.68,.32,.18,.32,pink,'Ear')
  else:
   for j,col in enumerate((c,pink)):
    b.ops.mesh.primitive_cone_add(vertices=3,radius1=.44-j*.16,radius2=.09,depth=.86+i*.17-j*.28)
    o=finish((s*.58,-.12-j*.115,.7),None,col,'Ear',.085);o.rotation_euler[1]=s*.23
  ball(x,-.39,-.66,.39,.45,.34,pink if ham else cream)
  ball(s*.73,-.52,-.34,.32,.34,.33,pink if ham else cream)
  ball(s*.29,-.69,.135,.173,.115,.25,ink,'Eye')
  ball(s*.31,-.748,.19,.05,.024,.06,'ffffff','Eye')
  ball(s*.46,-.73,-.112,.16,.049,.105,'ff9776')
  if i==0:
   for k in range(2):
    ball(s*.74,-.49,.18-k*.26,.4,.24,.103,'9a4422').rotation_euler[2]=s*.74
   ball(s*.14,-.445,.59,.11,.44,.28,'a34a24').rotation_euler[0]=-.55
 ball(0,-.79,-.116,.29,.086,.32,ink)
 ball(0,-.832,-.182,.18,.04,.16,'ff5771')
 for s in (-1,1):ball(s*.107,-.789,.015,.22,.102,.158,cream)
 ball(0,-.855,.072,.21 if i==1 else .146,.11,.105,ink)
 for k in range(5 if i==0 else 1):
  ball((-1 if i==0 else 1)*(.88+.077*k),.3,-.24+.154*k,.33,.32,.32,'ab5025' if k%2 else c,'Tail')
 save(n)
begin()
for radius,height,z,col in [(2.17,.54,0,'ee9206'),(2.15,.59,0,gold)]:
 b.ops.mesh.primitive_cylinder_add(vertices=96,radius=radius,depth=height)
 finish((0,0,z),None,col,r=.066)
for s in (-1,1):
 for rad,tube,col in [(2.015,.15,gold),(1.85,.044,'ffde37')]:
  b.ops.mesh.primitive_torus_add(major_segments=96,minor_segments=10,major_radius=rad,minor_radius=tube)
  finish((0,0,.277*s),None,col)
for k in range(72):
 t=k*pi/36
 box((2.164*cos(t),2.164*sin(t),0),(.07,.135,.419),gold,.03).rotation_euler[2]=t
for txt,z,y,size in [('EVO',-.31,.36,1.28),('TAP',-.31,-.58,1.28),('5',.31,.385,3.38),('РУБЛЕЙ',.31,-.94,.691),('1',.31,.385,3.38),('КОПЕЙКА',.31,-.94,.55)]:
 b.ops.object.text_add();a=b.context.object.data;a.body=txt;a.font=font;a.align_x='CENTER';a.align_y='CENTER';a.size=size;a.extrude=.088;a.bevel_depth=.026;a.bevel_resolution=2;a.resolution_u=4
 op.convert(target='MESH')
 finish((0,y,z),None,'ffde37','Five' if txt in ('5','РУБЛЕЙ') else 'One' if z>0 else 'Back').rotation_euler[1]=pi if z<0 else 0
save('coin')
