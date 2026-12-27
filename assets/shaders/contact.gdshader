shader_type spatial;
render_mode unshaded, depth_draw_never, cull_disabled;
uniform vec4 tint:source_color;
void fragment(){
 float d=length(UV-.5)*2.;
 ALBEDO=tint.rgb;
 ALPHA=(1.-smoothstep(.46,1.,d))*tint.a;
}
