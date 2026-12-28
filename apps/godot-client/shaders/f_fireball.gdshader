shader_type canvas_item;
// The day goes out; what is left is the light of one small thing. Then there is too much of it.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform vec4 sun = vec4(0.0, 0.4, 0.0, 0.0); uniform float ash = 0.0; uniform float front = -1.0; uniform float pull = 0.0; uniform float veil = 0.94;
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)), q = g - sun.xz; float r = length(q), a = atan(q.y, q.x); vec3 n = texture(noise, g * 0.17).rgb, m = texture(noise, g * 0.62 + 0.2).rgb;
	vec2 cell = g * vec2(0.55, 0.72); cell.x += 0.5 * mod(floor(cell.y), 2.0); vec2 f = abs(fract(cell) - 0.5); float joint = smoothstep(0.44, 0.5, max(f.x, f.y) + (n.b - 0.5) * 0.10); vec3 base = mix(vec3(0.16, 0.13, 0.125), vec3(0.30, 0.25, 0.22), n.g * 0.6 + m.g * 0.4) * (1.0 - 0.6 * joint);
	float L = sun.w / (1.0 + dot(q, q) * 0.30 + sun.y * sun.y * 0.4); vec3 c = base * (vec3(0.020, 0.028, 0.055) + vec3(1.0, 0.46, 0.14) * L * 2.2 * (0.85 + 0.15 * sin(t * 17.0)));
	float w = 0.5 + 0.5 * sin(a * 24.0 + n.r * 9.0 - r * 1.5); c += vec3(1.0, 0.40, 0.10) * pull * exp(-pow((r - fract(-t * 1.6) * 7.0) * 1.2, 2.0)) * 0.20 * w;
	float bed = smoothstep(0.10, 0.0, abs(n.r - 0.5) + abs(m.r - 0.5) * 0.35), k = ash * smoothstep(5.6, 2.2, r + (n.g - 0.5) * 3.0); c = mix(c, c * 0.28, k) + vec3(1.0, 0.30, 0.04) * bed * k * (0.8 + 0.2 * sin(t * 6.0 + r * 3.0));
	float s = exp(-pow((r - front) * 1.9, 2.0)) * step(0.0, front) * smoothstep(9.5, 2.0, front); c += mix(vec3(1.0, 0.45, 0.10), vec3(1.0, 0.85, 0.6), s) * s * (0.6 + 0.7 * m.g); COLOR = vec4(c, dim * veil);
}
