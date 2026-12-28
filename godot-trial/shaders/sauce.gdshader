shader_type spatial;
// The caramel in the pan: swirls, catches the light, then burns.
render_mode unshaded, shadows_disabled, fog_disabled, blend_mix, depth_draw_never;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float heat = 0.0; uniform float alpha = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x) + r * 3.0 - t * 1.6; vec2 q = vec2(cos(a), sin(a)) * r;
	float n = texture(noise, q * 0.45 + 0.5).g, m = texture(noise, q * 0.9 + n * 0.35 - t * 0.05).r, s = smoothstep(0.55, 0.75, m);
	vec3 c = mix(vec3(0.16, 0.035, 0.008), vec3(0.75, 0.24, 0.03), n) + vec3(1.0, 0.72, 0.35) * s * (0.25 + heat); c += vec3(1.0, 0.35, 0.05) * heat * (0.4 + 0.8 * n);
	ALBEDO = c; ALPHA = smoothstep(1.0, 0.95, r) * alpha;
}
