shader_type spatial;
render_mode unshaded;
uniform int layer;
uniform float detail;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 vec2 p=local.xy;
 vec3 n=normalize(NORMAL);
 float h=clamp(.5+p.y*.23,0.,1.);
 float sun=dot(n,normalize(vec3(-.48,.78,.51)));
 float arc=sin(10.*atan(p.y,p.x)+TIME*.55)*.5+.5;
 float wave=sin(p.x*.9+p.y*1.2+TIME*.83);
 float glint=pow(max(0.,cos(p.x*.91-p.y*.49-TIME*1.48)),26.);
 vec3 c=mix(vec3(.94,.49,.008),vec3(1.,.87,.124),h);
 if(layer==0){ // recessed disk
  c=mix(vec3(1.,.76,.012),vec3(1.,.61,.0),smoothstep(.68,1.89,length(p)));
  c+=vec3(.04,.081,.02)*wave;
  c-=vec3(.11,.16,.01)*smoothstep(1.69,1.87,length(p))*h;
  float grain=fract(52.982*fract(dot(p*280.,vec2(.06711,.005837))));
  c+=(grain-.5)*.032*detail;
 }else if(layer==1){
  c=mix(vec3(.48,.174,.0),vec3(.79,.341,.003),sun*.5+.5);
 }else if(layer==2){
  c=mix(vec3(.48,.19,.003),vec3(1.,.824,.103),smoothstep(-.2,.85,n.z));
  c+=vec3(.04,.09,.121)*(h+wave*.39);
 }else if(layer==3){
  c=mix(vec3(.56,.22,.0),vec3(1.,.755,.042),clamp(sun*.67+.38,0.,1.));
  c+=vec3(.09,.16,.045)*arc;
 }else if(layer==4){
  c+=vec3(.096,.147,.175);
 }else{
  c+=vec3(.025,.073,.06)*arc;
 }
 if(layer>1){
  c+=vec3(.31,.41,.42)*smoothstep(.665,.969,sun);
  c-=vec3(.22,.24,.055)*smoothstep(.02,.58,-sun);
  c+=vec3(.21,.26,.23)*pow(1.-max(0.,n.z),4.);
  c+=detail*vec3(.39,.45,.48)*pow(max(0.,dot(n,normalize(vec3(.3,.57,.72)))),28.);
 }
 if(layer!=1)c+=glint*vec3(.12,.13,.115)*(.4+detail);
 ALBEDO=clamp(c,vec3(0.),vec3(1.));
}
