shader_type spatial;

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform vec4 base_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 flash_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform float flash_emission_strength : hint_range(0.0, 1.0) = 5;

void fragment() {
	vec4 tex = texture(albedo_texture, UV) * base_color;
	ALBEDO = mix(tex.rgb, flash_color.rgb, flash_amount);
	EMISSION = flash_color.rgb * flash_amount *flash_emission_strength;
}
