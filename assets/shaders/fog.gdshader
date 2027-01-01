shader_type canvas_item;
uniform sampler2D landscape : source_color, filter_linear, repeat_disable;
uniform sampler2D haze : filter_linear, repeat_disable;
uniform bool second = false;
uniform bool moving = false;
uniform float reveal = 0.0;
uniform vec2 card = vec2(842.,462.);
uniform float radius = 43.;

float rim(vec2 p){
 vec2 d=abs(p)-(card*.5-radius);
 return length(max(d,vec2(0.)))+min(max(d.x,d.y),0.)-radius;
}
void fragment(){
 // Artwork and strip share one antialiased edge. Shadow has its own distance field.
 vec2 p=(UV-.5)*(card+vec2(52.,64.));
 vec2 uv=p/card+.5;
 float d=rim(p);
 float aa=max(.65,fwidth(d)*.62);
 float coverage=1.-smoothstep(-aa,aa,d);
 float shade=.29*(1.-smoothstep(0.,19.,rim(p-vec2(0.,10.))));
 vec2 photo=vec2(uv.x,uv.y*1.52);
 vec3 color=texture(landscape,vec2(photo.x,photo.y*.83+.085)).rgb;
 vec3 strip=vec3(.069,.156,.32);
 if(second){
   float t=moving?TIME*.22:0.;
   float n=texture(haze,vec2(photo.x*.8+.1+.085*sin(t+photo.y*2.),photo.y+.07*cos(t+photo.x*5.))).r;
   float light=1.-smoothstep(.0,.68,length((photo-.5)*vec2(1.43,.88)));
   vec3 veil=mix(vec3(.065,.065,.253),vec3(.45,.32,.82),light);
   veil+=vec3(.29,.25,.47)*(n-.29);
   vec2 grid=photo*vec2(23.,9.);
   float seed=fract(sin(dot(floor(grid),vec2(9.71,1.66)))*739.23);
   vec2 star=abs(fract(grid)-.26-.47*seed);
   veil+=vec3(.8,.77,1.)*smoothstep(.72,1.,seed)*(1.-smoothstep(.002,.044,length(star))+.28*exp(-19.*length(star)));
   float trail=.46+sin(photo.x*5.+t)*.18;
   veil+=vec3(.115,.092,.225)*exp(-9.*abs(photo.y-trail));
   veil+=vec3(.078,.13,.21)*exp(-17.*abs(photo.y-.50-.26*sin(photo.x*7.9-t*.41)));
   float open=1.-smoothstep(reveal*1.5-.48,reveal*1.5+.01,length((photo-.5)*vec2(1.3,1.))+.1*n);
   color=mix(veil,color,reveal<=0.?0.:open);
   strip=mix(vec3(.119,.093,.303),vec3(.20,.112,.228),reveal);
 }
 color=mix(color,strip,smoothstep(300.,302.,uv.y*card.y));
 color+=vec3(.22,.2,.26)*(1.-smoothstep(0.,2.,abs(uv.y*card.y-302.)));
 color=mix(color,vec3(.86,.90,1.),smoothstep(-4.-aa,-3.+aa,d)*.78);
 float a=coverage+shade*(1.-coverage);
 vec3 rgb=mix(vec3(.028,.07,.17),color,coverage/max(a,.0001));
 COLOR*=vec4(rgb,a);
}
