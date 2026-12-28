shader_type canvas_item;
// Act one: the board goes dark and a cast-iron stove plate lies on it. A spiral stair of light is drawn on the plate: it shows the area that will be hit.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float dim = 0.0; uniform float plate = 0.0; uniform float trace = 0.0; uniform float heat = 0.0; uniform float shadow = 0.0; uniform float shock = 9.0; uniform float t = 0.0; uniform float ash = 0.0;
const float R = 4.3;
float band(float x, float c, float w) { return smoothstep(w, 0.0, abs(x - c)); }
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); float r = length(g), a = atan(g.y, g.x), k = r / R;
	vec3 n = texture(noise, g * 0.16).rgb, n2 = texture(noise, g * 0.55 + 0.3).rgb;
	float vig = 1.0 - smoothstep(2.0, 9.0, r);
	vec4 c = vec4(vec3(0.008, 0.008, 0.016), dim * mix(0.95, 0.84, vig));
	float on = plate * smoothstep(1.0, 0.985, k);
	// cast iron: dull, worn, a light from above left
	vec3 iron = vec3(0.045, 0.047, 0.058) * (0.55 + 0.9 * n.r) + vec3(0.03, 0.032, 0.04) * smoothstep(0.45, 0.9, n2.r);
	float groove = 0.0, edge = 0.0;
	for (int i = 0; i < 4; i++) { float c0 = 0.30 + float(i) * 0.17; groove = max(groove, band(k, c0, 0.014)); edge = max(edge, band(k, c0 + 0.016 * sign(sin(a + 0.7)), 0.007)); }
	float rib = pow(abs(cos(a * 12.0)), 60.0) * step(0.33, k) * step(k, 0.93); groove = max(groove, rib * 0.8);
	iron = mix(iron, vec3(0.008), groove * 0.85) + vec3(0.09, 0.085, 0.08) * edge * (0.4 + 0.6 * sin(a + 2.4));
	float rim = smoothstep(0.93, 0.945, k); iron = mix(iron, vec3(0.10, 0.095, 0.10) * (0.7 + 0.5 * n.r) * (0.65 + 0.5 * sin(a + 2.6)), rim); iron += vec3(0.16, 0.13, 0.1) * band(k, 0.945, 0.008) * (0.6 + 0.4 * sin(a + 2.6));
	// the drawing: a stair that winds outwards, twenty-seven steps, drawn step by step
	float turn = (a + PI) / TAU, glow = 0.0; vec2 q;
	for (int i = 0; i < 2; i++) {
		float s = (turn + float(i)) / 2.0, rr = mix(0.20, 0.80, s), w = 0.055 + 0.05 * s, d = (k - rr) / w; if (abs(d) > 1.25) continue;
		float st = s * 54.0, fs = fract(st), done = smoothstep(0.0, 0.03, trace * 1.05 - s);
		float side = band(abs(d), 1.0, 0.13), tread = band(fs, 0.5, 0.075 + 0.02 / k) * step(abs(d), 1.0), inside = step(abs(d), 1.0) * (0.10 + 0.22 * step(0.5, fs) * step(0.5, fract(floor(st) * 0.5 + 0.25)));
		float head = exp(-abs(trace * 1.05 - s) * 34.0) * step(abs(d), 1.1); glow += done * (max(side, tread) * 0.95 + inside * 0.5) + head * 1.2;
	}
	glow += band(k, 0.875, 0.006) * smoothstep(0.0, 0.05, trace - turn) * 0.9; glow += band(k, 0.905, 0.003) * smoothstep(0.0, 0.05, trace - (1.0 - turn)) * 0.7;
	vec3 blue = vec3(0.16, 0.5, 1.0), fire = vec3(1.0, 0.42, 0.08), ink = mix(blue, fire, smoothstep(0.30, 0.52, heat)) * (1.0 - 0.45 * exp(-pow((heat - 0.41) * 9.0, 2.0)));
	iron += ink * glow * (0.8 + 0.25 * sin(t * 9.0 + r * 3.0)) * (1.0 - ash);
	// heat under the pan, cracks when it is over
	iron += mix(vec3(0.03, 0.16, 0.5), vec3(0.95, 0.26, 0.04), heat) * exp(-r * r * 0.22) * (0.25 + heat * 0.9) * (1.0 - ash * 0.7) * (0.7 + 0.5 * n.g) * plate * step(0.01, trace);
	iron += vec3(1.0, 0.35, 0.06) * (1.0 - smoothstep(0.0, 0.16, n.b + k * 0.25)) * ash * 1.6 * (1.0 - smoothstep(0.55, 0.8, k));
	iron *= 1.0 - shadow * exp(-r * r * 0.28) * 0.9;
	float sh = exp(-pow((r - shock) * 3.2, 2.0)) * smoothstep(6.5, 1.0, shock); iron += mix(vec3(0.5, 0.75, 1.0), vec3(1.0, 0.7, 0.35), heat) * sh * 0.9;
	c = mix(c, vec4(iron, 1.0), on);
	c.rgb += ink * exp(-abs(k - 1.0) * 14.0) * 0.16 * plate * step(1.0, k) * trace * (1.0 - ash);
	COLOR = c;
}
