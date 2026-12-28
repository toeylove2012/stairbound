shader_type spatial;
// The table, drawn behind the 3D stage. When the wanderer's blade is home it is cut: every line moves the picture on its two sides apart.
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
uniform sampler2D pic : source_color, filter_linear; uniform bool cut = false; uniform float asp = 1.78; uniform vec4 ln[7]; uniform float slip[7]; uniform float edge = 0.0; uniform float grey = 0.0;
void fragment() {
	vec2 p = vec2(SCREEN_UV.x * asp, SCREEN_UV.y); float near = 9.0, side = 0.0;
	if (cut) for (int i = 0; i < 7; i++) { vec2 d = ln[i].zw, n = vec2(-d.y, d.x); float s = dot(p - ln[i].xy, n), a = abs(slip[i]); if (a > 0.00001) { near = min(near, abs(s) / (0.35 + 0.65 * smoothstep(0.0, 0.03, a))); side += sign(s) * (i % 2 == 0 ? 1.0 : -0.7); p += d * sign(s) * slip[i] + n * sign(s) * a * -0.10; } }
	vec3 c = texture(pic, vec2(p.x / asp, p.y)).rgb;
	if (cut) { c *= 1.0 + side * 0.055 * edge;  c += vec3(1.0, 0.16, 0.06) * exp(-near * 170.0) * edge * 0.75; c = mix(c, vec3(1.0, 0.95, 0.90), smoothstep(0.0030, 0.0008, near) * min(1.0, edge * 1.25)); }
	if (grey > 0.0) { float lu = dot(c, vec3(0.5, 0.4, 0.1)); c = mix(c, mix(vec3(0.012, 0.006, 0.014), vec3(1.0, 0.10, 0.045), smoothstep(0.16, 0.30, lu)), grey); }
	ALBEDO = c;
}
