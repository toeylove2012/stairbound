shader_type spatial;
// The chopping block: old walnut, scarred, a juice groove, oiled.
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float off = 0.0; uniform float lamp = 1.0; uniform float stark = 0.0; uniform float hot = 0.0; varying vec3 lp; varying vec3 nw; varying vec3 pw;
void vertex() { lp = VERTEX + vec3(0.0, 0.0, off); nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	bool top = nw.y > 0.5; vec2 u = top ? lp.xz : (abs(nw.z) > 0.5 ? vec2(lp.x, lp.y * 1.6 + 3.0) : vec2(lp.z * 0.3 + 5.0, lp.y));
	float k = texture(noise, u * vec2(0.055, 0.42) + 0.3).g, f = texture(noise, u * vec2(0.14, 1.1)).b, r = fract((u.y * 2.1 + k * 3.2) * 1.6), ring = smoothstep(0.0, 0.55, r) * smoothstep(1.0, 0.75, r); float pl = floor(u.y * 1.52 + 10.0), seam = smoothstep(0.012, 0.030, abs(fract(u.y * 1.52 + 10.0) - 0.5) < 0.5 ? min(fract(u.y * 1.52 + 10.0), 1.0 - fract(u.y * 1.52 + 10.0)) / 1.52 : 1.0);
	vec3 c = mix(vec3(0.110, 0.062, 0.044), vec3(0.265, 0.165, 0.108), ring * 0.45 + f * 0.30 + k * 0.25) * (0.86 + 0.22 * fract(sin(pl * 12.98) * 43.7)) * mix(0.45, 1.0, seam); float gl = 0.0;
	if (top) {
		float s1 = texture(noise, u.yx * vec2(1.7, 0.07) + 0.11).r, s2 = texture(noise, (u.yx + u * 0.15) * vec2(2.3, 0.09) + 0.6).r; float scar = smoothstep(0.80, 0.90, s1) + smoothstep(0.82, 0.92, s2); c *= 1.0 - 0.38 * min(scar, 1.0) * smoothstep(2.0, 0.4, length(u)); gl = scar;
		vec2 q = vec2(2.12, 0.90) - abs(u); float e = min(q.x, q.y); float gr = smoothstep(0.075, 0.03, abs(e)); c *= 1.0 - 0.55 * gr; c += vec3(0.20, 0.13, 0.08) * smoothstep(0.03, 0.0, abs(e + 0.075)) * 0.7;
		vec2 b = vec2(2.4, 1.10) - abs(u); c += vec3(0.30, 0.20, 0.13) * smoothstep(0.05, 0.0, min(b.x, b.y)) * 0.8;
	} else c *= 0.50 + 0.5 * smoothstep(-0.18, 0.18, lp.y);
	vec3 L = normalize(vec3(-0.3, 6.0, 0.8) - pw), v = normalize(CAMERA_POSITION_WORLD - pw); float d = max(dot(nw, L), top ? 0.0 : 0.42), fall = exp(-dot(pw.xz, pw.xz) * 0.085), sp = pow(max(dot(nw, normalize(L + v)), 0.0), 22.0) * (0.7 + 0.6 * f) * (1.0 - 0.5 * min(gl, 1.0));
	c = c * (vec3(0.30, 0.24, 0.30) + vec3(1.75, 1.42, 1.08) * d * fall * lamp) + vec3(1.0, 0.72, 0.42) * sp * 0.20 * lamp * fall; if (abs(nw.z) > 0.5) c += vec3(1.0, 0.35, 0.08) * hot * 0.8;
	ALBEDO = mix(c, vec3(0.012, 0.006, 0.010), stark);
}
