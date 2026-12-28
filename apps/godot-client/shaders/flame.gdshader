shader_type spatial;
// One tongue of flame per instance. INSTANCE_CUSTOM: phase, distance from the middle (0-1), size, random.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float t = 0.0; uniform float heat = 0.0; uniform float power = 1.0; uniform int mode = 0; // 0 burner ring, 1 wave over the floor, 2 the great flame
uniform float front = 0.0; uniform float lit = 1.0; uniform float lean_k = 0.75;
varying vec4 cu; varying float life; uniform float squat = 0.0; // the flames in front of the pan stay lower than its rim
// The pan is metal: a flame that burns below it ends at its underside and never comes out of the sauce. pan: where it stands (w: is it there), pan_n: which way it leans.
uniform vec4 pan = vec4(0.0); uniform vec3 pan_n = vec3(0.0, 1.0, 0.0); varying vec3 wp;
float metal() { vec2 q = wp.xz - pan.xz; float d = length(q), under = pan.y + 0.07 * smoothstep(1.6, 2.02, d) + 0.85 * clamp((d - 2.02) / 0.5, 0.0, 1.0) - dot(pan_n.xz, q) / pan_n.y; return mix(1.0, smoothstep(0.0, 0.14, under - wp.y), pan.w * step(d, 2.60)); }
void vertex() {
	cu = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; life = 1.0; float h = cu.z, w = cu.z;
	if (mode == 0) { life = smoothstep(0.0, 0.05, lit * 1.1 - cu.x); h *= (0.75 + 0.35 * sin(t * 13.0 + cu.w * 40.0)) * mix(0.8, 1.5, heat) * (1.0 - squat * 0.42 * smoothstep(-0.6, 1.6, o.z)); }
	if (mode == 1) { float d = front - cu.y; life = smoothstep(0.0, 0.10, d) * (1.0 - smoothstep(0.22, 0.75, d)); h *= life * (0.8 + 0.5 * sin(t * 9.0 + cu.w * 30.0)); w *= 0.5 + 0.5 * life; }
	if (mode == 2) { h *= power; w *= 0.65 + 0.35 * power; life = smoothstep(0.0, 0.12, power); }
	vec3 right = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), up = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.45));
	vec3 lean = mode == 0 ? normalize(vec3(o.x, 0.0, o.z)) * VERTEX.y * h * lean_k : vec3(0.0);
	vec3 p = o + lean + right * VERTEX.x * w + up * VERTEX.y * h * (life > 0.001 ? 1.0 : 0.0);
	wp = p; POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
}
void fragment() {
	vec4 flame_out;
	vec2 u = vec2(UV.x, 1.0 - UV.y); float sp = mode == 2 ? 0.9 : 1.35, sc = mode == 2 ? 1.0 : 0.6;
	vec3 a = texture(noise, vec2(u.x * sc * 0.8 + cu.x * 3.7, u.y * sc * 0.55 - t * sp * 0.75 + cu.w)).rgb, b = texture(noise, vec2(u.x * sc * 1.7 - cu.w * 2.0, u.y * sc * 1.1 - t * sp * 1.3)).rgb;
	float x = (u.x - 0.5) * 2.0 + (a.g - 0.5) * (0.25 + u.y * 1.5), w = mode == 2 ? mix(0.62, 0.10, pow(u.y, 1.4)) + 0.16 * sin(u.y * 3.14) : mix(0.50, 0.03, pow(u.y, 0.9));
	w *= 0.45 + 0.55 * smoothstep(0.0, 0.22, u.y);
	float body = smoothstep(w + 0.12, w * 0.25, abs(x)) * smoothstep(0.0, mode == 2 ? 0.10 : 0.16, u.y) * smoothstep(1.0, 0.8, u.y);
	float f = clamp(body * 1.5 - u.y * 0.55 - (1.0 - (a.r * 0.6 + b.r * 0.6)) * (0.35 + u.y * 0.95) + 0.12, 0.0, 1.0);
	float core = smoothstep(0.25, 0.85, f);
	vec3 blue = mix(vec3(0.01, 0.05, 0.45), vec3(0.18, 0.55, 1.0), smoothstep(0.05, 0.55, f)) + vec3(0.55, 0.75, 0.9) * core * 0.5;
	vec3 fire = mix(vec3(0.50, 0.05, 0.01), vec3(1.0, 0.36, 0.04), smoothstep(0.04, 0.42, f)); fire = mix(fire, vec3(1.0, 0.78, 0.36), core);
	float mixh = smoothstep(0.24, 0.52, heat + (u.y - 0.35) * 0.35); if (mode != 0) mixh = clamp(mixh * smoothstep(-0.02, mode == 2 ? 0.20 : 0.34, u.y - 0.02), 0.0, 1.0);
	flame_out = vec4(mix(blue, fire, mixh), smoothstep(0.02, 0.22, f) * life * metal());
	ALBEDO = flame_out.rgb * flame_out.a * 0.50;
}
