shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float pixel_size : hint_range(1.0, 64.0) = 24.0;
uniform vec4 edge_color : source_color = vec4(0.95, 0.72, 0.24, 1.0);
uniform float edge_width : hint_range(0.01, 0.25) = 0.12;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	vec2 grid_uv = floor(UV * pixel_size) / pixel_size;
	float n = hash21(grid_uv);
	if (n < progress) {
		discard;
	}
	float edge = step(n, progress + edge_width) * step(0.001, progress);
	COLOR = vec4(mix(tex.rgb, edge_color.rgb, edge), tex.a);
}
