shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled;

uniform sampler2D lightning_tex : source_color, repeat_disable;
uniform sampler2D noise_tex : repeat_enable;

// ---------- Size ----------
uniform float bolt_width : hint_range(0.1, 5.0) = 1.0;             // width of the mesh
uniform float thickness : hint_range(0.0, 0.15) = 0.02;            // grows the bright part

// ---------- Colors ----------
uniform vec3 bolt_color : source_color = vec3(0.35, 0.6, 1.0);     // outer glow
uniform vec3 core_color : source_color = vec3(1.0);                // center
uniform float core_size : hint_range(0.0, 1.0) = 0.4;              // higher = more white
uniform float intensity : hint_range(0.0, 10.0) = 3.0;
uniform float black_cutoff : hint_range(0.0, 0.9) = 0.15;          // hides dark background

// ---------- Movement ----------
uniform float jitter : hint_range(0.0, 0.3) = 0.08;                // wiggle amount
uniform float flicker_speed = 20.0;
uniform float flicker_amount : hint_range(0.0, 1.0) = 0.5;

varying flat float age;    // 0 = just born, 1 = about to die
varying flat float seed;   // different for every bolt

void vertex() {
	age = clamp(INSTANCE_CUSTOM.y / max(INSTANCE_CUSTOM.w, 0.001), 0.0, 1.0);
	seed = fract(float(INSTANCE_ID) * 0.6180339);

	VERTEX.x *= bolt_width;

	// face the camera, stay upright, keep the particle's scale
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	vec3 front = normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0)));
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(right * length(MODEL_MATRIX[0].xyz), 0.0),
		vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(front * length(MODEL_MATRIX[2].xyz), 0.0),
		MODEL_MATRIX[3]);
}

void fragment() {
	float frame = floor(TIME * flicker_speed) + seed * 100.0;

	// mirror half of the bolts so they look less alike
	vec2 uv = UV;
	if (seed > 0.5) {
		uv.x = 1.0 - uv.x;
	}

	float noise = texture(noise_tex, uv + vec2(0.37, 0.61) * frame).r - 0.5;
	uv.x += noise * jitter * sin(UV.y * PI);

	// look left and right, keep the brightest sample
	float shape = 0.0;
	for (int i = -3; i <= 3; i++) {
		vec2 offset = vec2(float(i) / 3.0 * thickness, 0.0);
		vec4 tex = texture(lightning_tex, uv + offset);
		shape = max(shape, max(tex.r, max(tex.g, tex.b)) * tex.a);
	}
	shape = smoothstep(black_cutoff, 1.0, shape);

	float random = fract(sin(frame * 12.9898) * 43758.5453);
	float flicker = 1.0 - flicker_amount * random;

	float reveal = step(UV.y, age / 0.2);              // strikes in the first 20%
	float fade = 1.0 - smoothstep(0.5, 1.0, age);      // fades in the last half

	// colored glow with an adjustable center
	float core_start = 1.0 - core_size;
	float core = smoothstep(core_start, core_start + 0.2, shape);

	ALBEDO = mix(bolt_color, core_color, core) * intensity;
	ALPHA = shape * flicker * reveal * fade;
}
