shader_type spatial;
render_mode specular_disabled;
varying vec2 p;
float noise(vec2 v){
 return fract(52.982*fract(dot(v,vec2(.06711,.005837))));
}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
 float v=sin(p.x*1.97+sin(p.y*.82))*.29+cos(p.y*1.54)*.28;
 float grain=noise(floor(p*47.))-.5;
 ALBEDO=mix(vec3(.277,.755,.205),vec3(.605,.901,.265),.54+v*.49)+vec3(grain*.048);
}
