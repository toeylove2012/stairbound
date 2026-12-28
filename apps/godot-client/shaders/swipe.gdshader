shader_type spatial;
// The sweep of a blade: a crescent whose light runs along it, with a black edge so it reads on fire and on sun alike. INSTANCE_CUSTOM: start / 10, side, random, -.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform vec3 ink = vec3(1.0, 0.13, 0.06); varying float age; varying vec4 cu;
void vertex() { cu = INSTANCE_CUSTOM; age = t - cu.x * 10.0; if (age < 0.0 || age > 0.42) VERTEX *= 0.0; else VERTEX *= 0.86 + 0.30 * smoothstep(0.0, 0.3, age); }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; p.x *= cu.y; float r = length(p), a = (atan(p.y, p.x) + PI) / TAU, k = age / 0.42, head = smoothstep(0.0, 0.22, k) * 0.80 + 0.08, tail = smoothstep(0.10, 0.95, k) * 0.80 + 0.02;
	float al = smoothstep(tail, mix(tail, head, 0.7), a) * smoothstep(head + 0.01, head - 0.03, a), w = 0.30 * al * (1.0 - 0.7 * k), e = r - (0.92 - w); float grain = texture(noise, vec2(a * 0.7 + cu.z, r * 2.6)).r;
	float body = smoothstep(0.0, 0.03, e) * smoothstep(0.94, 0.915, r) * al, u = clamp(e / max(w, 0.01), 0.0, 1.0); body *= smoothstep(k * 1.3 - 0.35, k * 1.3, grain * 0.6 + u * 0.6);
	vec3 c = mix(vec3(0.02, 0.005, 0.01), ink, smoothstep(0.15, 0.55, u + (grain - 0.5) * 0.4)); c = mix(c, vec3(1.0, 0.95, 0.9), smoothstep(0.62, 0.9, u) * (1.0 - k * 0.8)); ALBEDO = c; ALPHA = body;
}
