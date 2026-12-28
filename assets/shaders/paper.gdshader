shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D face_tex:source_color,filter_linear_mipmap;
uniform sampler2D reverse_tex:source_color,filter_linear_mipmap;
uniform float flash=0.;
uniform float detail;
void vertex(){
 VERTEX.z+=(.126+flash*.18)*sin(VERTEX.x*1.3+TIME*1.1)+.035*VERTEX.y*VERTEX.y;
}
void fragment(){
 vec3 ink=FRONT_FACING?texture(face_tex,UV).rgb:texture(reverse_tex,vec2(1.-UV.x,UV.y)).rgb;
 float ridge=cos(UV.x*8.6+TIME*1.1);
 ALBEDO=ink*(.966+.068*ridge)+.045*flash;
}
