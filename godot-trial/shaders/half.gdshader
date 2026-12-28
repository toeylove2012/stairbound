shader_type spatial;
// One half of a real card in the air. The cut runs through its middle: a red thread first, then the two halves are two things.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_always;
uniform sampler2D pic : source_color, filter_linear; uniform sampler2D noise : repeat_enable; uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0); uniform vec2 size = vec2(1.0); uniform vec2 n = vec2(0.0, 1.0); uniform float side = 1.0; uniform float trim = 0.435; uniform float thread = 0.0; uniform float hot = 0.0; uniform float lit = 1.0; uniform float burn = 0.0; uniform float stark = 0.0; uniform float flash = 0.0; uniform float toast = 0.0; uniform vec2 band = vec2(-9.0, 9.0); uniform float edge = 0.0; uniform float petal = 0.0; uniform float t = 0.0; uniform vec3 sun = vec3(1.0, 0.36, 0.14);
void fragment() {
	vec2 p = (UV - 0.5) * size; float s = dot(p, n) * side; if (s < 0.0) discard; float m = (band.x + band.y) * 0.5, h = (band.y - band.x) * 0.5, u = UV.x, pr = mix(1.0, pow(max(0.0, sin(PI * pow(u, 0.62))), 0.75), petal); if (petal > 0.0 ? abs(p.y - m) > h * pr : (p.y < band.x || p.y > band.y)) discard;
	vec4 c = texture(pic, rect.xy + UV * rect.zw); float a = c.a; vec3 col = c.rgb * mix(1.0, 0.72, lit) + sun * lit * (0.08 + 0.22 * smoothstep(0.35, -0.55, UV.y - 0.5)) * a;
	col += vec3(1.0, 0.14, 0.06) * exp(-s * 26.0) * (thread * 0.7 + hot) * a + vec3(1.0, 0.92, 0.85) * exp(-s * 90.0) * (thread * 0.35 + hot * 1.4) * a; col = mix(col, vec3(1.0, 0.9, 0.82) * a, flash); col += vec3(1.0, 0.82, 0.62) * a * edge * smoothstep(0.035, 0.0, h * pr - abs(p.y - m)); if (petal > 0.0) { a = mix(a, 1.0, petal); col = mix(col, mix(vec3(0.42, 0.03, 0.035), vec3(0.95, 0.30, 0.16), u) * (0.55 + 0.9 * dot(c.rgb, vec3(0.4))) + vec3(1.0, 0.75, 0.5) * smoothstep(0.05, 0.0, h * pr - abs(p.y - m)) * 0.5, petal * 0.72); }
	if (toast > 0.0) { float q = texture(noise, UV * 0.55 + 0.2).g, e = smoothstep(0.75, 0.25, q + 0.55 * (1.0 - toast) - 0.35 * length(UV - 0.5)); col = mix(col, col * vec3(0.62, 0.30, 0.13), e * 0.85) + vec3(1.0, 0.30, 0.04) * a * toast * (0.10 + 0.55 * smoothstep(0.10, 0.0, abs(e - 0.5)) * (0.7 + 0.3 * sin(t * 13.0 + q * 20.0))); }
	col = mix(col, (dot(c.rgb, vec3(0.4, 0.5, 0.1)) > 0.30 ? vec3(1.0, 0.94, 0.88) : vec3(0.01)) * a, stark);
	if (burn > 0.0) { float q = texture(noise, UV * 0.6 + side * 0.3).r * 0.8 + 0.1; if (q < burn * 1.1) discard; col += vec3(1.0, 0.35, 0.05) * smoothstep(0.08, 0.0, q - burn * 1.1) * a; }
	if (rect.x < 0.7 && abs(UV.x - 0.5) > trim) discard; // the Hero's frame reaches into the third card's part of the picture
	if (a < 0.02) discard; ALBEDO = col / max(a, 0.001); ALPHA = a;
}
