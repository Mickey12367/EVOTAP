shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float night=0.0;
uniform float dusk=0.0;
float star(vec2 p){
 vec2 cell=floor(p);
 float seed=fract(sin(dot(cell,vec2(12.9898,78.233)))*43758.54);
 float size=0.015+0.03*seed;
 return step(.78,seed)*(1.-smoothstep(0.,size,length(fract(p)-vec2(.27+.5*seed,.65-.34*seed))));
}
void fragment(){
 vec2 uv=SCREEN_UV;
 float t=smoothstep(.03,.447,uv.y);
 vec3 day=mix(vec3(.004,.686,.976),vec3(.55,.956,1.),t);
 vec3 evening=mix(vec3(.26,.26,.61),vec3(1.,.61,.35),t);
 vec3 dark=mix(vec3(.026,.049,.18),vec3(.19,.34,.62),t);
 vec2 p=vec2(uv.x*VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,uv.y);
 dark+=vec3(.79,.83,.94)*star(p*19.)*(1.-t);
 vec2 a=(uv-vec2(.81,.248))*vec2(VIEWPORT_SIZE.x/VIEWPORT_SIZE.y,1.);
 float moon=(1.-smoothstep(.021,.023,length(a)))*smoothstep(.019,.021,length(a-vec2(.009,-.006)));
 dark+=vec3(.98,.95,.79)*(moon+.21*exp(-52.*length(a)));
 ALBEDO=mix(mix(day,dark,night),evening,dusk);
}
