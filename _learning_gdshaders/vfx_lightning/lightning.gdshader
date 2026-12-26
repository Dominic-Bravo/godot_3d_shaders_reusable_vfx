shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, shadows_disabled;

uniform sampler2D lightning_tex : source_color, repeat_disable;
uniform sampler2D noise_tex : repeat_enable;

uniform vec3 bolt_color : source_color = vec3(0.35, 0.6, 1.0);
uniform float intensity : hint_range(0.0, 10.0) = 3.0;
uniform float black_cutoff : hint_range(0.0, 0.9) = 0.15;          // hides the dark background
uniform float jitter : hint_range(0.0, 0.3) = 0.08;                // how much it wiggles
uniform float flicker_speed = 20.0;                                // changes per second
uniform float flicker_amount : hint_range(0.0, 1.0) = 0.5;
uniform float reveal : hint_range(0.0, 1.0) = 1.0;                 // strike from top to bottom
uniform float fade : hint_range(0.0, 1.0) = 1.0;                   // fade out

void vertex() {
	// turn toward the camera, but stay upright
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0),
		vec4(0.0, 1.0, 0.0, 0.0),
		vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0),
		MODEL_MATRIX[3]);
}

void fragment() {
	// time in jumps, so it snaps instead of sliding
	float frame = floor(TIME * flicker_speed);

	// wiggle sideways, but keep the top and bottom in place
	float noise = texture(noise_tex, UV + vec2(0.37, 0.61) * frame).r - 0.5;
	vec2 uv = UV + vec2(noise * jitter * sin(UV.y * PI), 0.0);

	// brightness of the texture, with the dark parts cut away
	vec4 tex = texture(lightning_tex, uv);
	float shape = max(tex.r, max(tex.g, tex.b)) * tex.a;
	shape = smoothstep(black_cutoff, 1.0, shape);

	float random = fract(sin(frame * 12.9898) * 43758.5453);
	float flicker = 1.0 - flicker_amount * random;

	// colored glow with a white core
	ALBEDO = mix(bolt_color, vec3(1.0), smoothstep(0.6, 1.0, shape)) * intensity;
	ALPHA = shape * flicker * fade * step(UV.y, reveal);
}
