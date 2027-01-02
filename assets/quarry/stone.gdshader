shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform sampler2D fissures : filter_linear_mipmap,repeat_disable;
uniform sampler2D grain : filter_linear_mipmap,repeat_enable;
uniform vec3 metal : source_color;
uniform float seam=0.;
varying float cleft;
uniform float carbon=0.;
uniform float gold=0.;
uniform float level=0.;
uniform float pulse=0.;
uniform float night=0.;
uniform vec2 strike=vec2(0.);
uniform vec2 origin=vec2(0.);
varying vec3 local;
uniform float flight=-1.;
void vertex(){
 local=VERTEX;
 cleft=0.;
 if(flight>=0.){
  vec3 pivot=vec3(UV,UV2.x);
  float seed=UV2.y;
  float t=flight;
  // Faces towards the heart of the old boulder expose fresh mineral.
  cleft=1.-smoothstep(-.4,.15,dot(normalize(pivot-vec3(0.,2.,0.)),NORMAL));
  float angle=t*(seed-.5)*16.;
  mat2 spin=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
  vec3 v=local-pivot;
  v.xy=spin*v.xy;
  v.zy=spin*v.zy;
  NORMAL.xy=spin*NORMAL.xy;
  NORMAL.zy=spin*NORMAL.zy;
  float side=pivot.x<0.?-1.:1.;
  float outward=1.-exp(-10.*t);
  vec3 p=pivot+vec3(side*(2.45+.7*seed),(.3+seed*1.6),pivot.z*.4)*outward;
  p.y+=t*(1.9+seed)-43.*t*t;
  float radius=1.-smoothstep(.028,.34,t);
  p.y=max(p.y,pivot.y*radius);
  VERTEX=p+v*radius;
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
 rock+=carbon*vec3(.067,.082,.11)*(.56+.76*a+.44*grit);
 vein*=smoothstep(.23,.61,b+.19*grit);
 rock=mix(rock,metal*(.59+.52*b+.22*grit),vein);
 rock=mix(rock,rock*.52+metal*(.13+.28*b)+vec3(.065,.067,.08),cleft);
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
 glint*=(1.-f)*(1.-cleft*.86);
 METALLIC=.46*glint;
 ROUGHNESS=.84-.53*glint+.08*b+.08*gold;
 ALBEDO=rock/(vec3(1.)+gold*rock*.33);
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 EMISSION=(rock*(.085+.30*night)+night*vec3(.02,.031,.052)+rim*vec3(.094,.14,.18)*(.42+carbon+.43*night))*(1.-f*.83)+pulse*vec3(1.,.61,.23)*(1.-smoothstep(.0,.63,dent))*.68;
 NORMAL=normalize(NORMAL+.105*vec3(a-b,b-grit,0.));
}
