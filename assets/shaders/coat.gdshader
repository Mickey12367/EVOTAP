shader_type spatial;
render_mode unshaded;
uniform sampler2D fibres:filter_linear_mipmap,repeat_enable;
uniform sampler2D normal_tex:hint_normal,filter_linear_mipmap,repeat_enable;
uniform sampler2D roughness_map:filter_linear_mipmap,repeat_enable;
uniform float detail=0.5;
void fragment() {
 vec3 n=normalize(NORMAL);
 vec3 tint=pow(max(COLOR.rgb,vec3(0.)),vec3(.45455));
 vec2 fur_uv = UV * vec2(1.35,1.82);
 float grain=texture(fibres,fur_uv).r-.85;
 if(detail>0.) n=normalize(n+detail*(texture(normal_tex,fur_uv).rgb*2.-1.)*vec3(.21,.21,.03));
 vec3 key=normalize(vec3(-.46,.76,.58));
 float diffuse=smoothstep(-.82,1.,dot(n,key));
 vec3 col=tint*mix(vec3(.48,.478,.56),vec3(1.14,1.10,1.04),diffuse);
 float rim=pow(1.-clamp(n.z,0.,1.),2.7);
 float back=max(0.,dot(n,normalize(vec3(.74,.63,-.23))));
 col+=vec3(.99,.88,.72)*rim*(.026+.22*back*back);
 col+=tint*grain*(.23+detail*.29);
 float wet=1.-smoothstep(.10,.17,max(max(tint.r,tint.g),tint.b));
 float rough=detail>0.?texture(roughness_map,fur_uv).r:.8;
 col+=pow(max(0.,dot(n,normalize(vec3(-.2,.35,1.)))),mix(14.,55.,wet))*mix(.088*(1.-rough),.17,wet);
 ALBEDO=col;
}
