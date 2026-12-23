shader_type canvas_item;
render_mode unshaded;

uniform float danger : hint_range(0.0, 1.0) = 0.0;
uniform float hurt : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 c = UV - 0.5;
	float r = length(c * vec2(1.0, 0.8));
	float pulse = 0.62 + 0.38 * sin(TIME * 6.2);
	float edge = smoothstep(0.24, 0.74, r);
	float grain = (hash21(UV * vec2(1400.0, 900.0) + TIME * 37.0) - 0.5) * 0.10;
	float a = edge * (danger * 0.52 * pulse + grain * danger) + hurt * (0.25 + edge * 0.65);
	vec3 col = mix(vec3(0.30, 0.01, 0.02), vec3(0.72, 0.04, 0.03), clamp(hurt + danger * 0.35, 0.0, 1.0));
	COLOR = vec4(col, clamp(a, 0.0, 0.92));
}