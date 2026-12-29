shader_type canvas_item;

// Grain anchored to the illustration so it stays still while the camera pans.
float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec4 c = COLOR;
	float bayang = sin(p.x * 0.008 + p.y * 0.012 - TIME * 0.15);
	bayang += sin(p.x * 0.012 - p.y * 0.005 - TIME * 0.23);
	c.rgb *= mix(vec3(1.035, 1.01, 0.965), vec3(0.81, 0.88, 1.0), smoothstep(0.55, 1.55, bayang));
	c.rgb += (grain(floor(p)) - 0.5) * 0.042;
	if (p.y > 1395.0 && c.g > c.r * 1.45 && c.b > c.r * 1.2) {
		float kilau = sin(p.y * 0.43 + TIME * 2.0 + sin(p.x * 0.045)) + sin(p.x * 0.085 - TIME + p.y * 0.16);
		c.rgb += smoothstep(1.73, 2.0, kilau) * 0.3;
	}
	COLOR = c;
}
