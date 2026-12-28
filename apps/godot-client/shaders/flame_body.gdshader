shader_type spatial;
// One tongue of flame per instance. INSTANCE_CUSTOM: phase, distance from the middle (0-1), size, random.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float t = 0.0; uniform float heat = 0.0; uniform float power = 1.0; uniform int mode = 0; // 0 burner ring, 1 wave over the floor, 2 the great flame
uniform float front = 0.0; uniform float lit = 1.0; uniform float lean_k = 0.75; uniform float lift = 0.0; // the near flames start above what lies in the pan
varying vec4 cu; varying float life;
// The pan is metal: a flame that burns below it ends at its underside and never comes out of the sauce. pan: where it stands (w: is it there), pan_n: which way it leans.
uniform vec4 pan = vec4(0.0); uniform vec3 pan_n = vec3(0.0, 1.0, 0.0); varying vec3 wp;
float metal() { vec2 q = wp.xz - pan.xz; float d = length(q), under = pan.y + 0.07 * smoothstep(1.6, 2.02, d) + 0.85 * clamp((d - 2.02) / 0.5, 0.0, 1.0) - dot(pan_n.xz, q) / pan_n.y; return mix(1.0, smoothstep(0.0, 0.14, under - wp.y), pan.w * step(d, 2.60)); }
void vertex() {
	cu = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; life = 1.0; float h = cu.z, w = cu.z;
	if (mode == 0) { life = smoothstep(0.0, 0.05, lit * 1.1 - cu.x); h *= (0.75 + 0.35 * sin(t * 13.0 + cu.w * 40.0)) * mix(0.8, 1.5, heat); }
	if (mode == 1) { float d = front - cu.y; life = smoothstep(2.45, 2.75, length(o.xz)) * smoothstep(0.0, 0.10, d) * (1.0 - smoothstep(0.22, 0.75, d)); h *= life * (0.8 + 0.5 * sin(t * 9.0 + cu.w * 30.0)); w *= 0.5 + 0.5 * life; }
	if (mode == 2) { o.y += lift * smoothstep(-0.55, -0.1, o.z); h *= power; w *= 0.65 + 0.35 * power; life = smoothstep(0.10, 0.24, power); }
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), up = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.45));
	vec3 lean = mode == 0 ? normalize(vec3(o.x, 0.0, o.z)) * VERTEX.y * h * lean_k : vec3(0.0);
	vec3 p = o + lean + right * VERTEX.x * w + up * VERTEX.y * h * (life > 0.001 ? 1.0 : 0.0);
	wp = p; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	vec4 flame_out;
	vec2 u = vec2(UV.x, 1.0 - UV.y); float v = u.y;
	// long licks: the noise is stretched upwards and climbs; a second, faster one tears holes into it
	float bend = texture(noise, vec2(u.x * 0.5 + cu.x * 3.7, v * 0.35 - t * 0.55 + cu.w)).g - 0.5;
	vec2 q = vec2(u.x + bend * 0.38 * (0.25 + v), v);
	float a = texture(noise, vec2(q.x * (mode == 1 ? 0.8 : 1.5) + cu.w * 2.0, q.y * 0.42 - t * 0.95 + cu.x)).r, b = texture(noise, vec2(q.x * (mode == 1 ? 1.6 : 3.1) - cu.x, q.y * 0.95 - t * 1.75)).r, lick = a * 0.62 + b * 0.38;
	float x = abs(q.x - 0.5) * 2.0, w = mix(0.70, 0.16, pow(v, 1.25)) * (0.62 + 0.38 * smoothstep(0.0, 0.18, v));
	float body = 1.0 - smoothstep(w * 0.25, w, x), d = body * 1.35 - v * 0.62 - (1.0 - lick) * (0.55 + v * 0.75) + 0.10; d *= smoothstep(1.0, 0.75, v);
	float k = clamp(d * 1.9, 0.0, 1.0), core = clamp(k * (0.45 + 0.95 * b) - v * 0.12, 0.0, 1.0);
	vec3 c = mix(vec3(0.30, 0.02, 0.005), vec3(0.86, 0.16, 0.015), smoothstep(0.02, 0.28, core)); c = mix(c, vec3(1.0, 0.46, 0.05), smoothstep(0.32, 0.66, core)); c = mix(c, vec3(1.0, 0.74, 0.30), smoothstep(0.74, 1.0, core) * smoothstep(0.75, 0.25, v)); c *= (0.50 + 0.62 * a + 0.30 * (b - 0.5)) * (mode == 1 ? 0.86 : 1.0) * mix(1.0, 0.62, smoothstep(0.35, 0.95, v)); c += vec3(0.25, 0.16, 0.06) * smoothstep(0.80, 1.0, core);
	float low = 1.0 - smoothstep(0.02, mode == 1 ? 0.10 : mix(0.55, 0.16, heat), v + (1.0 - lick) * 0.12); vec3 gas = mix(vec3(0.02, 0.10, 0.60), vec3(0.30, 0.68, 1.0), smoothstep(0.1, 0.7, core));
	ALBEDO = mix(c, gas, low * (1.0 - heat * 0.55)); ALPHA = smoothstep(0.02, 0.20, k) * smoothstep(0.0, mode == 2 ? 0.26 : 0.16, v) * life * (mode == 1 ? 0.88 : 0.92) * metal();
}
