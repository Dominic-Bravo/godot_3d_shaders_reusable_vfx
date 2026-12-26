shader_type spatial;

	//Mesh setup
//
	//Size: 100 x 100 to start
	//Subdivide Width and Depth: 200, which is one vertex every 0.5 m
	//Change the size on the PlaneMesh, not with the node's Scale, and don't rotate the node
	//Set the new ripple_scale to 0.4. If your material still shows 4.0, reset it with the arrow icon



// ---------- Colors ----------
uniform vec3 deep_color : source_color = vec3(0.0, 0.15, 0.35);    // wave troughs
uniform vec3 crest_color : source_color = vec3(0.3, 0.7, 0.8);     // wave tops
uniform vec3 sky_color : source_color = vec3(0.6, 0.8, 1.0);       // tint at low angles

// ---------- Transparency ----------
uniform float water_alpha : hint_range(0.0, 1.0) = 0.6;            // lower = clearer
uniform float fresnel_power : hint_range(0.5, 8.0) = 4.0;

// ---------- Big waves ----------
uniform sampler2D wave_noise : repeat_enable;
uniform float wave_height : hint_range(0.0, 2.0) = 0.6;
uniform float wave_scale = 0.08;                                   // higher = smaller waves
uniform float wave_speed = 0.03;

// ---------- Small ripples ----------
uniform sampler2D ripple_map : hint_normal, repeat_enable;
uniform float ripple_strength : hint_range(0.0, 2.0) = 0.5;
uniform float ripple_scale = 0.4;                                  // repeats per meter
uniform float ripple_speed = 0.05;

// ---------- Foam ----------
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 foam_color : source_color = vec3(1.0);
uniform float foam_width : hint_range(0.01, 2.0) = 0.3;            // in meters of depth

varying float height;                                              // below 0 trough, above 0 crest
varying vec2 world_pos;                                            // position in the world (x, z)

// random wave height at any point (TIME has to be passed in)
float get_height(vec2 pos, float time) {
	vec2 uv = pos * wave_scale;
	float a = texture(wave_noise, uv + time * wave_speed * vec2(1.0, 0.3)).r;
	float b = texture(wave_noise, uv * 1.7 - time * wave_speed * vec2(0.4, 1.0)).r;
	return a + b - 1.0;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float step_size = 0.2;

	height = get_height(world_pos, TIME);
	float height_x = get_height(world_pos + vec2(step_size, 0.0), TIME);
	float height_z = get_height(world_pos + vec2(0.0, step_size), TIME);

	VERTEX.y += height * wave_height;

	float slope_x = (height_x - height) / step_size * wave_height;
	float slope_z = (height_z - height) / step_size * wave_height;

	NORMAL = normalize(vec3(-slope_x, 1.0, -slope_z));
	TANGENT = normalize(vec3(1.0, slope_x, 0.0));
	BINORMAL = normalize(vec3(0.0, slope_z, 1.0));
}

void fragment() {
	// two ripple layers moving different ways
	vec2 uv = world_pos * ripple_scale;
	vec3 ripple_a = texture(ripple_map, uv + TIME * vec2(ripple_speed, ripple_speed)).rgb;
	vec3 ripple_b = texture(ripple_map, uv * 1.5 - TIME * vec2(ripple_speed, 0.0)).rgb;
	NORMAL_MAP = (ripple_a + ripple_b) * 0.5;
	NORMAL_MAP_DEPTH = ripple_strength;

	// color and transparency
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
	vec3 water = mix(deep_color, crest_color, clamp(height + 0.5, 0.0, 1.0));
	ALBEDO = mix(water, sky_color, fresnel);
	ALPHA = mix(water_alpha, 1.0, fresnel);

	// find the position of the scene behind this pixel
	float depth = texture(depth_texture, SCREEN_UV).r;
	vec4 behind = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, depth, 1.0);
	behind.xyz /= behind.w;

	// small gap = foam
	float gap = VERTEX.z - behind.z;
	float foam = 1.0 - smoothstep(0.0, foam_width, gap);
	ALBEDO = mix(ALBEDO, foam_color, foam);
	ALPHA = mix(ALPHA, 1.0, foam);

	ROUGHNESS = 0.1;                                               // shiny
}
