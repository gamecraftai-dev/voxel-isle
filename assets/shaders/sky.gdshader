shader_type sky;
// Cheap daytime sky: blue gradient, a visible sun disc with glow, and soft drifting clouds (value-noise fbm on a plane).
uniform vec3 top_color : source_color = vec3(0.16, 0.42, 0.85);
uniform vec3 horizon_color : source_color = vec3(0.66, 0.82, 0.96);
uniform vec3 cloud_color : source_color = vec3(1.0, 1.0, 1.0);

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void sky() {
	vec3 d = normalize(EYEDIR);
	float h = clamp(d.y, 0.0, 1.0);
	vec3 col = mix(horizon_color, top_color, pow(h, 0.5));
	if (d.y < 0.0) {
		col = horizon_color * 0.9;
	}
	float sun = max(dot(d, normalize(LIGHT0_DIRECTION)), 0.0);
	col += vec3(1.0, 0.92, 0.75) * pow(sun, 8.0) * 0.25;
	col = mix(col, vec3(1.0, 0.97, 0.88), smoothstep(0.9993, 0.9996, sun));
	if (d.y > 0.04) {
		vec2 uv = d.xz / (d.y + 0.15) * 1.3 + vec2(TIME * 0.01, TIME * 0.004);
		float n = vnoise(uv) * 0.65 + vnoise(uv * 2.3) * 0.35;
		float cover = smoothstep(0.40, 0.62, n) * smoothstep(0.02, 0.25, d.y);
		col = mix(col, cloud_color * (0.80 + 0.2 * smoothstep(0.45, 0.75, n)), cover * 0.9);
	}
	COLOR = col;
}
