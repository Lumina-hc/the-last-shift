shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 tint = vec4(1.0, 1.0, 1.0, 1.0);
uniform float scale = 0.5;
uniform float rough_base = 0.8;
uniform float metallic_base = 0.0;
uniform float tex_strength = 1.0;
uniform int mode = 0;
uniform float tile_size = 1.0;
uniform float grout_w = 0.03;
uniform float grime_amount = 0.5;
uniform float emission_boost = 0.0;

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec3 n = normalize(wnrm);
	vec3 bw = pow(abs(n), vec3(3.0));
	bw /= (bw.x + bw.y + bw.z);
	vec2 ux = wpos.zy * scale;
	vec2 uy = wpos.xz * scale;
	vec2 uz = wpos.xy * scale;
	float tx = texture(tex, ux).r;
	float ty = texture(tex, uy).r;
	float tz = texture(tex, uz).r;
	float t = tx * bw.x + ty * bw.y + tz * bw.z;
	float fine_v = texture(tex, wpos.xy * scale * 0.21 + wpos.zz * 0.013).r;
	float modv = 1.0;

	if (mode == 1) {
		float horiz = abs(n.x) > 0.5 ? wpos.z : wpos.x;
		float sx = texture(tex, vec2(horiz * scale * 1.7, wpos.y * scale * 0.22)).r;
		float sy = texture(tex, vec2(horiz * scale * 5.3 + 0.37, wpos.y * scale * 0.5)).r;
		float drip = smoothstep(0.52, 0.86, sx * 0.65 + sy * 0.35);
		t = t * (1.0 - grime_amount * 0.28 * drip);
		float lowdirt = smoothstep(1.35, 0.05, wpos.y);
		modv *= 1.0 - grime_amount * 0.22 * lowdirt * (0.6 + 0.4 * sy);
		float ceiling_dirt = smoothstep(2.55, 3.2, wpos.y);
		modv *= 1.0 - grime_amount * 0.14 * ceiling_dirt;
	} else if (mode == 2) {
		vec2 uv = wpos.xz / tile_size;
		vec2 cell = fract(uv);
		vec2 id = floor(uv);
		float e = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
		float g = smoothstep(0.0, grout_w, e);
		float tile_r = h21(id);
		float dirt_n = texture(tex, wpos.xz * 0.19).r;
		float dirt_m = texture(tex, wpos.xz * 0.71 + 0.21).r;
		float grime = smoothstep(0.42, 0.92, dirt_n * 0.6 + dirt_m * 0.4 + (1.0 - e) * 0.25);
		float near_grout = 1.0 - smoothstep(0.0, 0.12, e);
		float t2 = ty * 0.7 + texture(tex, wpos.xz * scale * 2.3).r * 0.3;
		t = t2;
		modv *= mix(0.30, 1.0, g);
		modv *= 0.92 + tile_r * 0.14;
		modv *= 1.0 - grime * grime_amount * 0.42;
		modv *= 1.0 - near_grout * grime_amount * 0.25;
		rough_base = mix(0.62, 0.26, g);
		rough_base = mix(rough_base, 0.62, grime * grime_amount);
	} else if (mode == 3) {
		vec2 uv = wpos.xz / tile_size;
		vec2 cell = fract(uv);
		vec2 id = floor(uv);
		float e = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
		float g = smoothstep(0.0, grout_w, e);
		float dirt_n = texture(tex, wpos.xz * 0.13 + 0.4).r;
		float dirt_m = texture(tex, wpos.xz * 0.47 + 0.1).r;
		float ring = abs(dirt_n - 0.5) * 2.0;
		float stain = smoothstep(0.55, 0.95, dirt_m * 0.7 + (1.0 - ring) * 0.3);
		modv *= mix(0.34, 1.0, g);
		modv *= 0.94 + h21(id) * 0.1;
		modv *= 1.0 - stain * grime_amount * 0.38;
	} else {
		modv *= 1.0 - grime_amount * 0.30 * smoothstep(0.55, 0.95, fine_v);
	}

	float tv = mix(1.0, t * 1.08, tex_strength);
	vec3 base = tint.rgb * tv * modv;
	ALBEDO = base;
	ROUGHNESS = clamp(rough_base + (1.0 - t) * 0.22 + (1.0 - modv) * 0.3, 0.04, 1.0);
	METALLIC = metallic_base;
	SPECULAR = 0.38;
	if (emission_boost > 0.0) {
		EMISSION = base * emission_boost;
	}
}