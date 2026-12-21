shader_type spatial;

uniform vec4 base_color: source_color = vec4(0.2, 0.6, 1.0, 1.0);
uniform float roughness_val: hint_range(0.0, 1.0) = 0.35;
uniform float wave_height: hint_range(0.0, 1.0) = 0.15; 

void vertex() {
	// Called for every vertex the material is visible on.
	VERTEX.y += sin(VERTEX.x * 3.0 + TIME * 2.0) * wave_height;
}

void fragment() {
	// Called for every pixel the material is visible on.
	ALBEDO = base_color.rgb;
	ROUGHNESS = roughness_val;
	METALLIC = 0.1;
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
