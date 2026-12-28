shader_type spatial;
// A candle's flame: a drop of light on a blue foot. INSTANCE_CUSTOM: when it is lit (0-1), group (0-1), size, random. `blow` bends it, `gone` puts the groups out one after another.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float t = 0.0; uniform float lit = 1.0; uniform float gone = 0.0; uniform vec2 blow = vec2(0.0); uniform vec3 c1 = vec3(1.0, 0.34, 0.05); uniform vec3 c2 = vec3(1.0, 0.80, 0.42); uniform float tall = 1.0; varying vec4 cu; varying float on;
void vertex() {
	cu = INSTANCE_CUSTOM; on = smoothstep(cu.x, cu.x + 0.05, lit * 1.05) * (1.0 - smoothstep(cu.y, cu.y + 0.06, gone * 1.06)); vec3 o = MODEL_MATRIX[3].xyz, r = INV_VIEW_MATRIX[0].xyz, u = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.5));
	float y = UV.y * 0.0 + VERTEX.y, h = cu.z * on * tall * (0.93 + 0.07 * sin(t * 13.0 + cu.w * 40.0)), k = y * y; vec3 p = o + r * VERTEX.x * cu.z * 0.62 * on + u * (y - 0.12) * h + (r * (blow.x + 0.05 * sin(t * 7.0 + cu.w * 20.0)) + vec3(0.0, 0.0, blow.y)) * k * cu.z; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	vec2 u = vec2((UV.x - 0.5) * 2.0, 1.0 - UV.y); float w = 0.36 * pow(max(0.0, sin(3.14159 * pow(clamp(u.y * 1.12, 0.0, 1.0), 0.62))), 0.9) * (1.0 - 0.35 * u.y), d = abs(u.x) / max(w, 0.01); float body = smoothstep(1.0, 0.45, d) * step(u.y, 0.89), halo = pow(max(0.0, 1.0 - length(vec2(u.x, (u.y - 0.38) * 1.4))), 3.0);
	vec3 c = mix(c1, c2, smoothstep(0.9, 0.2, d) * smoothstep(0.05, 0.4, u.y)) + vec3(1.0, 0.95, 0.85) * smoothstep(0.55, 0.0, d) * smoothstep(0.10, 0.35, u.y) * smoothstep(0.80, 0.4, u.y) * 0.8; c = mix(vec3(0.10, 0.22, 0.9), c, smoothstep(0.02, 0.24, u.y)); ALBEDO = (c * body + c1 * halo * 0.40) * on;
}
