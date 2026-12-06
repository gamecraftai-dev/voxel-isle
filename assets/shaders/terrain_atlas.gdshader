shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;
// Terrain block shader (GDD 11.4): one shared 4x4 atlas. Vertex COLOR.rgb is a tint, COLOR.a holds the tile index / 15.
// UV is in block units, so a merged quad repeats the tile once per block.

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;

varying vec2 v_uv;
varying vec3 v_w;
varying float v_up;

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	v_uv = UV;
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_up = NORMAL.y;
	// Gentle wind sway for leaf blocks (tile 8). Whole blocks move together, so the leaf cubes stay intact.
	if (floor(COLOR.a * 15.0 + 0.5) > 7.5 && floor(COLOR.a * 15.0 + 0.5) < 8.5) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		float ph = TIME * 1.3 + w.x * 0.35 + w.z * 0.27;
		VERTEX.x += sin(ph) * 0.07;
		VERTEX.z += cos(ph * 0.8) * 0.05;
		VERTEX.y += sin(ph * 1.7) * 0.02;
	}
}

void fragment() {
	float idx = floor(COLOR.a * 15.0 + 0.5);
	vec2 cell = vec2(mod(idx, 4.0), floor(idx / 4.0));
	vec2 f = clamp(fract(v_uv), 0.015, 0.985);
	vec2 auv = (cell + f) * 0.25;
	vec4 t = textureGrad(atlas, auv, dFdx(v_uv) * 0.25, dFdy(v_uv) * 0.25);
	vec3 col = t.rgb * COLOR.rgb;
	// Wildflowers: a few grass blocks (tile 0, top faces) carry a small coloured bloom.
	if (idx < 0.5 && v_up > 0.5) {
		vec2 bc = floor(v_w.xz + 0.001);
		vec2 lp = fract(v_w.xz + 0.001);
		float r = h21(bc);
		if (r < 0.26) {
			vec2 c = vec2(0.28 + 0.44 * h21(bc + 7.0), 0.28 + 0.44 * h21(bc + 13.0));
			float d = length(lp - c);
			float k = h21(bc + 3.0);
			vec3 petal = k < 0.25 ? vec3(0.95, 0.15, 0.15) : (k < 0.5 ? vec3(1.0, 0.85, 0.15) : (k < 0.75 ? vec3(0.95, 0.95, 0.98) : vec3(0.65, 0.3, 0.9)));
			col = mix(col, petal, step(d, 0.10));
			col = mix(col, vec3(1.0, 0.8, 0.1), step(d, 0.035));
		}
	}
	// Near-camera detail (cheap ALU, no extra texture): fine grass speckle on grass tops, soft darkening at block edges.
	float near = 1.0 - smoothstep(10.0, 34.0, length(VERTEX));
	if (near > 0.0) {
		if (idx < 0.5 && v_up > 0.5) {
			vec2 q = floor(v_w.xz * 9.0);
			float b = h21(q);
			float tuft = h21(floor(v_w.xz * 3.0) + 5.0);
			col *= 1.0 + near * ((b - 0.5) * 0.22 + (tuft - 0.5) * 0.12);
		}
		vec2 fe = fract(v_uv);
		float e = min(min(fe.x, 1.0 - fe.x), min(fe.y, 1.0 - fe.y));
		col *= mix(1.0 - 0.10 * near, 1.0, smoothstep(0.0, 0.07, e));
	}
	// Leaf blocks: per-block brightness and hue variation so forests read as layered foliage.
	if (idx > 7.5 && idx < 8.5) {
		float lv = h21(floor(v_w.xyz * 0.999 + 0.001).xz + floor(v_w.y) * 1.7);
		col *= vec3(0.85 + lv * 0.3, 0.9 + lv * 0.2, 0.8 + lv * 0.15);
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
}
