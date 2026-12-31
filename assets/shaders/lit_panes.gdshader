shader_type spatial;
render_mode specular_disabled;
uniform float night=0.;
uniform bool shop=false;
varying float lamp;
void vertex(){
 vec3 loc=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 lamp=shop ? float(VERTEX.z>.802 && VERTEX.z<.833) : step(.21,fract(sin(dot(MODEL_MATRIX[3].xy,vec2(49.5,83.17)))*853.45));
}
void fragment(){
 vec3 warm=vec3(1.0,.76,.36);
 ALBEDO=COLOR.rgb;
 EMISSION=night*lamp*warm*(shop?.87:.73);
}
