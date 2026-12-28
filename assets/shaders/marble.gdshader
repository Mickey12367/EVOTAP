shader_type spatial;
void fragment(){
 vec2 p=UV*23.;
 float vein=abs(sin(p.x+p.y*.47+.6*sin(p.y*1.6)+.14*sin(p.x*7.)));
 ALBEDO=mix(vec3(.58,.68,.8),vec3(.97,.965,.93),smoothstep(.0,.11,vein));
 ROUGHNESS=.29;
}
