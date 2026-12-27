shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
 float t=smoothstep(.03,.447,SCREEN_UV.y);
 ALBEDO=mix(vec3(.004,.686,.976),vec3(.55,.956,1.),t);
}
