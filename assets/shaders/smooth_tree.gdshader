shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
// Natural trees (CR-10 draft). Vertex colour is the albedo, its alpha is sway weight. UV (-1,-1) = solid face with bark detail; UV 0..1 = leaf card with a procedural leaf-cluster alpha cut (no texture file).

varying float v_sway;
varying vec3 v_local;
varying vec2 v_uv;

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float s = COLOR.a;
	float ph = TIME * 1.4 + w.x * 0.37 + w.z * 0.29;
	float tall = smoothstep(1.5, 6.0, VERTEX.y);
	VERTEX.x += sin(ph + VERTEX.y * 0.8) * 0.06 * s * tall;
	VERTEX.z += cos(ph * 0.8 + VERTEX.x * 0.6) * 0.045 * s * tall;
	v_local = VERTEX;
	v_uv = UV;
}

// Leaf cluster: a grid of small tilted ellipses, 1 inside a leaf.
float leaves(vec2 uv) {
	vec2 p = uv * 4.5;
	vec2 id = floor(p);
	float a = 0.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 c = id + vec2(float(i), float(j));
			vec2 off = vec2(h21(c), h21(c + 7.3));
			vec2 d = p - (c + 0.2 + off * 0.6);
			float ang = h21(c + 3.1) * 6.2832;
			vec2 r = vec2(cos(ang) * d.x + sin(ang) * d.y, -sin(ang) * d.x + cos(ang) * d.y);
			a = max(a, 1.0 - smoothstep(0.85, 1.0, length(r * vec2(0.95, 2.6))));
		}
	}
	return a;
}

void fragment() {
	vec3 col = COLOR.rgb;
	if (v_uv.x >= 0.0) {
		float lf = leaves(v_uv);
		float edge = length(v_uv - 0.5) * 2.0;
		if (lf < 0.5 || edge > 1.0) {
			discard;
		}
		col *= 0.85 + 0.3 * h21(floor(v_uv * 4.5));
		ROUGHNESS = 0.5;
		SPECULAR = 0.4;
		RIM = 0.4;
		RIM_TINT = 0.6;
	} else if (v_uv.x < -1.5) {
		float m = h21(floor(v_local.xz * 3.0 + v_local.y * 2.0));
		col *= 0.85 + 0.3 * m;
		ROUGHNESS = 0.9;
		SPECULAR = 0.2;
	} else {
		float ang = atan(v_local.x, v_local.z);
		float n = h21(vec2(floor(ang * 5.0), floor(v_local.y * 4.0)));
		float groove = 0.8 + 0.3 * sin(ang * 14.0 + v_local.y * 1.5);
		col *= (0.8 + 0.3 * n) * groove;
		ROUGHNESS = 0.95;
		SPECULAR = 0.15;
	}
	ALBEDO = col;
}
