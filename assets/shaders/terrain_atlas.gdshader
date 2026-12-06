shader_type spatial;
render_mode cull_back, diffuse_lambert, specular_disabled;
// Terrain block shader (GDD 11.4): one shared 4x4 atlas. Vertex COLOR.rgb is a tint, COLOR.a holds the tile index / 15.
// UV is in block units, so a merged quad repeats the tile once per block.

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;

varying vec2 v_uv;

void vertex() {
	v_uv = UV;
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
