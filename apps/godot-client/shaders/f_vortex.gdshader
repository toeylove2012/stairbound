shader_type canvas_item;
// A wheel of four colours in the stone. It turns until nobody can tell the colours apart, and stops.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform vec2 mid = vec2(0.0); uniform float ang = 0.0; uniform float blur = 0.0; uniform float on = 0.0; uniform vec4 marks[8]; uniform float fade = 1.0;
vec3 el(float i) { i = mod(i, 4.0); return i < 0.5 ? vec3(1.0, 0.34, 0.07) : i < 1.5 ? vec3(0.32, 0.72, 1.0) : i < 2.5 ? vec3(0.72, 0.42, 1.0) : vec3(0.32, 1.0, 0.55); }
float bd(float x, float c, float w) { return smoothstep(w, w * 0.45, abs(x - c)); }
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)), q = g - mid; float r = length(q), a = atan(q.y, q.x); vec3 n = texture(noise, g * 0.15).rgb, m = texture(noise, g * 0.55).rgb; vec3 c = mix(vec3(0.028, 0.022, 0.046), vec3(0.075, 0.062, 0.105), n.g * 0.65 + m.g * 0.4);
	float pl = smoothstep(4.62, 4.56, r); c = mix(c, mix(vec3(0.055, 0.045, 0.082), vec3(0.125, 0.105, 0.165), m.r * 0.6 + n.r * 0.4), pl); float s = (a + ang) / TAU * 4.0, i = floor(s), f = fract(s); vec3 w = mix(mix(el(i), el(i + 1.0), smoothstep(0.5 - 0.5 * blur, 0.5 + 0.5 * blur, f) * step(0.02, blur)), vec3(0.78, 0.72, 0.95), blur * 0.45);
	float lines = bd(r, 4.40, 0.045) + bd(r, 3.55, 0.03) + bd(r, 3.45, 0.02) + bd(r, 1.55, 0.035) + bd(r, 1.40, 0.02) + bd(f, 0.0, 0.018 / max(r, 0.3)) * step(1.55, r) * step(r, 4.4) * (1.0 - blur) + bd(f, 1.0, 0.018 / max(r, 0.3)) * step(1.55, r) * step(r, 4.4) * (1.0 - blur);
	float tick = step(0.72, fract(s * 9.0)) * step(3.58, r) * step(r, 4.34) * (1.0 - 0.8 * blur), pet = bd(abs(f - 0.5) * 2.0, 0.55 * sin(clamp((r - 1.6) / 1.8, 0.0, 1.0) * PI), 0.06) * step(1.6, r) * step(r, 3.4) * (1.0 - blur); float worn = 0.55 + 0.75 * m.g;
	c += w * on * worn * (lines * 0.95 + tick * 0.35 + pet * 0.7 + pl * 0.05 * (1.0 + 2.0 * blur)); c += w * on * 0.10 * exp(-abs(r - 4.4) * 2.2);
	for (int k = 0; k < 8; k++) { float age = marks[k].z; if (age <= 0.0) continue; vec2 d = g - marks[k].xy; float e = length(d); vec3 h = el(marks[k].w); c += h * (exp(-e * 1.4) * exp(-age * 2.4) * 1.3 + exp(-pow((e - age * 6.0) * 3.0, 2.0)) * exp(-age * 3.5) * 0.7); float cr = smoothstep(0.08, 0.0, abs(n.r - 0.5) + abs(m.b - 0.5) * 0.4) * smoothstep(1.7, 0.5, e); c = mix(c, c * 0.4, smoothstep(1.25, 0.3, e + n.b * 0.5) * 0.8) + h * cr * exp(-age * 0.9) * 0.9; }
	float see = 1.0; for (int k = 0; k < 8; k++) if (marks[k].z > 0.0) see = min(see, 1.0 - 0.75 * smoothstep(1.35, 0.7, length(g - marks[k].xy))); COLOR = vec4(c, dim * 0.94 * see);
}
