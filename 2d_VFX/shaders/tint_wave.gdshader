shader_type canvas_item;

uniform vec4 tint_color: source_color = vec4(1.0, 0.75, 0.2, 1.0);
uniform float pulse_speed: hint_range(0.0, 10.0) = 3.0;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float wave = 0.5 + 0.5 * sin(TIME + pulse_speed);
	vec3 mixed_rgb = mix(tex.rgb, tint_color.rgb, wave * 0.5);
	COLOR = vec4(mixed_rgb, tex.a);
}
