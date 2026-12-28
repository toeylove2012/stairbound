shader_type canvas_item;
// Dead ground; something green is still alive in it, and it feels its way.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform vec2 src = vec2(0.0); uniform vec4 marks[8]; uniform float pulse = 0.0; uniform float front = -1.0;
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); vec3 n = texture(noise, g * 0.13).rgb, m = texture(noise, g * vec2(0.55, 0.75)).rgb, k = texture(noise, g * 0.33 + 0.4).rgb; vec3 c = mix(vec3(0.030, 0.036, 0.034), vec3(0.090, 0.092, 0.078), n.g * 0.5 + m.g * 0.55); c *= 0.75 + 0.4 * smoothstep(0.3, 0.7, k.r);
	float root = abs(n.r - 0.5) + abs(k.g - 0.5) * 0.5, d0 = length(g - src); c *= 0.45 + 0.55 * smoothstep(0.02, 0.10, root); float run = smoothstep(0.0, 0.6, front - d0) * step(0.0, front); c += vec3(0.18, 0.85, 0.32) * smoothstep(0.055, 0.0, root) * run * (0.16 + 0.55 * exp(-pow((d0 - front) * 1.2, 2.0)) + 0.35 * pulse * (0.6 + 0.4 * sin(t * 7.0 - d0 * 2.0)));
	c += vec3(0.10, 0.42, 0.16) * exp(-d0 * 0.55) * 0.45; for (int i = 0; i < 8; i++) { if (marks[i].z <= 0.0) continue; float e = length((g - marks[i].xy) * vec2(1.0, 1.2)); float a = marks[i].z; c = mix(c, c * 0.25, smoothstep(1.35, 0.4, e + n.b * 0.4) * 0.7); if (marks[i].w > 0.0) { float b = marks[i].w; c += vec3(0.95, 0.05, 0.12) * (exp(-pow((e - b * 5.0) * 3.0, 2.0)) * exp(-b * 4.0) + 0.55 * smoothstep(min(b * 3.0, 1.0) * 1.15, 0.0, e + (m.r - 0.5) * 0.8) * exp(-b * 0.7)); } }
	float see = 1.0; for (int i = 0; i < 8; i++) see = min(see, 1.0 - 0.80 * marks[i].z * smoothstep(1.35, 0.7, length(g - marks[i].xy))); COLOR = vec4(c, dim * 0.95 * see);
}
