shader_type canvas_item;
uniform vec2 viewport;
uniform float time;
uniform float intensity;
uniform float dark;
void fragment(){
 vec2 p=(UV-.5)*viewport/1080.;
 p.y+=.038;
 float r=length(p);
 vec3 space=mix(vec3(.037,.045,.155),vec3(.236,.103,.42),exp(-3.2*r));
 float radius=.035+intensity*.36;
 float a=atan(p.y,p.x+.00001);
 float l=r/radius;
 float phase=a*3.-time*5.+l*9.;
 float ring=abs(l-1.+.037*sin(phase)+.019*sin(5.*a+time*3.));
 float edge=exp(-19.*ring);
 float swirl=sin(phase-l*17.)*.5+.5;
 float disc=1.-smoothstep(.75,1.08,l);
 vec3 gate=vec3(.23,.105,.62)*exp(-3.5*ring)+vec3(.5,.3,.81)*edge;
 gate+=vec3(.35,.8,.93)*exp(-93.*ring);
 gate+=vec3(.43,.11,.73)*swirl*swirl*disc*l;
 gate+=vec3(.68,.4,.96)*exp(-7.*abs(l-.75+.095*cos(phase)))*swirl;
 vec3 tint=mix(space,vec3(.019,.016,.093),disc*intensity);
 float alpha=max(dark,intensity*min(1.,disc+exp(-3.*ring)));
 COLOR*=vec4(tint+gate*intensity,alpha);
}
