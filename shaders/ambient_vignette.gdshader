shader_type canvas_item;

uniform float vignette_intensity : hint_range(0.0, 1.0) = 0.35;
uniform float danger_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float dist = length(centered) * 1.4142;
	float vig = smoothstep(0.45, 1.15, dist) * vignette_intensity;
	float pulse = 0.55 + 0.45 * sin(TIME * 5.0);
	float danger = smoothstep(0.4, 1.1, dist) * danger_amount * pulse * 0.45;
	vec3 col = mix(vec3(0.02, 0.03, 0.06), vec3(0.75, 0.08, 0.14), clamp(danger * 2.0, 0.0, 1.0));
	COLOR = vec4(col, clamp(vig + danger, 0.0, 0.78));
}
