shader_type spatial;
// The cleaver. Its flat is a mirror of folded steel, and in the mirror stands the one the cut is for. COLOR.r: 0 steel, 0.5 brass, 1 wood.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform sampler2D pic : source_color, filter_linear; uniform vec4 rect = vec4(0.75, 0.0, 0.25, 1.0); uniform float who = 0.0; uniform float grow = 1.0; uniform float sweep = -1.0; uniform float lamp = 1.0; uniform float aura = 0.0; uniform float stark = 0.0; uniform float gone = 0.0; varying vec3 lp; varying vec3 nw; varying vec3 pw;
void vertex() { lp = VERTEX; nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec3 room(vec3 d) { return vec3(0.030, 0.026, 0.040) + vec3(0.13, 0.10, 0.10) * smoothstep(-0.4, 0.9, d.y) + vec3(1.5, 1.10, 0.70) * lamp * smoothstep(0.86, 0.995, dot(d, normalize(vec3(-0.25, 0.93, 0.28)))) + vec3(0.30, 0.42, 0.75) * smoothstep(0.65, 1.0, dot(d, normalize(vec3(0.85, 0.25, 0.45)))) + vec3(0.60, 0.20, 0.07) * smoothstep(0.55, 1.0, dot(d, normalize(vec3(-0.8, -0.1, 0.6)))); }
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - pw), n = normalize(nw); if (dot(n, v) < 0.0) n = -n; vec3 c, duo = vec3(0.01); float k = COLOR.r;
	if (k < 0.25) {
		if (length(lp.xy - vec2(-1.86, 1.72)) < 0.13) discard;
		vec3 tx = texture(noise, lp.xy * vec2(0.10, 1.6)).rgb, w = texture(noise, lp.xy * vec2(0.22, 0.26)).rgb; float bev = smoothstep(0.30, 0.27, lp.y), fold = abs(fract((lp.y * 2.6 + w.g * 3.4 + w.r * 1.2) * 2.0) - 0.5) * 2.0; fold = mix(0.5, smoothstep(0.1, 0.9, fold), 0.38);
		n = normalize(n + vec3((w.r - 0.5) * 0.10, (tx.g - 0.5) * 0.16 + bev * 0.38, 0.0)); vec3 r = reflect(-v, n); c = room(r) * vec3(0.95, 0.96, 1.0) * (0.72 + 0.34 * fold * (1.0 - bev) + 0.2 * tx.b); c += vec3(0.20, 0.205, 0.225) * (0.45 + 0.55 * fold) * (0.75 + 0.35 * smoothstep(0.0, 2.0, lp.y));
		// the mirror
		vec2 q = (lp.xy - vec2(-0.30, 1.10)) / (vec2(1.80, 2.30) * grow); q += (w.rg - 0.5) * 0.030 + vec2(0.0, (tx.g - 0.5) * 0.010); vec2 uv = vec2(0.5 - q.x, 0.5 - q.y); vec4 p = texture(pic, rect.xy + clamp(uv, 0.02, 0.98) * rect.zw); float in_ = smoothstep(0.50, 0.30, abs(q.x)) * smoothstep(0.46, 0.28, abs(q.y)) * p.a * (1.0 - bev) * who; c = mix(c, p.rgb * vec3(0.80, 0.82, 0.92) * (0.85 + 0.3 * fold) + c * 0.22, in_ * 0.90);
		c += vec3(0.95, 0.88, 0.78) * bev * (0.12 + 0.35 * smoothstep(0.05, 0.0, lp.y)); c += vec3(1.0, 0.30, 0.08) * aura * exp(-lp.y * 7.0) * 1.1; float rim = smoothstep(0.035, 0.0, abs(length(lp.xy - vec2(-1.86, 1.72)) - 0.15)); c += vec3(0.5, 0.45, 0.4) * rim * 0.6;
		float lu = dot(p.rgb, vec3(0.5, 0.4, 0.1)); duo = mix(vec3(0.010, 0.005, 0.010), vec3(1.0, 0.10, 0.045), in_ * smoothstep(0.16, 0.30, lu)); duo = mix(duo, vec3(1.0, 0.94, 0.88), max(bev, smoothstep(0.03, 0.0, abs(1.99 - lp.y))));
		c += vec3(1.3, 1.2, 1.05) * exp(-pow((lp.x + lp.y * 0.55 - sweep) * 5.5, 2.0)) * 0.75;
	} else if (k < 0.75) { c = vec3(0.95, 0.62, 0.26) * (room(reflect(-v, n)) * 1.6 + 0.16); }
	else { float g = texture(noise, vec2(lp.x * 0.12, lp.y * 1.3 + lp.z)).g; c = mix(vec3(0.10, 0.035, 0.022), vec3(0.34, 0.135, 0.065), g) * (0.35 + 1.1 * max(dot(n, normalize(vec3(-0.2, 0.9, 0.4))), 0.0) * lamp) + vec3(1.0, 0.75, 0.5) * pow(max(dot(reflect(-v, n), normalize(vec3(-0.25, 0.93, 0.28))), 0.0), 24.0) * 0.4; }
	c = mix(c, duo, stark); ALBEDO = c * (1.0 - gone);
}
