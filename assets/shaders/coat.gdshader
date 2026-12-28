shader_type spatial;
render_mode unshaded;
uniform sampler2D fibres:filter_linear_mipmap,repeat_enable;
uniform sampler2D normal_tex:hint_normal,filter_linear_mipmap,repeat_enable;
uniform float detail=0.5;
void fragment(){
 vec3 n=normalize(NORMAL);
 vec3 tint=pow(max(COLOR.rgb,vec3(0.)),vec3(.45455));
 float grain=texture(fibres,UV*1.6).r-.85;
 if(detail>0.)n=normalize(n+detail*(texture(normal_tex,UV*1.6).rgb*2.-1.)*vec3(.26,.26,.04));
 float light=clamp(.53+.65*dot(n,normalize(vec3(-.43,.68,.61))),0.,1.);
 vec3 col=tint*mix(vec3(.58,.51,.56),vec3(1.11,1.08,1.04),light);
 col+=.081*pow(1.-clamp(n.z,0.,1.),3.)+tint*grain*(.12+detail*.27);
 ALBEDO=col;
}
