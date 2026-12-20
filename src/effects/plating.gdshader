shader_type spatial;
render_mode cull_back, specular_schlick_ggx;

uniform sampler2D plating : source_color, filter_linear_mipmap, repeat_enable;
varying vec3 pigment;
varying flat float finish;

void vertex() {
	pigment = COLOR.rgb;
	finish = UV2.x;
}

void fragment() {
	vec3 n = normalize(NORMAL);
	float grazing = 1.0 - clamp(dot(n, VIEW), 0.0, 1.0);
	float rim = grazing * grazing;
	vec3 reflection = reflect(-VIEW, n);
	// Faixas de luz refletidas pelo vidro e pelas bordas chanfradas.
	float strip = 1.0 - smoothstep(0.018, 0.12, abs(reflection.y + reflection.x * 0.44 - 0.32));
	vec3 cold = vec3(0.42, 0.79, 1.0);
	if (finish < 0.5) {
		vec3 texel = texture(plating, UV).rgb;
		float plate = dot(texel, vec3(0.21, 0.72, 0.07));
		float decal = smoothstep(0.12, 0.40, texel.r - texel.g);
		ALBEDO = mix(pigment * (0.045 + 1.22 * plate), texel, decal);
		METALLIC = mix(0.66, 0.22, plate);
		ROUGHNESS = 0.49 - 0.25 * plate;
		EMISSION = cold * (0.23 * rim + 0.045 * strip) * plate;
	} else if (finish < 1.5) {
		ALBEDO = pigment;
		METALLIC = 0.68;
		ROUGHNESS = 0.29;
		EMISSION = pigment * (0.19 + strip * 0.28) + cold * rim * 0.25;
	} else if (finish < 2.5) {
		ALBEDO = pigment * 0.055;
		METALLIC = 0.38;
		ROUGHNESS = 0.15;
		float skyline = smoothstep(0.04, 0.64, reflection.y);
		EMISSION = pigment * (0.09 + 0.61 * skyline + 0.8 * rim) + strip * vec3(0.80, 0.95, 1.0);
	} else {
		ALBEDO = pigment * 0.15;
		METALLIC = 0.0;
		ROUGHNESS = 0.46;
		EMISSION = pigment * (1.45 + 0.12 * sin(TIME * 5.0)) + vec3(0.09);
	}
}
