shader_type spatial;
render_mode unshaded, cull_disabled;
varying vec3 p;
uniform float night=0.;
void vertex(){
 p=VERTEX;
 VERTEX.y+=.023*sin(length(p.xz)*19.-TIME*5.)+.014*sin(p.y*8.+TIME*4.);
}
void fragment(){
 float rim=pow(1.-abs(NORMAL.z),1.6);
 float caustic=pow(abs(cos(p.y*5.+length(p.xz)*9.-TIME*3.)),14.);
 ALBEDO=mix(vec3(.035,.57,.944),vec3(.49,.98,1.),clamp(.3+NORMAL.y*.5+rim*.45+caustic*.33,0.,1.));
 ALBEDO=mix(ALBEDO,vec3(.22,.85,1.),night*.28);
 ALPHA=.862;
}
