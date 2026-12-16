shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;

void fragment() {
	float d = length(UV * 2.0 - 1.0);
	ALBEDO = vec3(0.008, 0.012, 0.042);
	ALPHA = 0.49 * (1.0 - smoothstep(0.12, 1.0, d));
}
