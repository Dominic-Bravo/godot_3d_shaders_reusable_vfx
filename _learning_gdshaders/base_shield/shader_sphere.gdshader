// ============================================================
// SHIELD BASE SHADER (Godot 4, 3D)
// Features: size + brightness pulse, fresnel edge glow,
//           scrolling noise, dissolve with a burning rim.
// Setup: set noise_tex to a NoiseTexture2D with a FastNoiseLite,
//        and turn Seamless on.
// ============================================================

shader_type spatial;                  // 3D shader
render_mode blend_add,                // add color onto what's behind (glow look)
			cull_disabled,            // draw both front and back faces
			unshaded;                 // ignore scene lights

// ---------- Colors ----------
uniform vec3 color_dark : source_color = vec3(0.05, 0.0, 0.2);   // where noise is low
uniform vec3 color_light : source_color = vec3(0.3, 0.8, 1.0);   // where noise is high
uniform vec3 edge_color : source_color = vec3(1.0, 0.4, 0.0);    // rim around holes

// ---------- Pulse ----------
uniform float pulse_speed : hint_range(0.0, 10.0) = 3.0;
uniform float pulse_amount : hint_range(0.0, 0.3) = 0.05;        // how much the size changes

// ---------- Fresnel ----------
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;        // higher = thinner edge glow

// ---------- Noise ----------
uniform sampler2D noise_tex : repeat_enable;
uniform float scale_a = 2.0;                                     // higher = smaller blobs
uniform float scale_b = 3.0;

// Fire	(0, 0.15)	(0.03, 0.08)
// Energy	(0, 0.1)	(0, -0.1)
// Calm	(0.02, 0.02)	(-0.02, 0.01)
uniform vec2 scroll_a = vec2(0, 0.1);                         // direction and speed
uniform vec2 scroll_b = vec2(0, -0.1);

// ---------- Dissolve ----------
uniform float dissolve : hint_range(0.0, 1.0) = 0.0;             // 0 = no holes
uniform float edge_width : hint_range(0.0, 0.2) = 0.05;          // rim thickness

// Passed from vertex() to fragment()
varying float pulse;

// Runs once per vertex: controls the SHAPE
void vertex() {
	pulse = sin(TIME * pulse_speed) * 0.5 + 0.5;   // remap -1..1 to 0..1
	VERTEX += NORMAL * pulse * pulse_amount;       // push surface outward
}

// Runs once per pixel: controls the LOOK
void fragment() {
	// Two moving noise layers, multiplied so the shapes keep changing
	float noise_a = texture(noise_tex, UV * scale_a + TIME * scroll_a).r;
	float noise_b = texture(noise_tex, UV * scale_b + TIME * scroll_b).r;
	float noise = noise_a * noise_b;

	// 1. Make the holes
	if (noise < dissolve) {
		discard;                                   // skip this pixel
	}

	// 2. Default look
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), fresnel_power);
	float t = smoothstep(0.05, 0.5, noise);        // boost contrast
	ALBEDO = mix(color_dark, color_light, t) * pulse;
	ALPHA = fresnel;                               // clear center, solid edges

	// 3. Override pixels next to a hole (must stay after step 2)
	if (dissolve > 0.0 && noise < dissolve + edge_width) {
		ALBEDO = edge_color;
		ALPHA = 1.0;
	}
}
