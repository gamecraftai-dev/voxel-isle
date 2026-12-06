shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
// Grass tufts (CR-10 draft). Vertex colour is albedo, alpha is blade height fraction. Wind bends the tips; tufts fade out by distance.

uniform vec3 player_pos = vec3(0.0, -1000.0, 0.0);
varying float v_fade;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float ph = TIME * 1.8 + w.x * 0.45 + w.z * 0.38;
	float k = COLOR.a * COLOR.a;
	VERTEX.x += sin(ph) * 0.07 * k;
	VERTEX.z += cos(ph * 0.9) * 0.05 * k;
	vec2 dp = w.xz - player_pos.xz; // trample: tips bend away from the player and flatten
	float pr = length(dp);
	float push = smoothstep(1.3, 0.0, pr) * k * step(abs(w.y - player_pos.y), 1.8);
	VERTEX.xz += (pr > 0.001 ? dp / pr : vec2(0.0)) * push * 0.5;
	VERTEX.y -= push * 0.25 * COLOR.a;
	float d = length((VIEW_MATRIX * vec4(w, 1.0)).xyz);
	v_fade = 1.0 - smoothstep(25.0, 38.0, d);
	VERTEX.y *= v_fade;
	NORMAL = vec3(0.0, 1.0, 0.0);
}

void fragment() {
	ALBEDO = COLOR.rgb * 1.25;
	ROUGHNESS = 1.0;
}
