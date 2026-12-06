shader_type spatial;
render_mode cull_back, diffuse_lambert;
// Natural low-poly trees (CR-10 draft). Vertex colour is the albedo. Crowns sway with height; trunks stay put.

varying float v_sway;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float s = COLOR.a; // 0 on trunks, 1 in crowns
	float ph = TIME * 1.4 + w.x * 0.37 + w.z * 0.29;
	VERTEX.x += sin(ph) * 0.06 * s * smoothstep(1.5, 6.0, VERTEX.y);
	VERTEX.z += cos(ph * 0.8) * 0.045 * s * smoothstep(1.5, 6.0, VERTEX.y);
}

void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.55 + 0.4 * (1.0 - COLOR.a);
	SPECULAR = 0.35;
	RIM = 0.5 * COLOR.a;
	RIM_TINT = 0.6;
}
