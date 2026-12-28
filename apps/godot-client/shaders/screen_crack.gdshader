shader_type spatial;
// The player's own screen breaks: cracks run out from the point where something has struck it.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float k = 0.0; uniform float fade = 0.0;
void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0, 1.0) * 2.0; float r = length(p), a = atan(p.y, p.x), c = 0.0, sh = 0.0;
	for (int i = 0; i < 2; i++) { float n = i == 0 ? 11.0 : 7.0, w = TAU / n, b = a + float(i) * 0.31 + (texture(noise, vec2(r * 0.55, float(i) * 0.4)).r - 0.5) * 0.20, id = floor(b / w), q = (b / w - id - 0.5) * w + (fract(sin(id * 91.7 + float(i)) * 437.5) - 0.5) * w * 0.55, len = k * (0.55 + 0.85 * fract(sin(id * 57.3 + float(i) * 3.0) * 911.3)); float d = abs(q) * r; c = max(c, smoothstep(0.0085 * (1.25 - r / max(len, 0.01)), 0.0, d) * step(r, len)); sh = max(sh, smoothstep(0.022, 0.0, d - 0.004) * step(0.0, q) * step(r, len) * 0.5); }
	for (int i = 0; i < 4; i++) { float R = (0.10 + 0.13 * float(i) + 0.03 * float(i * i)) , n2 = 9.0, s = a * n2 / TAU, e = R * (1.0 + 0.10 * (abs(fract(s) - 0.5) - 0.25)) + (texture(noise, vec2(floor(s) * 0.13, R)).g - 0.5) * 0.06; float d = abs(r - e); c = max(c, smoothstep(0.0045, 0.0, d) * step(R, k * 0.62) * step(0.35, fract(sin(floor(s) * 12.7 + float(i) * 5.1) * 43.7))); }
	float dust = smoothstep(0.13, 0.0, r) * k * (0.5 + 0.6 * texture(noise, p * 3.0).g); ALBEDO = mix(vec3(0.02, 0.03, 0.05), vec3(0.94, 0.98, 1.0), clamp(c + dust, 0.0, 1.0)); ALPHA = clamp(c * 0.92 + sh * 0.4 + dust * 0.7, 0.0, 1.0) * (1.0 - fade) * step(0.001, k);
}
