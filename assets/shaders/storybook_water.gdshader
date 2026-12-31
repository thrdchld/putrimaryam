shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded;

uniform vec4 shallow_color : source_color = vec4(0.24, 0.76, 0.92, 1.0);
uniform vec4 deep_color : source_color = vec4(0.11, 0.48, 0.74, 1.0);
uniform vec4 foam_color : source_color = vec4(0.90, 0.98, 1.0, 1.0);
uniform float wave_speed : hint_range(0.1, 3.0) = 0.85;
uniform float wave_scale : hint_range(0.1, 2.0) = 0.55;

varying vec3 world_pos;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(wp.x * 0.7 + TIME * wave_speed * 1.4) * 0.035 + cos(wp.z * 0.6 - TIME * wave_speed * 1.1) * 0.035;
	VERTEX.y += w;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz * wave_scale;
	float t = TIME * wave_speed;

	// Layered storybook ripple interference pattern
	float r1 = sin(p.x * 2.2 + t * 1.3 + sin(p.y * 1.5 - t * 0.8));
	float r2 = cos(p.y * 2.5 - t * 1.1 + cos(p.x * 1.7 + t * 0.9));
	float ripple = (r1 + r2) * 0.5;

	// Stylized depth & wave tint
	float band = smoothstep(-0.35, 0.45, ripple);
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, band);

	// Crisp animated foam crests & sunlight sparkles
	float foam_crest = smoothstep(0.68, 0.84, ripple);
	float sparkle = smoothstep(0.88, 0.97, sin(p.x * 5.8 + t * 2.1) * cos(p.y * 5.4 - t * 1.9));
	col = mix(col, foam_color.rgb, foam_crest * 0.34 + sparkle * 0.55);

	// Subtle shoreline brightening near riverbanks (|x| > 5.8)
	float edge_foam = smoothstep(5.4, 7.2, abs(world_pos.x)) * (0.45 + 0.35 * sin(world_pos.z * 1.8 + t * 2.0));
	col = mix(col, foam_color.rgb, clamp(edge_foam * 0.42, 0.0, 0.48));

	ALBEDO = col;
	ALPHA = 0.96;
}
