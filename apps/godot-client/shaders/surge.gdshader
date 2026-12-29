shader_type canvas_item;
// The great wave that stands up behind the target and curls over him: one thick stroke that grows along a curve, striped in flat blues, with an ink line, foam on its lip and claws at its tip. (24 pictures a second, like tide.gdshader)
uniform float t = 0.0; uniform vec2 size = vec2(900.0, 760.0); uniform float turn = 1.0; uniform float pen = 1.6; uniform float seed = 5.0; uniform float rise = 0.26; uniform float fall = 0.62;
uniform vec3 foam : source_color = vec3(1.0); uniform vec3 rim : source_color = vec3(0.60, 0.96, 0.97); uniform vec3 mid : source_color = vec3(0.12, 0.62, 0.85); uniform vec3 deep : source_color = vec3(0.07, 0.34, 0.72); uniform vec3 dark : source_color = vec3(0.07, 0.13, 0.46); uniform vec3 ink : source_color = vec3(0.02, 0.04, 0.13); uniform vec3 thread : source_color = vec3(1.0, 0.86, 0.46);
float h1(float n) { return fract(sin(n * 91.345 + seed * 17.17) * 47453.5453); }
vec4 over(vec4 b, vec4 a) { float o = a.a + b.a * (1.0 - a.a); return vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / max(o, 1e-4), o); }
vec2 spine(float u) { // from the foot on the left, up, over, and down in front
	vec2 a = vec2(-215.0, 330.0), b = vec2(-350.0, -120.0), c = vec2(20.0, -430.0), d = vec2(238.0, -40.0); float v = 1.0 - u; return v * v * v * a + 3.0 * v * v * u * b + 3.0 * v * u * u * c + u * u * u * d;
}
float thick(float u) { return mix(118.0, 14.0, pow(u, 0.85)); }
void ball(vec2 p, vec2 c, float R, inout float d, inout float lit, inout vec3 near) {
	if (R < 2.0) return; float k = length(p - c) - R; if (k < d) near = vec3((p - c) / R, R); float m = max(8.0 - abs(d - k), 0.0); d = min(d, k) - m * m / 32.0; lit = min(lit, length(p - c + R * vec2(0.20, 0.30)) - R * 0.80);
}
void fragment() {
	float T = floor(t * 24.0 + 0.001) / 24.0; vec2 p = (UV - 0.5) * size; p.x *= turn; float x = clamp(T / rise, 0.0, 1.0); float h = 1.0 - (1.0 - x) * (1.0 - x); float end = smoothstep(fall, fall + 0.20, T); float die = 1.0 - end; vec4 o = vec4(0.0);
	float best = 1e5, bu = 0.0, side_ = 0.0; vec2 q0 = spine(0.0);
	for (int i = 1; i <= 16; i++) { float u1 = float(i) / 16.0 * h; vec2 q1 = spine(u1); vec2 ba = q1 - q0; float f = clamp(dot(p - q0, ba) / max(dot(ba, ba), 0.01), 0.0, 1.0); vec2 r = p - q0 - ba * f; float u = u1 - h / 16.0 * (1.0 - f); float R = thick(u / max(h, 0.05)) * die * smoothstep(0.0, 0.25, x); float k = length(r) - R; if (k < best) { best = k; bu = u; side_ = sign(ba.x * r.y - ba.y * r.x) * length(r) / max(R, 1.0); } q0 = q1; }
	float foot = smoothstep(330.0, 250.0, p.y); // it stands in the table, not on it
	if (best < 2.6 * pen && die > 0.18) {
		float v = side_ * 0.5 + 0.5; float q = v + 0.035 * sin(bu * 26.0 - T * 14.0) + 0.02 * sin(bu * 61.0 + v * 9.0); vec3 c = q < 0.16 ? rim : q < 0.36 ? mid : q < 0.60 ? deep : q < 0.84 ? dark : deep;
		for (int i = 0; i < 5; i++) { float at = 0.20 + 0.155 * float(i) + 0.022 * sin(bu * 11.0 + float(i) * 2.0); float wd = (0.013 + 0.010 * h1(float(i))) * smoothstep(0.02, 0.20, bu) ; vec3 lc = i == 1 ? thread : i == 4 ? mid : rim; c = mix(c, lc, step(abs(v - at), wd) * step(h1(float(i) + 30.0) * 0.25, bu)); }
		c = mix(c, vec3(1.0), (1.0 - smoothstep(rise, rise + 0.10, T)) * smoothstep(h - 0.45, h, bu) * 0.9); if (best > -2.8 * pen) c = ink; o = over(o, vec4(c, smoothstep(2.6 * pen, 1.8 * pen, best) * foot));
	}
	float d = 1e4, lit = 1e4; vec3 near = vec3(0.0);
	for (int i = 0; i < 20; i++) { // foam along the lip
		float f = float(i); float u = mix(0.42, 1.0, (f + 0.5 * h1(f)) / 20.0); if (u > h) continue; float age = T - rise * (1.0 - sqrt(max(0.0, 1.0 - u))); float pop = smoothstep(0.0, 0.13, age) * (1.0 + 0.25 * exp(-age * 9.0)); vec2 a = spine(u), b = spine(u + 0.02); vec2 n = normalize(vec2(-(b - a).y, (b - a).x)); vec2 c = a + n * thick(u) * (0.86 + 0.30 * h1(f + 5.0)); ball(p, c, mix(14.0, 38.0, h1(f + 11.0)) * mix(0.75, 1.15, u) * pop * die, d, lit, near);
	}
	for (int j = 0; j < 7; j++) { // claws at the tip
		float g = float(j); float u = mix(0.66, 1.0, g / 6.0); if (u > h) continue; float up = smoothstep(0.0, 0.16, T - rise * (1.0 - sqrt(max(0.0, 1.0 - u))) - 0.03) * (0.75 + 0.5 * h1(g + 50.0)); vec2 a = spine(u), b = spine(u + 0.02); vec2 go = normalize(b - a); vec2 n = vec2(-go.y, go.x); vec2 s0 = a + n * thick(u) * 0.9; vec2 z0 = s0;
		for (int k = 1; k < 6; k++) { float w = float(k) / 5.0; float an = w * 2.0; vec2 z1 = s0 + (n * sin(an) * 58.0 + go * (1.0 - cos(an)) * 40.0) * up; vec2 ba = z1 - z0; float f = clamp(dot(p - z0, ba) / max(dot(ba, ba), 0.01), 0.0, 1.0); float R = mix(20.0, 1.4, (float(k) - 1.0 + f) / 5.0) * up * die; if (R > 0.8) { float z = length(p - z0 - ba * f) - R; if (z < d) near = vec3(0.0); float m = max(7.0 - abs(d - z), 0.0); d = min(d, z) - m * m / 28.0; lit = min(lit, length(p - z0 - ba * f + R * vec2(0.18, 0.28)) - R * 0.78); } z0 = z1; }
	}
	for (int i = 0; i < 9; i++) { // where it breaks out of the stone
		float f = float(i); float pop = smoothstep(0.0, 0.10, T - 0.012 * f); ball(p, vec2(-215.0 + (f - 4.0) * 40.0, 262.0 - 16.0 * h1(f + 61.0)), mix(26.0, 50.0, h1(f + 60.0)) * pop * die, d, lit, near);
	}
	for (int i = 0; i < 14; i++) { float f = float(i) + 100.0; float age = T - 0.10 - 0.10 * h1(f); if (age <= 0.0) continue; vec2 v = vec2(mix(-120.0, 420.0, h1(f + 1.0)), mix(-420.0, -120.0, h1(f + 2.0))); ball(p, spine(mix(0.4, 0.95, h1(f + 3.0))) + v * age + vec2(0.0, 520.0 * age * age), mix(2.6, 7.0, h1(f + 4.0)) * die, d, lit, near); }
	if (d < 2.4 * pen && die > 0.34) { vec3 c = lit < 0.0 ? foam : mix(rim, foam, 0.35); vec2 cu = near.xy - vec2(0.10, 0.06); float an = atan(cu.y, cu.x); if (near.z > 11.0 && abs(length(cu) - 0.52) * near.z < 1.2 && an > -0.6 && an < 2.4) c = ink; if (d > -1.8 * pen) c = ink; o = over(o, vec4(c, smoothstep(2.4 * pen, 1.6 * pen, d))); }
	COLOR = o;
}
