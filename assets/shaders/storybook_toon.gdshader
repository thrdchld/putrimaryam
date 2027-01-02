shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_toon, specular_toon;

uniform vec4 albedo_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform bool use_texture = false;
uniform vec4 shadow_tint : source_color = vec4(0.68, 0.62, 0.74, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.96, 0.86, 1.0);
uniform float rim_strength : hint_range(0.0, 1.5) = 0.42;
uniform float rim_power : hint_range(1.0, 6.0) = 2.6;
uniform float roughness_val : hint_range(0.05, 1.0) = 0.58;
uniform float metallic_val : hint_range(0.0, 1.0) = 0.0;
uniform vec4 emission_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform float emission_energy : hint_range(0.0, 4.0) = 0.0;

void fragment() {
	vec3 base_col = albedo_color.rgb;
	if (use_texture) {
		base_col *= texture(albedo_tex, UV).rgb;
	}
	ALBEDO = base_col;
	ROUGHNESS = roughness_val;
	METALLIC = metallic_val;

	float ndotv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, rim_power);
	vec3 rim = rim_color.rgb * fresnel * rim_strength;

	EMISSION = emission_color.rgb * emission_energy + rim;
}

void light() {
	float ndotl = dot(NORMAL, LIGHT);
	// Soft 2-band storybook cel ramp (warm shadows, crisp lit face)
	float band = smoothstep(-0.08, 0.22, ndotl * ATTENUATION);
	vec3 lit_col = mix(shadow_tint.rgb, vec3(1.0), band);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * lit_col * 0.90;

	// Crisp stylized specular glint for glossy trims/crowns/shoes
	vec3 half_vec = normalize(LIGHT + VIEW);
	float ndoth = max(dot(NORMAL, half_vec), 0.0);
	float spec_pow = mix(48.0, 8.0, roughness_val);
	float spec = smoothstep(0.62, 0.78, pow(ndoth, spec_pow)) * (1.0 - roughness_val) * 0.55;
	SPECULAR_LIGHT += LIGHT_COLOR * spec * ATTENUATION;
}
