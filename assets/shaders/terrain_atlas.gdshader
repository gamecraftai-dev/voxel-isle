shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;
// Terrain block shader (GDD 11.4): one shared 4x4 atlas. Vertex COLOR.rgb is a tint, COLOR.a holds the tile index / 15.
// UV is in block units, so a merged quad repeats the tile once per block.

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;

varying vec2 v_uv;

void vertex() {
	v_uv = UV;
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
	ALBEDO = t.rgb * COLOR.rgb;
	ROUGHNESS = 1.0;
}
