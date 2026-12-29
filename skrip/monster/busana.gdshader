shader_type canvas_item;
uniform vec4 kaus : source_color;
uniform vec4 celana : source_color;
uniform float batas;
varying float tinggi;
void vertex() {
	tinggi = VERTEX.y;
}
void fragment() {
	vec4 c = COLOR;
	bool kilau = c.b > c.r * 1.15 && c.g > 0.6;
	if (tinggi < batas && !kilau && !(c.r>0.61 && c.g>0.42 && c.b<0.65)) {
		c.a = 0.0;
	}
	if (c.r > 0.39 && c.g > c.b * 1.42 && c.r < 0.81 && !kilau) {
		c.rgb = kaus.rgb * (c.r * 1.38);
	} else if (c.r > 0.15 && c.r < 0.38 && c.b < 0.34) {
		c.rgb = celana.rgb * (c.r * 3.5);
	}
	COLOR = c;
}
