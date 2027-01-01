shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D fissures : filter_linear_mipmap,repeat_disable;
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform vec3 metal : source_color;
uniform float seam=0.;
uniform float level=0.;
uniform float pulse=0.;
uniform float night=0.;
uniform vec2 strike=vec2(0.);
uniform vec2 origin=vec2(0.);
varying vec3 local;
uniform float flight=-1.;
void vertex(){
 local=VERTEX;
 if(flight>=0.){
  vec3 pivot=vec3(UV,UV2.x);
  float seed=UV2.y;
  float t=flight;
  float angle=t*(seed-.5)*12.;
  mat2 spin=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
  vec3 v=local-pivot;
  v.xy=spin*v.xy;
  v.zy=spin*v.zy;
  NORMAL.xy=spin*NORMAL.xy;
  NORMAL.zy=spin*NORMAL.zy;
  vec3 vel=vec3(sign(pivot.x)*2.6,1.8+seed*3.,sign(pivot.z)*2.)+.81*pivot;
  vec3 p=pivot+vel*t;
  p.y-=15.*t*t;
  if(p.y<.14){p.y=.14+(.14-p.y)*.17;}
  VERTEX=p+v*(1.-smoothstep(.10,.59,t));
 }
}
void fragment(){
 vec2 uv=local.xy+local.z*vec2(.31,.59);
 float a=texture(grain,uv*.17).r;
 float b=texture(grain,uv*.76).r;
 float grit=texture(grain,uv*2.7).r;
 vec3 rock=COLOR.rgb*(.51+.63*a+.23*b+.19*grit);
 float fleck=smoothstep(.71,.82,grit+b*.12);
 float band=abs(fract(a*.53+b*.12+uv.x*.27-uv.y*.39)-.5);
 float vein=1.-smoothstep(seam,seam+.015,band);
 if(seam<=0.){vein=0.;}
 rock=mix(rock,metal*(.69+.66*b),vein);
 rock+=fleck*.034;
 float glint=max(COLOR.a,vein);
 vec2 p=vec2(local.x,local.y*.933-local.z*.36-1.88);
 vec2 q=(p-origin)/7.6;
 vec4 mask=texture(fissures,q+.5);
 float f=mask.a*(1.-smoothstep(level*.54,level*.54+.025,length(q)))*step(.001,level);
 float dent=length(p-strike)*(.8+b*.5);
 float cut=1.-smoothstep(.085,.18,dent);
 if(level>0.){rock=mix(rock,vec3(.041,.032,.031),cut);}
 rock=mix(rock,mix(vec3(.012,.008,.016),rock*1.65+.08,mask.r),f);
 METALLIC=.46*glint;
 ROUGHNESS=.84-.53*glint+.08*b;
 ALBEDO=rock;
 EMISSION=rock*(.11+.48*night)+night*vec3(.043,.056,.076)+pulse*vec3(1.,.61,.23)*(1.-smoothstep(.0,.63,dent))*.68;
 NORMAL=normalize(NORMAL+.105*vec3(a-b,b-grit,0.));
}
