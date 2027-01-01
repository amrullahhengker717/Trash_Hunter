shader_type spatial;
render_mode unshaded;
uniform vec4 cat : source_color;
uniform float kilap = 0.0;
void fragment() {
	vec3 n = normalize(NORMAL);
	float key = dot(n,normalize(vec3(-.56,.86,.44)));
	float cut = smoothstep(.11,.15,key);
	vec3 c = mix(cat.rgb*vec3(.6,.49,.63),cat.rgb,cut);
	c = mix(c,cat.rgb*vec3(.29,.23,.38),1.-smoothstep(-.54,-.49,key));
	float rim = smoothstep(.63,.74,dot(n,normalize(vec3(.96,.37,-.32))));
	c += vec3(1.,.64,.33)*rim*.74;
	c += vec3(.93,.86,.84)*kilap*smoothstep(.94,.98,dot(n,normalize(vec3(-.4,.5,.8))));
	ALBEDO = mix(vec3(.049,.035,.116),c,smoothstep(.045,.17,dot(n,VIEW)));
}
