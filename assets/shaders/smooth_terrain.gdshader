shader_type spatial;
render_mode cull_back, diffuse_lambert;
// Smooth terrain (CR-10 draft): colour from height and slope, no textures. Sand near the sea, grass, rock on steep faces, snow high up.

uniform vec2 volcanoes[11];
uniform float volcano_r = 240.0;
varying vec3 v_w;
varying vec3 v_n;
varying float v_vr; // distance to the nearest volcano in radii, computed per vertex (not per pixel)

float h21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float vr0 = 9.0;
	for (int i = 0; i < 11; i++) {
		vr0 = min(vr0, length(v_w.xz - volcanoes[i]) / volcano_r);
	}
	v_vr = vr0;
	v_n = NORMAL;
}

void fragment() {
	float slope = 1.0 - clamp(v_n.y, 0.0, 1.0);
	float big = vn(v_w.xz * 0.045);
	float mid = vn(v_w.xz * 0.35);
	float fine = vn(v_w.xz * 2.2);
	vec3 grass_a = vec3(0.26, 0.52, 0.17);
	vec3 grass_b = vec3(0.42, 0.62, 0.20);
	vec3 grass = mix(grass_a, grass_b, big * 0.8 + mid * 0.2);
	vec3 sand = mix(vec3(0.80, 0.72, 0.50), vec3(0.88, 0.80, 0.58), mid);
	vec3 rock = mix(vec3(0.42, 0.40, 0.38), vec3(0.58, 0.54, 0.50), mid);
	vec3 dirt = vec3(0.40, 0.30, 0.20);
	vec3 col = grass;
	col = mix(col, dirt, smoothstep(0.55, 0.9, big) * 0.35 * (1.0 - smoothstep(0.1, 0.3, slope)));
	float beach = 1.0 - smoothstep(1.6, 3.4, v_w.y + (big - 0.5) * 2.0);
	col = mix(col, sand, beach);
	col = mix(col, rock, smoothstep(0.16, 0.34, slope));
	float br = length(v_w.xz);
	float ba = atan(v_w.z, v_w.x) + 0.35 * sin(br / 900.0) + 0.2 * sin(v_w.x / 1300.0 + v_w.z / 700.0);
	float bfade = smoothstep(1200.0, 2200.0, br);
	float bd = smoothstep(0.0, 1.0, clamp((0.7854 - abs(ba - 1.5708)) / 0.2, 0.0, 1.0)) * bfade;
	float bi = smoothstep(0.0, 1.0, clamp((0.7854 - abs(mod(ba + 1.5708 + 3.14159, 6.28318) - 3.14159)) / 0.2, 0.0, 1.0)) * bfade;
	vec3 dune = mix(vec3(0.78, 0.62, 0.36), vec3(0.68, 0.5, 0.28), mid);
	vec3 frost = mix(vec3(0.86, 0.9, 0.95), vec3(0.7, 0.78, 0.86), mid);
	col = mix(col, dune, bd * (1.0 - beach) * (1.0 - smoothstep(0.3, 0.5, slope)));
	col = mix(col, frost, bi * (1.0 - beach * 0.5) * (1.0 - smoothstep(0.45, 0.7, slope)));
	float snow = smoothstep(150.0, 175.0, v_w.y + (big - 0.5) * 20.0) * (1.0 - smoothstep(0.35, 0.6, slope));
	col = mix(col, vec3(0.95, 0.97, 1.0), snow);
	float near = 1.0 - smoothstep(12.0, 45.0, length(VERTEX));
	col *= 0.92 + 0.16 * fine * near + 0.08 * mid;
	col *= mix(0.55, 1.0, smoothstep(-6.0, 0.5, v_w.y)); // wet and dark under the waterline
	float wet = (1.0 - smoothstep(0.2, 1.6, v_w.y)) * smoothstep(-0.5, 0.0, v_w.y); // damp sand at the waterline
	float vr = v_vr;
	float ash = smoothstep(0.85, 0.45, vr);
	vec3 lava_rock = mix(vec3(0.16, 0.14, 0.13), vec3(0.26, 0.21, 0.18), mid);
	col = mix(col, lava_rock * (0.8 + 0.4 * fine), ash);
	float glow = smoothstep(0.12, 0.04, vr) * (0.5 + 0.5 * vn(v_w.xz * 0.6 + TIME * 0.3));
	EMISSION = vec3(1.0, 0.35, 0.05) * glow * smoothstep(0.12, 0.04, vr) * 1.6;
	ALBEDO = col;
	ROUGHNESS = mix(0.95, 0.3, max(wet, snow * 0.7));
	SPECULAR = mix(0.25, 0.7, max(wet, snow));
}
