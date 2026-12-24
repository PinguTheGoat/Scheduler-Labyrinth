shader_type canvas_item;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float diamond_pixel_size : hint_range(4.0, 48.0) = 18.0;
uniform vec4 transition_color : source_color = vec4(0.04, 0.05, 0.09, 1.0);

void fragment() {
	vec2 frag_coord = FRAGCOORD.xy;
	float x_fraction = fract(frag_coord.x / diamond_pixel_size);
	float y_fraction = fract(frag_coord.y / diamond_pixel_size);
	float x_dist = abs(x_fraction - 0.5);
	float y_dist = abs(y_fraction - 0.5);
	float d = x_dist + y_dist;
	float uv_bias = UV.x * 0.45;
	if (d + uv_bias > progress * 1.5) {
		discard;
	}
	COLOR = transition_color;
}
