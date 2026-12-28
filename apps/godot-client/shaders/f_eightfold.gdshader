shader_type canvas_item;
// A roof at night. One low moon, and one long shadow; the knives are meant for the shadow.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform vec2 who = vec2(0.0); uniform vec2 way = vec2(0.3, -1.0); uniform float long_ = 0.0; uniform vec3 pins[8]; uniform float cut = 0.0; uniform float shiver = 0.0;
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); vec3 n = texture(noise, g * 0.14).rgb, m = texture(noise, g * vec2(0.5, 1.3)).rgb; vec2 tc = vec2(g.x * 1.25, g.y * 0.85); tc.x += 0.5 * mod(floor(tc.y), 2.0); vec2 f = fract(tc) - 0.5; float ro = length(vec2(f.x, f.y * 0.6 - 0.2)), tile = smoothstep(0.52, 0.40, ro), lip = smoothstep(0.05, 0.0, abs(ro - 0.42)) * step(0.0, -f.y + 0.4);
	vec2 d = normalize(way), q = g - who; float al = dot(q, d), ac = dot(q, vec2(-d.y, d.x)); float light = exp(-length(q + d * 1.5) * 0.23); vec3 c = mix(vec3(0.040, 0.030, 0.072), vec3(0.115, 0.095, 0.175), m.g * 0.6 + tile * 0.4) * (0.35 + 1.9 * light) + vec3(0.32, 0.28, 0.52) * lip * light * 0.55;
	ac += shiver * 0.05 * sin(al * 9.0 + t * 60.0); float L = max(long_, 0.01), u = al / L; if (cut > 0.0) { float id = floor(u * 9.0); ac += (mod(id, 2.0) < 0.5 ? 1.0 : -1.0) * cut * 0.30; } float w = mix(0.62, 0.95, clamp(u, 0.0, 1.0)) * sqrt(max(0.0, 1.0 - pow(abs(u - 0.5) * 2.0, 3.0))), s = smoothstep(w + 0.10 + 0.20 * u, w - 0.05, abs(ac)) * step(0.0, u) * step(u, 1.0); if (cut > 0.0) s *= smoothstep(0.0, 0.07 * cut + 0.01, abs(fract(u * 9.0) - 0.5) * -1.0 + 0.5);
	c = mix(c, vec3(0.004, 0.002, 0.010), s * 0.93 * step(0.02, long_)); for (int i = 0; i < 8; i++) { float a = pins[i].z; if (a <= 0.0) continue; float e = length(g - pins[i].xy); c += vec3(0.72, 0.45, 1.0) * (exp(-pow((e - a * 3.0) * 6.0, 2.0)) * exp(-a * 6.0) * 0.9 + exp(-e * 7.0) * 0.35); }
	COLOR = vec4(c, dim * 0.95);
}
