shader_type canvas_item;
float hash(vec2 p){return fract(sin(dot(p,vec2(41.8,91.3)))*8647.321);}
float noise(vec2 p){
 vec2 a=floor(p);
 vec2 f=smoothstep(vec2(0.),vec2(1.),fract(p));
 return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+vec2(1,1)),f.x),f.y);
}
void fragment(){
 vec2 uv=UV;
 float t=TIME*.13;
 float fog=.52*noise(uv*vec2(5.,3.)+t)+.31*noise(uv*vec2(8.,6.)-t)+.17*noise(uv*vec2(21.,15.)+t);
 float ridge=.46-.41*noise(vec2(uv.x*9.,0.));
 float glow=1.-length((uv-vec2(.5,.4))*vec2(1.54,1.));
 vec3 c=mix(vec3(.067,.091,.268),vec3(.474,.445,.749),glow);
 c*=1.-.49*smoothstep(ridge-.12,ridge+.14,uv.y);
 c+=vec3(.338,.387,.536)*smoothstep(.15,.83,fog);
 COLOR=vec4(c,1.)*COLOR;
}
