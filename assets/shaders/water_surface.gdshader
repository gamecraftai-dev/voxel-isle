shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
// Sea look (cheap, not a true reflection): sky colour mixes in at grazing angles and the sun leaves moving glints.
uniform vec3 deep_color : source_color = vec3(0.05, 0.42, 0.66);
uniform vec3 sky_color : source_color = vec3(0.62, 0.80, 0.95);
uniform vec3 sun_color : source_color = vec3(1.0, 0.96, 0.85);

varying vec3 v_world;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float fres = pow(1.0 - clamp(abs(dot(normalize(NORMAL), normalize(VIEW))), 0.0, 1.0), 3.0);
	vec3 col = mix(deep_color, sky_color, clamp(fres * 0.9 + 0.08, 0.0, 1.0));
	float w = sin(v_world.x * 1.7 + TIME * 1.4) * sin(v_world.z * 1.3 - TIME * 1.1) + sin((v_world.x * 0.7 - v_world.z * 1.1) * 1.3 + TIME * 0.8) * sin(v_world.x * 0.37 + v_world.z * 0.53 + TIME * 0.5);
	float glint = pow(clamp(w * 0.5 + 0.5, 0.0, 1.0), 40.0) * (0.15 + fres);
	col += sun_color * glint * 0.45;
	ALBEDO = col;
	ALPHA = clamp(0.62 + fres * 0.3 + glint * 0.2, 0.0, 0.92);
}
