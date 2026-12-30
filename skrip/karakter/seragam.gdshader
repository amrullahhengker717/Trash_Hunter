shader_type canvas_item;
uniform vec4 baju : source_color;
uniform vec4 sarung : source_color;
uniform bool warna;
uniform bool hanya_tekstur = false;
uniform bool ring_hd = false;
void fragment() {
	vec4 c = COLOR;
	if (ring_hd) {
		vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x * 1.6, 0.0);
		vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y * 1.6);
		vec3 rata = (texture(TEXTURE, UV+dx).rgb + texture(TEXTURE, UV-dx).rgb
			+ texture(TEXTURE, UV+dy).rgb + texture(TEXTURE, UV-dy).rgb) * 0.25;
		c.rgb = clamp(c.rgb + clamp(texture(TEXTURE, UV).rgb-rata, vec3(-0.12), vec3(0.12))*0.85, 0.0, 1.0);
		c.a = smoothstep(0.12, 0.88, c.a);
		// Hapus lingkaran sian bawaan atlas agar siluet sarung tetap terbaca.
		if (c.b > c.r + .13 && c.g > c.r + .10 && c.b > .65) {
			c.a = 0.;
		}
	}
	float lo = min(c.r,min(c.g,c.b));
	float hi = max(c.r,max(c.g,c.b));
	// Kain putih dan aksen merah pada seragam tim.
	if (lo > 0.50 && hi-lo < 0.18) {
		c.rgb *= baju.rgb;
	} else if (warna && (!hanya_tekstur || TEXTURE_PIXEL_SIZE.x < .01) && c.r > c.g*1.85 && c.r > c.b*1.55 && c.g < 0.32) {
		c.rgb = sarung.rgb*c.r + c.g*0.24;
	}
	COLOR = c;
}
