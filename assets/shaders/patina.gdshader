shader_type spatial;
uniform vec3 tint:source_color;
uniform int surface=0;
varying vec3 site;
void vertex(){site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(mod(p,111.),vec2(12.983,58.83)))*4287.552);}
float noise(vec2 p){
 vec2 a=floor(p);vec2 f=fract(p);f=f*f*(3.-2.*f);
 return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+1.),f.x),f.y);
}
void fragment(){
 vec2 uv=surface<2?site.xz:site.xy;
 float wear=noise(uv*1.65)*.55+noise(uv*10.)*.34+noise(uv*49.)*.11;
 vec3 base=tint*(.81+.35*wear);
 if(surface==3){
  vec2 grid=uv*vec2(4.2,9.);
  grid.x+=mod(floor(grid.y),2.)*.5;
  float mortar=min(fract(grid.x)*2.,fract(grid.y));
  base=mix(base*(.87+.22*hash(floor(grid))),vec3(.86,.795,.687),.48*(1.-smoothstep(.032,.086,mortar)));
 }
 if(surface==2||surface==3){
  base*=.85+.17*smoothstep(.04,1.1,uv.y);
  base=mix(base,vec3(.77,.675,.57),.48*smoothstep(.65,.756,wear));
 }else if(surface==0){
  float seams=abs(noise(uv*1.25+noise(uv*5.)*.17)-.478);
  base*=1.-.33*(1.-smoothstep(.002,.013,seams))*smoothstep(.46,.656,wear);
 }else{
  base=mix(base,vec3(.56,.58,.29),smoothstep(.53,.71,wear)*.6);
 }
 ALBEDO=base;
 ROUGHNESS=.89;
}
