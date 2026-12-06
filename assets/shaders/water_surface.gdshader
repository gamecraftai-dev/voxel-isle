shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// Sea look (cheap, no true reflection): wave normals from a few sines, sky colour reflected by the normal, sun glints on the
// ripples. No texture and no depth read, so it costs one cheap fragment pass.
uniform vec3 deep_color : source_color = vec3(0.04, 0.38, 0.62);
uniform vec3 shallow_color : source_color = vec3(0.10, 0.62, 0.74);
uniform vec3 horizon_color : source_color = vec3(0.66, 0.82, 0.95);
uniform vec3 zenith_color : source_color = vec3(0.32, 0.58, 0.92);
uniform vec3 sun_color : source_color = vec3(1.0, 0.96, 0.85);
uniform vec3 sun_dir = vec3(0.372, 0.669, 0.643); // towards the sun, matches the scene light

varying vec3 v_world;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec2 wave_slope(vec2 p, float t) {
	vec2 g = vec2(0.0);
	g += vec2(0.55, 0.30) * cos(dot(p, vec2(0.55, 0.30)) * 2.0 + t * 1.3) * 0.060;
	g += vec2(-0.35, 0.60) * cos(dot(p, vec2(-0.35, 0.60)) * 3.1 - t * 1.1) * 0.045;
	g += vec2(0.80, -0.55) * cos(dot(p, vec2(0.80, -0.55)) * 5.3 + t * 1.9) * 0.028;
	g += vec2(-0.20, -0.95) * cos(dot(p, vec2(-0.20, -0.95)) * 9.0 - t * 2.3) * 0.016;
	return g;
}

void fragment() {
	vec2 p = v_world.xz;
	float dist = length(v_world - CAMERA_POSITION_WORLD);
	vec2 s = wave_slope(p, TIME) * (1.0 / (1.0 + dist * 0.012)); // ripples calm down with distance (no shimmer far away)
	vec3 n = normalize(vec3(-s.x * 3.0, 1.0, -s.y * 3.0));
	vec3 v = normalize(CAMERA_POSITION_WORLD - v_world);
	float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 4.0);
	vec3 r = reflect(-v, n);
	vec3 sky = mix(horizon_color, zenith_color, clamp(r.y * 1.6, 0.0, 1.0));
	vec3 body = mix(shallow_color, deep_color, clamp(dist * 0.02, 0.0, 1.0));
	vec3 col = mix(body, sky, clamp(fres * 0.95 + 0.06, 0.0, 1.0));
	float spec = pow(clamp(dot(r, normalize(sun_dir)), 0.0, 1.0), 220.0);
	col += sun_color * spec * 1.4;
	float tw = sin(dot(p, vec2(1.9, 1.3)) + TIME * 2.5) * sin(dot(p, vec2(-1.2, 2.3)) - TIME * 2.1); // twinkle: sparkles flash on the glitter path
	col += sun_color * pow(clamp(dot(r, normalize(sun_dir)), 0.0, 1.0), 40.0) * smoothstep(0.55, 0.95, tw) * 1.2 / (1.0 + dist * 0.06);
	ALBEDO = col;
	ALPHA = clamp(0.70 + fres * 0.25 + spec * 0.3, 0.0, 0.94);
}
