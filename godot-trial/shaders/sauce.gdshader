shader_type spatial;
// The caramel in the pan: swirls, catches the light, then burns.
render_mode unshaded, shadows_disabled, fog_disabled, blend_mix, depth_draw_never;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float heat = 0.0; uniform float alpha = 1.0;
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p), a = atan(p.y, p.x) + r * 3.0 - t * 1.6; vec2 q = vec2(cos(a), sin(a)) * r;
	float n = texture(noise, q * 0.45 + 0.5).g, m = texture(noise, q * 0.9 + n * 0.35 - t * 0.05).r, s = smoothstep(0.55, 0.75, m);
	vec3 c = mix(vec3(0.10, 0.018, 0.004), vec3(0.62, 0.17, 0.02), n) + vec3(1.0, 0.70, 0.34) * s * (0.22 + heat * 0.35) + vec3(1.0, 0.30, 0.03) * heat * (0.10 + 0.75 * n * n); c *= 0.72 + 0.28 * smoothstep(1.0, 0.55, r);
	ALBEDO = c; ALPHA = smoothstep(1.0, 0.95, r) * alpha;
}
