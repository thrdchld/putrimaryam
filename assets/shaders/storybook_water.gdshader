shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded;

uniform vec4 shallow_color : source_color = vec4(0.24, 0.80, 0.90, 1.0);
uniform vec4 deep_color : source_color = vec4(0.10, 0.50, 0.74, 1.0);
uniform vec4 foam_color : source_color = vec4(0.94, 0.99, 1.0, 1.0);
uniform float wave_speed : hint_range(0.1, 3.0) = 0.75;
uniform float wave_scale : hint_range(0.1, 2.0) = 0.42;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	v += 0.55 * vnoise(p);
	v += 0.30 * vnoise(p * 2.03 + vec2(1.7, 9.2));
	v += 0.15 * vnoise(p * 4.11 + vec2(8.3, 2.8));
	return v;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(wp.x * 0.45 + wp.z * 0.28 + TIME * wave_speed * 1.4) * 0.030;
	VERTEX.y += w;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME * wave_speed;

	// Directional flowing river coordinates (stretched smoothly along X/Z flow, ZERO polka dots!)
	vec2 flow_uv = vec2(world_pos.x * 0.28 + t * 0.36, world_pos.z * 0.52) * wave_scale * 2.2;
	vec2 warp = vec2(fbm(flow_uv * 0.9 + vec2(t * 0.18, 0.0)), fbm(flow_uv * 0.9 + vec2(5.2, -t * 0.14)));

	// Layered organic current bands
	float n_main = fbm(flow_uv + warp * 1.35);
	float n_streak = fbm(vec2(flow_uv.x * 0.55 + t * 0.25, flow_uv.y * 2.1) + warp * 0.95);

	// Soft stylized depth gradient (shallower turquoise near riverbanks, deeper cerulean in center)
	float bank_shallow = smoothstep(3.5, 11.5, abs(world_pos.x));
	float color_band = smoothstep(0.32, 0.68, n_main + bank_shallow * 0.26);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, color_band);

	// Crisp flowing white current ribbons (Wind Waker / diorama style, NO polka dots!)
	float ribbon_mask = smoothstep(0.68, 0.78, n_streak) * (1.0 - smoothstep(0.79, 0.87, n_streak));
	float gentle_foam = smoothstep(0.73, 0.84, n_main);
	col = mix(col, foam_color.rgb, clamp(ribbon_mask * 0.68 + gentle_foam * 0.24, 0.0, 0.72));

	// Organic undulating shoreline foam along riverbanks
	float shore_n = vnoise(vec2(world_pos.z * 0.85, t * 0.45));
	float edge_foam = smoothstep(6.2, 8.6, abs(world_pos.x) + shore_n * 1.35);
	col = mix(col, foam_color.rgb, clamp(edge_foam * 0.42, 0.0, 0.46));

	ALBEDO = col;
	ALPHA = 0.96;
}
