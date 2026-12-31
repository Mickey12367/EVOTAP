shader_type spatial;
render_mode specular_disabled;
void vertex(){
 vec3 w=MODEL_MATRIX[3].xyz;
 VERTEX.x+=.048*sin(TIME*1.6+w.x*.8+w.z*.6+VERTEX.y*.3);
}
void fragment(){ALBEDO=COLOR.rgb;}
