shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D coat : source_color,filter_linear_mipmap_anisotropic;
void fragment() {
	vec3 n=normalize(NORMAL)*(FRONT_FACING?1.0:-1.0);
	vec3 base=texture(coat,UV).rgb;
	float key=smoothstep(-.75,.85,dot(n,normalize(vec3(-.43,.68,.61))));
	float rim=pow(1.0-clamp(n.z,0.,1.),3.);
	ALBEDO=base*mix(vec3(.64,.65,.76),vec3(1.19,1.14,1.08),key)+vec3(.047,.054,.061)*rim;
}
