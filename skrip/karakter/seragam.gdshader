shader_type canvas_item;
uniform vec4 baju : source_color;
uniform vec4 sarung : source_color;
uniform bool warna;
void fragment() {
	vec4 c = COLOR;
	float lo = min(c.r,min(c.g,c.b));
	float hi = max(c.r,max(c.g,c.b));
	// Kain putih dan aksen merah pada seragam tim.
	if (lo > 0.50 && hi-lo < 0.18) {
		c.rgb *= baju.rgb;
	} else if (warna && c.r > c.g*1.85 && c.r > c.b*1.55 && c.g < 0.32) {
		c.rgb = sarung.rgb*c.r + c.g*0.24;
	}
	COLOR = c;
}
