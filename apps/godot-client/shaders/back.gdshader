shader_type spatial;
// The table, drawn behind the 3D stage. When the wanderer's blade is home it is cut: every line moves the picture on its two sides apart.
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
uniform sampler2D pic : source_color, filter_linear; uniform bool cut = false; uniform float asp = 1.78; uniform vec4 ln[7]; uniform float slip[7]; uniform float edge = 0.0; uniform float grey = 0.0;
// the kaleidoscope: the table seen through mirrors. kal: how far the mirrors have closed, seg: how many, ang and zoom: how the tube is held, pane: it has become coloured glass, ice: and frozen
uniform float kal = 0.0; uniform float seg = 6.0; uniform float ang = 0.0; uniform float zoom = 1.0; uniform vec2 mid = vec2(0.89, 0.55); uniform float tube = 0.6; uniform float pane = 0.0; uniform float ice = 0.0; uniform float glow = 0.0; uniform vec2 at = vec2(0.89, 0.5); uniform sampler2D noise : repeat_enable;
void fragment() {
	vec2 p = vec2(SCREEN_UV.x * asp, SCREEN_UV.y); float near = 9.0, side = 0.0;
	if (cut) for (int i = 0; i < 7; i++) { vec2 d = ln[i].zw, n = vec2(-d.y, d.x); float s = dot(p - ln[i].xy, n), a = abs(slip[i]); if (a > 0.00001) { near = min(near, abs(s) / (0.35 + 0.65 * smoothstep(0.0, 0.03, a))); side += sign(s) * (i % 2 == 0 ? 1.0 : -0.7); p += d * sign(s) * slip[i] + n * sign(s) * a * -0.10; } }
	float kr = 0.0, ka = 0.0, kf = 0.0; vec2 p0 = p;
	if (kal > 0.0) {
		vec2 d = p - at; kr = length(d); float w = TAU / seg; ka = atan(d.y, d.x) + ang * 0.35; kf = abs(mod(ka, w) - w * 0.5); float a2 = kf + ang; vec2 q = vec2(cos(a2), sin(a2)) * abs(fract(kr * zoom * 0.72 + ang * 0.10) * 2.0 - 1.0) * 0.36;
		p = mix(p, mid + q, smoothstep(0.0, 1.0, clamp(kal * 1.6 - kr * 0.9, 0.0, 1.0)));
	}
	vec3 c = texture(pic, vec2(p.x / asp, p.y)).rgb;
	if (cut) { c *= 1.0 + side * 0.055 * edge;  c += vec3(1.0, 0.16, 0.06) * exp(-near * 170.0) * edge * 0.75; c = mix(c, vec3(1.0, 0.95, 0.90), smoothstep(0.0030, 0.0008, near) * min(1.0, edge * 1.25)); }
	if (kal > 0.0) {
		float w = TAU / seg, inn = smoothstep(tube + 0.002, tube - 0.004, kr); vec3 g = c; float ring = abs(fract(kr * zoom * 5.0) - 0.5) * 2.0, sp = abs(kf - w * 0.25 - 0.10 * sin(kr * 21.0)) * kr, lead = smoothstep(0.0055, 0.0025, abs(kf) * kr) + smoothstep(0.0055, 0.0025, abs(kf - w * 0.5) * kr) + smoothstep(0.09, 0.03, 1.0 - ring) + smoothstep(0.0045, 0.0015, sp);
		float cell = floor(kr * zoom * 5.0 + 0.5) + 7.0 * step(kf, w * 0.25 + 0.10 * sin(kr * 21.0)); vec3 jewel = clamp(abs(mod((fract(cell * 0.381 + 0.04) * 0.86 + 0.02) * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); float l = dot(c, vec3(0.35, 0.5, 0.15)); g = mix(c * 1.12, (jewel * 0.85 + 0.12) * (0.25 + 1.15 * l) + l * l * 0.35, pane);
		vec3 fr = vec3(0.45, 0.72, 0.98) * (0.30 + 1.1 * l) + vec3(0.8, 0.95, 1.0) * smoothstep(0.60, 0.75, texture(noise, p0 * 3.0).g) * 0.5; g = mix(g, mix(g, fr, 0.86), ice); g = mix(g, mix(vec3(0.03, 0.025, 0.035), vec3(0.92, 0.98, 1.0), ice), clamp(lead, 0.0, 1.0) * pane); g *= 0.62 + 0.55 * smoothstep(tube, 0.0, kr) + glow * exp(-kr * 5.0) * 1.6; g += vec3(1.0, 0.9, 0.7) * exp(-kr * 24.0) * (0.5 + glow) * pane;
		c = mix(c, mix(vec3(0.006, 0.005, 0.012), g, inn), clamp(kal * 2.0, 0.0, 1.0)); }
	if (grey > 0.0) { float lu = dot(c, vec3(0.5, 0.4, 0.1)); c = mix(c, mix(vec3(0.012, 0.006, 0.014), vec3(1.0, 0.10, 0.045), smoothstep(0.16, 0.30, lu)), grey); }
	ALBEDO = c;
}
