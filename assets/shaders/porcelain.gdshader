shader_type spatial;
render_mode unshaded;
uniform vec3 tint : source_color;
uniform float gloss;
void fragment(){
 vec3 n=normalize(NORMAL);
 float l=clamp(dot(n,normalize(vec3(-.52,.72,.54)))*.52+.58,0.,1.);
 float rim=pow(1.-max(n.z,0.),3.);
 vec3 c=tint*mix(vec3(.638,.492,.49),vec3(1.06,1.04,1.06),l);
 c+=vec3(.095,.071,.061)*rim;
 c+=smoothstep(.72,1.,l)*vec3(.09,.064,.03);
 c+=gloss*pow(max(0.,dot(n,normalize(vec3(-.3,.52,.79)))),13.)*.166;
 ALBEDO=c;
}
