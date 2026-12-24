shader_type canvas_item;

uniform vec4 aura_color : source_color = vec4(0.32, 0.85, 0.92, 1.0);
uniform float tint_strength : hint_range(0.0, 1.0) = 0.0;
uniform float pulse_speed : hint_range(0.0, 8.0) = 2.6;
uniform float glow_alpha : hint_range(0.0, 1.0) = 0.28;

void fragment() {
	vec4 tex = texture(TEXTURE, UV) * COLOR;
	float pulse = 0.5 + 0.5 * sin(TIME * pulse_speed);
	vec3 tinted = mix(tex.rgb, tex.rgb * aura_color.rgb * 1.35, tint_strength);
	vec3 glowing = mix(tinted, aura_color.rgb, glow_alpha * pulse * 0.45);
	COLOR = vec4(glowing, tex.a);
}
