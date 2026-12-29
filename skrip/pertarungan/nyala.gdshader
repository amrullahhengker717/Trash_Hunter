shader_type canvas_item;
render_mode unshaded;
uniform float fase;
uniform float daya;
uniform vec4 bara : source_color;
float acak(vec2 p) {
	vec3 a = fract(vec3(p.xyx)*vec3(.1031,.11369,.13787));
	a += dot(a,a.yzx + 19.19);
	return fract((a.x+a.y)*a.z);
}
float riak(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(acak(i),acak(i+vec2(1.,0.)),f.x),
		mix(acak(i+vec2(0.,1.)),acak(i+vec2(1.)),f.x),f.y);
}
void fragment() {
	// Api mengalir dari pinggang ke atas, membelah menjadi lidah-lidah cahaya.
	float h = 1.0-UV.y;
	float x = UV.x*2.0-1.0;
	float t = fase*2.6;
	float arus = riak(vec2(x*3.2,h*4.0-t));
	float u = x + (arus-.5)*.22 + .034*sin(h*12.-t*3.+x*5.);
	float pita = riak(vec2(u*10.0,h*2.6-t*1.27))*.70 + riak(vec2(u*24.,h*6.0-t*2.55))*.30;
	float bentuk = abs(u)*1.18 + pow(h,2.35)*(1.04-.17*daya);
	float api = .58+.18*daya + (pita-.54)*.71+(arus-.5)*.21-bentuk;
	float nyala = smoothstep(-.018,.025,api);
	float pijar = smoothstep(-.29,.05,api);
	float inti = smoothstep(.07,.11,api) * (1.0-smoothstep(.15,.21,api));
	float bara_dalam = smoothstep(.24,.27,api+.16*(pita-.5));
	float alur = smoothstep(.62,.68,pita+.18*(arus-.5));
	vec3 warna = mix(bara.rgb*.80,vec3(1.),inti*.76+bara_dalam*.27);
	warna += vec3(.30,.24,.07)*nyala*(1.0-bara_dalam)+alur*.40;
	float alpha = (.28*pijar+.54*nyala)*(1.0-.51*bara_dalam+.2*alur)*smoothstep(0.,.16,h)*(1.-smoothstep(.80,.995,h));
	COLOR = vec4(warna,alpha*(1.-smoothstep(.8,1.,abs(x))));
}
