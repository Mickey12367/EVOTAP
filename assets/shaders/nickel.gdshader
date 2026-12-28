shader_type spatial;
render_mode unshaded;
uniform int layer;
uniform vec3 finish=vec3(1.0);
uniform float detail;
uniform float flash;
varying vec3 local;
float grain(vec2 p){return fract(52.982*fract(dot(p,vec2(.06711,.005837))));}
void vertex(){local=VERTEX;}
void fragment(){
 vec2 p=local.xy;
 vec3 n=normalize(NORMAL);
 float h=clamp(.5+p.y*.23,0.,1.);
 float sun=dot(n,normalize(vec3(-.51,.71,.46)));
 float radial=length(p);
 float scuff=grain(floor(p*96.))-.5;
 float wave=sin(p.x*1.55+p.y*1.6+sin(TIME*.7)*.35);
 float value=.48+.156*h+.09*wave;
 if(layer==0){
  value-=.22*smoothstep(1.69,1.94,radial);
  if(detail>0.){
   vec2 cut=vec2(dot(p,vec2(.8,.6)),dot(p,vec2(-.6,.8)));
   float scratches=step(.962,grain(vec2(floor(cut.y*103.),.9)))*max(0.,sin(cut.x*5.+floor(cut.y*103.)));
   value+=scratches*.129;
  }
 }else if(layer==1){
  value=.227+.155*sun;
 }else if(layer==2){
  value=mix(.22,.925,smoothstep(.35,.91,n.z))+.084*sun+.037*wave;
 }else{
  value=.485+.195*sun+.183*sin(n.y*6.+n.x*4.+wave)+.146*wave;
  value+=.238*smoothstep(.58,.93,sun);
  if(layer==4)value+=.174;
 }
 value+=.056*scuff+.125*flash*max(0.,1.-abs(p.x-.47*p.y+5.*flash-2.7)*1.8);
 ALBEDO=finish*vec3(value)*mix(vec3(.81,.914,1.068),vec3(1.08,1.027,.958),h);
}
