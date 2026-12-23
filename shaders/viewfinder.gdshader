shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float amount : hint_range(0.0, 1.0) = 0.0;
uniform float danger : hint_range(0.0, 1.0) = 0.0;
uniform float flash : hint_range(0.0, 1.0) = 0.0;
uniform float hurt : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 c = uv - 0.5;
	float tf = floor(TIME * 14.0);
	float band = step(0.965, hash21(vec2(floor(uv.y * 90.0), tf))) * danger;
	uv.x += band * 0.018 * sin(uv.y * 300.0 + TIME * 40.0) + danger * 0.0018 * sin(uv.y * 70.0 + TIME * 19.0);
	vec2 uvc = clamp(uv, vec2(0.001), vec2(0.999));
	vec3 orig = texture(screen_tex, uvc).rgb;
	float r = length(c * vec2(1.0, 0.8));
	float ca = (0.0012 + danger * 0.0042) * (0.2 + r * 2.2) + band * 0.006;
	vec3 col;
	col.r = texture(screen_tex, uvc + vec2(ca, 0.0)).r;
	col.g = texture(screen_tex, uvc).g;
	col.b = texture(screen_tex, uvc - vec2(ca, 0.0)).b;
	float lum = dot(col, vec3(0.299, 0.587, 0.114));
	vec3 sick = vec3(lum) * vec3(0.86, 0.94, 0.64);
	col = mix(col, sick, 0.58 + danger * 0.2);
	col *= vec3(0.90, 0.96, 0.74) * 1.9;
	col = pow(max(col, vec3(0.0)), vec3(0.92));
	col += vec3(0.006, 0.009, 0.004);
	col *= 0.94 + 0.06 * sin(uv.y * 1100.0);
	float g = hash21(uv * vec2(1600.0, 900.0) + fract(TIME * 0.41) * 100.0) - 0.5;
	col += vec3(g) * (0.11 + danger * 0.16);
	col *= 1.0 + danger * 0.18 + band * 0.25;
	float vig = smoothstep(1.02, 0.26, r);
	col *= mix(0.14, 1.0, vig);
	float m = smoothstep(0.0, 1.0, clamp(amount, 0.0, 1.0));
	vec3 outc = mix(orig, col, m);
	float bl = dot(outc, vec3(0.299, 0.587, 0.114));
	outc = mix(outc, vec3(bl) * vec3(1.03, 0.97, 0.86), 0.12);
	outc *= vec3(1.0, 0.975, 0.93);
	float g2 = hash21(uv * vec2(960.0, 600.0) + TIME * 9.0) - 0.5;
	outc += vec3(g2) * (0.032 + danger * 0.02);
	float gv = smoothstep(1.18, 0.30, length(c * vec2(1.0, 0.86)));
	outc *= mix(0.10, 1.0, gv) * 0.86;
	outc *= 1.0 - 0.10 * smoothstep(0.32, 0.5, abs(uv.y - 0.5));
	outc = mix(outc, vec3(1.0, 0.96, 0.86), clamp(flash, 0.0, 1.0));
	outc = mix(outc, vec3(0.46, 0.02, 0.02), clamp(hurt, 0.0, 1.0) * 0.62);
	COLOR = vec4(outc, 1.0);
}