shader_type canvas_item;
// A hall at night: planks, candles, and a long cloth that is unrolled under everybody and later pulled away.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform float roll = -12.0; uniform float yank = 0.0; uniform float speed = 0.0; uniform float rz = 0.0; uniform vec4 lamps[4]; uniform vec4 spots[4]; uniform float hit = 9.0; uniform vec3 who = vec3(0.0);
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); vec3 n = texture(noise, g * vec2(0.05, 0.4)).rgb, m = texture(noise, g * 0.31).rgb; float L = 0.0;
	for (int i = 0; i < 4; i++) { vec2 d = g - lamps[i].xy; L += lamps[i].w * (0.9 + 0.1 * sin(t * 11.0 + float(i) * 2.0) * sin(t * 7.3 + float(i))) / (1.0 + dot(d, d) * 0.42); }
	float pl = abs(fract(g.y * 0.95) - 0.5), pj = abs(fract(g.x * 0.22 + floor(g.y * 0.95) * 0.37) - 0.5); vec3 c = mix(vec3(0.075, 0.034, 0.024), vec3(0.17, 0.082, 0.05), n.g) * smoothstep(0.5, 0.47, pl) * smoothstep(0.5, 0.492, pj) * (0.22 + 2.2 * L) * vec3(1.0, 0.86, 0.70);
	vec2 q = vec2(g.x - yank, g.y - rz); q.y += speed * 0.16 * sin(q.x * 2.3 + yank) ; float y = abs(q.y), on = smoothstep(1.80, 1.77, y) * smoothstep(roll + 0.02, roll - 0.02, q.x) * step(-11.0, q.x);
	c *= 1.0 - 0.55 * smoothstep(0.55, 0.0, max(y - 1.78, q.x - roll)) * step(0.001, max(y - 1.78, q.x - roll)) * step(-11.0, roll);
	vec2 k = vec2(q.x, q.y) * 1.55; float loz = abs(fract(k.x + k.y) - 0.5) + abs(fract(k.x - k.y) - 0.5), fig = smoothstep(0.50, 0.46, loz) * smoothstep(0.30, 0.34, loz) + smoothstep(0.17, 0.13, loz); vec3 cl = mix(vec3(0.19, 0.010, 0.022), vec3(0.30, 0.022, 0.035), fig * 0.85) * (0.75 + 0.5 * m.g);
	float gold = smoothstep(0.035, 0.015, abs(y - 1.50)) + smoothstep(0.022, 0.008, abs(y - 1.60)) + smoothstep(0.02, 0.0, abs(abs(fract(q.x * 1.4) - 0.5) * 0.36 + 1.33 - y)); cl = mix(cl, vec3(0.80, 0.52, 0.18), clamp(gold, 0.0, 1.0) * 0.85);
	float fold = texture(noise, vec2(q.x * 0.13, q.y * 0.03)).r + speed * 0.5 * sin(q.x * 5.0); cl *= 0.70 + 0.65 * smoothstep(0.35, 0.75, fold); cl += vec3(0.9, 0.55, 0.35) * smoothstep(0.30, 0.0, abs(q.x - roll + 0.14)) * step(roll, 8.5) * 0.35;
	c = mix(c, cl * (0.16 + 2.3 * L) * vec3(1.0, 0.88, 0.74), on);
	for (int i = 0; i < 4; i++) { float r = length((g - spots[i].xy) * vec2(1.0, 1.1)); c *= 1.0 - spots[i].w * 0.75 * smoothstep(spots[i].z + 0.45, spots[i].z * 0.55, r); }
	float w = exp(-pow((length(g - vec2(0.0, rz)) - hit) * 3.0, 2.0)) * smoothstep(6.5, 1.5, hit); c += vec3(1.0, 0.70, 0.42) * w * 0.22 * m.r; COLOR = vec4(c, dim * (0.96 - 0.80 * who.z * smoothstep(1.5, 0.9, length(g - who.xy))));
}
