shader_type canvas_item;
// Act one: the board sinks into the dark and a worn iron-and-stone plate lies there. A spiral stair of light is drawn on it: the area that will be hit.
// The plate is lit by what happens above it (fire_pos, fire) and by one cold light from behind; mist drifts round it and takes the colour of the fire.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform sampler2D plate_n : filter_linear_mipmap; uniform sampler2D plate_p : filter_linear_mipmap;
uniform float dim = 0.0; uniform float plate = 0.0; uniform float trace = 0.0; uniform float heat = 0.0; uniform float shadow = 0.0; uniform float shock = 9.0; uniform float t = 0.0; uniform float ash = 0.0;
uniform vec3 fire_pos = vec3(0.0, 1.0, 0.0); uniform vec3 fire = vec3(0.0); uniform float gas = 0.0;
const float R = 4.3;
float band(float x, float c, float w) { return smoothstep(w, 0.0, abs(x - c)); }
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); float r = length(g), a = atan(g.y, g.x), k = r / R;
	vec3 n = texture(noise, g * 0.16).rgb; vec3 pw = vec3(g.x, 0.0, g.y), v = normalize(cam_pos - pw);
	float warm = smoothstep(0.30, 0.52, heat); vec3 ink = mix(vec3(0.16, 0.5, 1.0), vec3(1.0, 0.42, 0.08), warm) * (1.0 - 0.45 * exp(-pow((heat - 0.41) * 9.0, 2.0)));
	// --- mist round the plate
	float m1 = texture(noise, g * vec2(0.055, 0.075) + vec2(t * 0.012, -t * 0.006)).g, m2 = texture(noise, g * vec2(0.12, 0.17) + vec2(-t * 0.021, t * 0.010) + m1 * 0.35).r, mist = smoothstep(0.30, 0.85, m1 * 0.62 + m2 * 0.5);
	vec4 c = vec4(vec3(0.010, 0.012, 0.022), dim * 0.90); float far = smoothstep(0.93, 1.35, k);
	vec3 fog = vec3(0.055, 0.066, 0.105) * mist * (0.35 + 0.65 * far) + fire * mist * 0.42 * exp(-max(0.0, r - 3.0) * 0.36);
	// --- the plate
	vec2 pu = g / 10.0 + 0.5; vec4 pt = texture(plate_n, pu); float pol = texture(plate_p, pu).r, on = plate * smoothstep(1.004, 0.992, k);
	vec2 nx = pt.xy * 2.0 - 1.0; vec3 nn = normalize(vec3(nx.x, sqrt(max(0.05, 1.0 - dot(nx, nx))), nx.y)), alb = mix(vec3(0.085, 0.080, 0.085), vec3(0.30, 0.285, 0.29), pt.z * pt.z); alb *= mix(vec3(1.0), vec3(1.05, 0.96, 0.88), n.g);
	vec3 lc = normalize(vec3(-0.45, 0.62, -0.62)), hc = normalize(lc + v); vec3 iron = alb * (vec3(0.05, 0.055, 0.075) + vec3(0.34, 0.42, 0.62) * max(dot(nn, lc), 0.0) * 0.62) + vec3(0.42, 0.52, 0.72) * pow(max(dot(nn, hc), 0.0), mix(14.0, 60.0, pol)) * (0.06 + 0.34 * pol);
	vec3 fv = fire_pos - pw; float fd = dot(fv, fv); fv = normalize(fv); vec3 hf = normalize(fv + v); float fall = 1.0 / (1.0 + fd * 0.17);
	iron += alb * fire * max(dot(nn, fv) * 0.85 + 0.15, 0.0) * fall * 5.2 + fire * pow(max(dot(nn, hf), 0.0), mix(9.0, 42.0, pol)) * (0.10 + 0.75 * pol) * fall * 2.0;
	// light on the rim from the lamps that stand there
	float la = a * 8.0 / TAU - 0.5, ld = abs(la - floor(la + 0.5)) * TAU * r / 8.0; iron += alb * mix(vec3(0.25, 0.55, 1.0), vec3(1.0, 0.5, 0.15), warm) * exp(-ld * ld * 1.6 - pow((r - 4.1) * 1.25, 2.0)) * gas * 1.5 * (0.85 + 0.15 * sin(t * 11.0 + floor(la + 0.5) * 2.0));
	iron *= 0.35 + 0.65 * smoothstep(1.10, 0.75, k * (1.0 + 0.12 * (n.g - 0.5)));
	// --- the drawing: twenty-seven steps winding outwards, between fine lines
	float turn = (a + PI) / TAU, glow = 0.0, fine = 0.0;
	for (int i = 0; i < 2; i++) {
		float s = (turn + float(i)) / 2.0, rr = mix(0.20, 0.80, s), w = 0.050 + 0.045 * s, d = (k - rr) / w; if (abs(d) > 1.6) continue;
		float st = s * 54.0, fs = fract(st), done = smoothstep(0.0, 0.03, trace * 1.05 - s), ends = smoothstep(0.0, 0.03, s) * smoothstep(1.0, 0.97, s);
		float side = band(abs(d), 1.0, 0.085) + 0.45 * band(abs(d), 1.22, 0.05), tread = band(fs, 0.5, 0.045 + 0.012 / k) * step(abs(d), 1.0), inside = step(abs(d), 1.0) * (0.05 + 0.13 * step(0.5, fs) * step(0.5, fract(floor(st) * 0.5 + 0.25)));
		fine += done * ends * band(fract(s * 216.0), 0.5, 0.12) * band(abs(d), 1.36, 0.10) * 0.55;
		float head = exp(-abs(trace * 1.05 - s) * 34.0) * step(abs(d), 1.1) * step(0.01, trace) * step(trace, 0.99); glow += (done * (max(side, tread) * 0.95 + inside * 0.5) + head * 1.2) * ends;
	}
	float go = smoothstep(0.0, 0.05, trace - turn), go2 = smoothstep(0.0, 0.05, trace - (1.0 - turn));
	fine += band(k, 0.878, 0.0035) * go + band(k, 0.898, 0.0022) * go2 * 0.8 + band(k, 0.888, 0.006) * step(0.5, fract(turn * 120.0)) * go * 0.45 + band(k, 0.15, 0.0045) * go + band(k, 0.165, 0.002) * go2;
	float star = 0.0; for (int i = 0; i < 3; i++) { float aa = a + float(i) * TAU / 9.0 + t * 0.05; star = max(star, band(abs(k * cos(mod(aa, TAU / 3.0) - TAU / 6.0)), 0.072, 0.0032) * step(k, 0.148)); } fine += star * go2;
	float worn = 0.62 + 0.55 * texture(noise, g * 0.8).r - 0.35 * smoothstep(0.55, 0.30, pt.z); glow *= worn; fine *= 0.8 + 0.3 * worn;
	iron += ink * (glow * (0.78 + 0.16 * sin(t * 9.0 + r * 3.0)) + fine * 0.95) * (1.0 - ash);
	// --- a scorched, cracked middle when it is over; the shadow and the shock wave of the pan
	float bed = 1.0 - smoothstep(0.0, 0.10, n.b + k * 0.22); iron = mix(iron, iron * 0.35, ash * smoothstep(0.75, 0.2, k) * 0.8) + vec3(1.0, 0.33, 0.05) * bed * ash * 1.3 * smoothstep(0.75, 0.5, k) * (0.7 + 0.3 * sin(t * 6.0 + r * 4.0));
	iron *= 1.0 - shadow * exp(-r * r * 0.30) * 0.86;
	float ring = r - shock, sh = exp(-pow(ring * 5.5, 2.0)) * smoothstep(6.0, 1.5, shock), dust = smoothstep(-1.5, 0.0, ring) * smoothstep(0.12, 0.0, ring) * smoothstep(5.6, 1.5, shock); iron += (mix(vec3(0.45, 0.7, 1.0), vec3(1.0, 0.68, 0.34), warm)) * (sh * 0.55 + dust * 0.16 * texture(noise, vec2(a * 1.6, r * 0.35 - shock * 0.2)).r);
	iron += fog * 0.55 * smoothstep(0.35, 1.0, k);
	c.rgb = c.rgb + fog; c = mix(c, vec4(iron, 1.0), on); c.rgb += ink * exp(-abs(k - 1.0) * 9.0) * 0.07 * plate * step(1.0, k) * trace * (1.0 - ash);
	COLOR = c;
}
