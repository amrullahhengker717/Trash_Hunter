shader_type canvas_item;
render_mode unshaded;

// Gerak kamera dalam koordinat tekstur. Panggung jauh lebih lambat dari kanvas ring.
uniform vec2 geser;
uniform float maju;
uniform float aksen;
uniform float tumbuk;
uniform vec4 warna : source_color;
void fragment() {
	vec2 p = UV - .5;
	float tribun = smoothstep(.12,.48,UV.y);
	float lantai = smoothstep(.51,.56,UV.y) * max(0.,UV.y-.52) * 2.;
	float dekat = .16+.32*tribun+lantai;
	// Pertahankan garis lantai dan garis horizon ketika sudut pandang bergeser.
	vec2 uv = .5 + p / (1.+maju*(.34+.42*tribun+.54*lantai));
	uv.x += geser.x*dekat;
	uv.y += geser.y*(.32+.25*tribun+.46*lantai);
	vec3 latar = texture(TEXTURE,uv).rgb;
	float sudut = smoothstep(.08,.52,dot(p,p));
	float terang = 1.-sudut*(.22+.43*aksen)-.18*aksen;
	// Pecah warna tribun sebentar di belakang siluet, HUD tetap terbaca.
	if (tumbuk > .001) {
		float cahaya = dot(latar,vec3(.24,.62,.14));
		vec3 cetak = mix(vec3(.027,.021,.076),warna.rgb,smoothstep(.16,.6,cahaya));
		cetak += warna.rgb*.46*(1.-smoothstep(.04,.28,dot(p,p)));
		latar = mix(latar,cetak,tumbuk);
	}
	COLOR = vec4(latar*terang,1.);
}
