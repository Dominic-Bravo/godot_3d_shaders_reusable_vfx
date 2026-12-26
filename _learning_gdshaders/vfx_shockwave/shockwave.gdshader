shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;

uniform vec3 ring_color : source_color = vec3(0.8, 0.95, 1.0);
uniform float progress : hint_range(0.0, 1.0) = 0.5;               // 0 = start, 1 = gone
uniform float thickness : hint_range(0.01, 0.5) = 0.15;
uniform float color_strength : hint_range(0.0, 1.0) = 0.6;
uniform float distortion : hint_range(0.0, 0.1) = 0.02;
uniform sampler2D screen_texture : hint_screen_texture, filter_linear;

void fragment() {
	vec2 from_center = UV - 0.5;
	float dist = length(from_center) * 2.0;                        // 0 center, 1 edge
	float radius = progress * (1.0 - thickness);                   // stays inside the plane

	// ring shape that fades as it grows
	float ring = 1.0 - smoothstep(0.0, thickness, abs(dist - radius));
	ring *= 1.0 - progress;

	// bend what's behind the ring
	vec2 direction = from_center / max(length(from_center), 0.001);
	vec3 background = texture(screen_texture, SCREEN_UV + direction * ring * distortion).rgb;

	ALBEDO = mix(background, ring_color, ring * color_strength);
	ALPHA = clamp(ring * 2.0, 0.0, 1.0);
}
