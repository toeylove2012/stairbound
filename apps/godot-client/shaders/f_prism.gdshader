shader_type canvas_item;
// Total darkness; one white line that goes in, and all the colours that come out.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform vec2 src = vec2(0.0, 5.0); uniform vec2 eye = vec2(0.0); uniform float beam = 0.0; uniform float glow = 0.0; uniform float open = 0.0; uniform float fan = 0.0; uniform float reach = 0.0; uniform float dir = -1.0; uniform float veil = 0.95; uniform float flood = 0.0;
vec3 hue(float h) { return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); vec3 n = texture(noise, g * 0.10 + t * 0.01).rgb; vec2 e = g - eye; float r = length(e); vec3 c = vec3(0.006, 0.007, 0.014) + vec3(0.018, 0.020, 0.036) * n.g;
	float st = abs(fract(g.x * 0.5 + 0.5 * step(1.0, mod(g.y * 0.7, 2.0))) - 0.5), sl = abs(fract(g.y * 0.7) - 0.5), joint = smoothstep(0.49, 0.5, max(st, sl)); c += vec3(0.05, 0.055, 0.08) * glow * exp(-r * 0.55) * (1.0 - 0.6 * joint) * (0.5 + n.g);
	vec2 a = src, b = eye, d = b - a; float u = clamp(dot(g - a, d) / dot(d, d), 0.0, 1.0), q = length(g - a - d * u); float on = smoothstep(beam + 0.01, beam - 0.01, u) * step(0.001, beam); c += vec3(0.95, 0.97, 1.0) * (smoothstep(0.050, 0.018, q) + exp(-q * 5.0) * 0.30 * (0.7 + 0.6 * n.r)) * on;
	float an = atan(e.x, e.y * dir), w = max(open * 1.12, 0.012), k = an / w * 0.5 + 0.5, in_ = smoothstep(0.0, 0.03 + 0.02 / max(open, 0.05), k) * smoothstep(1.0, 0.97 - 0.02 / max(open, 0.05), k) * smoothstep(reach + 0.2, reach - 0.6, r) * smoothstep(0.2, 0.7, r);
	float z = k * 7.0, seam = smoothstep(0.5, 0.40, abs(fract(z) - 0.5)); vec3 s = mix(vec3(1.0), hue(mix(0.0, 0.80, (floor(z) + 0.5) / 7.0)), smoothstep(0.03, 0.35, open)); float ray = 0.75 + 0.55 * texture(noise, vec2(an * 1.7, r * 0.05 - t * 0.12)).g; c += s * in_ * fan * (0.18 + 0.75 * exp(-r * 0.16)) * ray * (0.45 + 0.55 * seam) * (1.0 - 0.35 * joint);
	COLOR = vec4(c + flood, dim * veil);
}
