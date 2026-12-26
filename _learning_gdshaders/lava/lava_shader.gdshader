shader_type spatial;

// Set Mesh to New PlaneMesh, Size 20 x 20, Subdivide Width and Depth 80.

// ---------- Colors ----------
uniform vec3 crust_color : source_color = vec3(0.08, 0.04, 0.03);  // cooled rock
uniform vec3 hot_color : source_color = vec3(0.9, 0.15, 0.0);      // red-orange
uniform vec3 core_color : source_color = vec3(1.0, 0.75, 0.1);     // hottest yellow
uniform float glow_strength : hint_range(0.0, 8.0) = 2.5;

// ---------- Noise ----------
uniform sampler2D noise_tex : repeat_enable;

// ---------- Waves ----------
uniform float wave_height : hint_range(0.0, 2.0) = 0.3;
uniform float wave_scale = 0.08;                                   // higher = smaller waves
uniform float wave_speed = 0.01;                                   // lava is slow

// ---------- Surface flow ----------
uniform float lava_scale = 0.15;                                   // higher = smaller patches
uniform float flow_speed = 0.02;
uniform float crust_amount : hint_range(0.0, 1.0) = 0.5;           // higher = less crust

// ---------- Edge glow ----------
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform float edge_width : hint_range(0.01, 2.0) = 0.3;

varying vec2 world_pos;

float get_height(vec2 pos, float time) {
	return texture(noise_tex, pos * wave_scale + time * wave_speed).r - 0.5;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float step_size = 0.25;

	float height = get_height(world_pos, TIME);
	float height_x = get_height(world_pos + vec2(step_size, 0.0), TIME);
	float height_z = get_height(world_pos + vec2(0.0, step_size), TIME);

	VERTEX.y += height * wave_height;

	float slope_x = (height_x - height) / step_size * wave_height;
	float slope_z = (height_z - height) / step_size * wave_height;
	NORMAL = normalize(vec3(-slope_x, 1.0, -slope_z));
}

void fragment() {
	// two slow noise layers
	vec2 uv = world_pos * lava_scale;
	float noise_a = texture(noise_tex, uv + TIME * flow_speed * vec2(1.0, 0.5)).r;
	float noise_b = texture(noise_tex, uv * 1.7 - TIME * flow_speed * vec2(0.5, 1.0)).r;
	float noise = (noise_a + noise_b) * 0.5;

	// 0 = hot, 1 = crust
	float crust = smoothstep(crust_amount - 0.08, crust_amount + 0.08, noise);
	vec3 lava = mix(core_color, hot_color, smoothstep(crust_amount - 0.25, crust_amount, noise));

	ALBEDO = crust_color * crust;
	EMISSION = lava * (1.0 - crust) * glow_strength;
	ROUGHNESS = 0.9;

	// glow where rocks touch the lava
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	behind.xyz /= behind.w;
	float edge = 1.0 - smoothstep(0.0, edge_width, VERTEX.z - behind.z);

	ALBEDO = mix(ALBEDO, vec3(0.0), edge);
	EMISSION = mix(EMISSION, core_color * glow_strength, edge);

	ALPHA = 1.0;    // still solid, but needed so the depth check works
}
