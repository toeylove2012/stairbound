shader_type spatial;
// The way of the blade: white for a blink, then a red thread that waits. INSTANCE_CUSTOM: start / 10, number, random, -.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform float t = 0.0; uniform float wait = 1.0; uniform float flare = 0.0; varying float age; varying float rnd;
void vertex() { age = t - INSTANCE_CUSTOM.x * 10.0; rnd = INSTANCE_CUSTOM.z; float w = age < 0.0 ? 0.0 : mix(0.55, 0.10, smoothstep(0.0, 0.22, age)) + flare * 0.25; VERTEX.z *= w; }
void fragment() {
	float u = UV.x, y = abs(UV.y - 0.5) * 2.0, head = clamp(age / 0.07, 0.0, 1.0), run = smoothstep(head + 0.001, head - 0.02, u), taper = smoothstep(0.0, 0.10, u) * smoothstep(1.0, 0.90, u), hot = exp(-max(age, 0.0) * 11.0);
	float core = smoothstep(0.30 * taper, 0.0, y), halo = pow(max(0.0, 1.0 - y), 2.5) * taper; vec3 c = vec3(1.0, 0.92, 0.86) * core * (hot + flare * 1.2) + vec3(1.0, 0.12, 0.05) * (halo * (hot * 0.9 + 0.16 * wait + flare * 0.7) + core * 0.75 * wait);
	ALBEDO = c * run * step(0.0, age);
}
