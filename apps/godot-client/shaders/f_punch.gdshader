shader_type canvas_item;
// Sand of a training ground at dusk; the ground sinks under the weight and breaks when the blow goes through it.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform vec2 who = vec2(0.0); uniform float load = 0.0; uniform float crack = 0.0; uniform float shock = 99.0; uniform float shade = 0.0; uniform vec3 aura = vec3(0.3, 0.6, 1.0);
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)), q = g - who; float r = length(q), a = atan(q.y, q.x); vec3 n = texture(noise, g * 0.16).rgb, m = texture(noise, g * vec2(0.9, 0.6)).rgb;
	float rake = 0.5 + 0.5 * sin((r + (n.r - 0.5) * 0.5) * 17.0); vec3 c = mix(vec3(0.055, 0.034, 0.030), vec3(0.135, 0.082, 0.056), n.g * 0.6 + m.g * 0.5); c *= 0.78 + 0.35 * rake * smoothstep(6.5, 1.0, r); c *= 0.45 + 2.3 * exp(-r * r * 0.050);
	c += aura * load * (0.30 * exp(-pow((r - 2.2 - 0.05 * sin(a * 9.0 + t * 6.0)) * 3.2, 2.0)) + 0.16 * exp(-r * 0.8)); c *= 1.0 - shade * 0.75 * smoothstep(1.9, 0.2, r);
	float k = 0.0; for (int i = 0; i < 2; i++) { float w = TAU / (i == 0 ? 9.0 : 6.0), b = a + float(i) * 0.4 + (texture(noise, vec2(r * 0.09, float(i) * 0.31)).r - 0.5) * 1.5, id = floor(b / w), len = crack * (3.0 + 4.5 * fract(sin(id * 57.3 + float(i)) * 911.3)); float d = abs((b / w - id - 0.5) * w) * r; k = max(k, smoothstep(0.13 * (1.0 - r / max(len, 0.01)) + 0.012, 0.0, d) * step(r, len)); }
	float hole = smoothstep(0.95, 0.70, r + (n.r - 0.5) * 0.6) * step(0.001, crack); k = max(k, hole); c = mix(c, vec3(0.012, 0.007, 0.008), k); c += vec3(1.0, 0.55, 0.18) * k * crack * exp(-r * 0.65) * 0.55 * load;
	float s = exp(-pow((r - shock) * 2.4, 2.0)) * smoothstep(9.0, 2.0, shock); c += vec3(1.0, 0.80, 0.55) * s * (0.25 + 0.35 * m.g); COLOR = vec4(c, dim * 0.95);
}
