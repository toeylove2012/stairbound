shader_type spatial;
// The wanderer: dark, painted by a low sun behind him. `ghost` turns him into the ink that is left where he was.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform vec3 wind = vec3(0.0); uniform float sway = 1.0; uniform float gone = 0.0; uniform float ghost = 0.0; uniform vec3 sun = vec3(1.0, 0.36, 0.12); uniform float sun_k = 1.0; uniform float glint = -1.0; uniform float aura = 0.0; uniform float stark = 0.0;
varying vec3 nw; varying vec3 pw; varying vec3 lp; varying vec4 cu; varying float born;
void vertex() {
	cu = CUSTOM0; lp = VERTEX; float w = cu.x, a = t * 3.2 - cu.z * 4.2 + cu.y * 1.9; vec3 v = VERTEX;
	v += w * (wind + vec3(sin(a) * 0.16, sin(a * 1.3 + 1.0) * 0.07 + 0.10 * aura, cos(a * 0.9) * 0.13) * sway); v.y = max(v.y, 0.03);
	born = INSTANCE_CUSTOM.x; VERTEX = v; pw = (MODEL_MATRIX * vec4(v, 1.0)).xyz; nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - pw), n = normalize(nw); if (dot(n, v) < 0.0) n = -n; float m = COLOR.a; vec3 tx = texture(noise, lp.xy * 0.55 + lp.z * 0.4).rgb;
	if (m > 0.2 && m < 0.3) { float torn = texture(noise, vec2(cu.w * 0.55 + cu.y, cu.z * 0.25)).r; if (cu.z > 0.62 + torn * 0.62) discard; }
	vec3 alb = COLOR.rgb * (0.62 + 0.75 * tx.r);
	if (m > 0.4 && m < 0.6) { float an = atan(lp.x, lp.z); float st = texture(noise, vec2(an * 3.5, length(lp.xz) * 0.25)).b; alb *= 0.55 + 0.95 * st; alb *= 0.82 + 0.18 * step(0.12, fract(length(lp.xz) * 9.0)); n = normalize(n + vec3(st - 0.5) * 0.5); }
	vec3 l = normalize(vec3(-0.35, 0.42, -0.85)); float d = max(dot(n, l), 0.0), rim = pow(1.0 - max(dot(n, v), 0.0), 2.6);
	vec3 c = alb * (vec3(0.42, 0.34, 0.50) + vec3(0.95, 0.80, 0.95) * max(n.y * 0.5 + 0.5, 0.0) * 0.9 + sun * d * 3.0 * sun_k) + sun * rim * (0.30 + 0.9 * max(dot(n, normalize(vec3(l.x, 0.1, l.z))), 0.0)) * sun_k;
	c += vec3(0.9, 0.05, 0.03) * aura * rim * 1.1;
	if (m > 0.9) { vec3 r = reflect(-v, n); c = COLOR.rgb * (vec3(0.55, 0.56, 0.68) + sun * 1.4 * pow(max(dot(r, l), 0.0), 3.0) + vec3(1.3, 1.3, 1.4) * pow(max(dot(r, normalize(vec3(0.3, 0.9, 0.35))), 0.0), 6.0)); if (glint >= 0.0) c += vec3(1.6, 1.5, 1.4) * exp(-pow((length(lp - vec3(0.0, 0.0, 0.0)) - glint) * 9.0, 2.0)); }
	c = mix(c, vec3(0.008, 0.004, 0.010) + vec3(1.0, 0.93, 0.88) * smoothstep(0.45, 0.8, rim * (0.4 + max(dot(n, l), 0.0)) + (m > 0.9 ? 1.0 : 0.0)), stark); float eat = gone; if (ghost > 0.0) eat = max(eat, clamp((t - born - 0.55) * 2.4, 0.0, 1.0));
	if (ghost > 0.0) { if (t < born) discard; c = vec3(0.020, 0.008, 0.018) + vec3(1.0, 0.11, 0.05) * smoothstep(0.35, 0.85, rim) * (0.5 + 0.8 * exp(-(t - born) * 5.0)) + vec3(1.0, 0.5, 0.3) * exp(-(t - born) * 22.0) * 0.5; }
	if (eat > 0.0) { float q = texture(noise, lp.xy * 0.42 + lp.zx * 0.31).g * 0.75 + 0.25 * texture(noise, lp.yz * 1.2).r; q = smoothstep(0.2, 0.8, q); if (q < eat * 1.08) discard; c += vec3(1.0, 0.16, 0.05) * smoothstep(0.05, 0.0, q - eat * 1.08); }
	ALBEDO = c;
}
