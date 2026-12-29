shader_type canvas_item;
// A cut that is a wave: flat paint and an ink line, drawn at 24 pictures a second like a cartoon. The white edge runs round the ellipse, foam swells up behind it, then it all falls in.
// One quad is drawn behind the target (half_ = -1) and one in front (half_ = 1), so that the wave goes round him. All in units of the table.
uniform float t = 0.0; uniform vec2 size = vec2(860.0, 600.0); uniform vec2 axes = vec2(272.0, 126.0); uniform float half_ = 0.0; uniform float seed = 0.0; uniform float turn = 1.0; uniform float pen = 1.0; uniform float sweep = 0.27; uniform float fall = 0.62;
uniform vec3 foam : source_color = vec3(1.0, 1.0, 1.0); uniform vec3 rim : source_color = vec3(0.60, 0.96, 0.97); uniform vec3 mid : source_color = vec3(0.12, 0.62, 0.85); uniform vec3 deep : source_color = vec3(0.07, 0.34, 0.72); uniform vec3 dark : source_color = vec3(0.07, 0.13, 0.46); uniform vec3 ink : source_color = vec3(0.02, 0.04, 0.13); uniform vec3 thread : source_color = vec3(1.0, 0.86, 0.46);
float h1(float n) { return fract(sin(n * 91.345 + seed * 17.17) * 47453.5453); }
float n2(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); float a = i.x + i.y * 57.0; return mix(mix(h1(a), h1(a + 1.0), f.x), mix(h1(a + 57.0), h1(a + 58.0), f.x), f.y); }
vec4 over(vec4 b, vec4 a) { float o = a.a + b.a * (1.0 - a.a); return vec4((a.rgb * a.a + b.rgb * b.a * (1.0 - a.a)) / max(o, 1e-4), o); }
const float GAP = 0.80; const float A0 = 0.16;
vec2 on_arc(float s, float r) { float a = A0 + s * (TAU - GAP); return vec2(cos(a), sin(a)) * r * axes; }
float head(float x) { x = clamp(x / sweep, 0.0, 1.0); return 1.0 - (1.0 - x) * (1.0 - x); }
float passed(float s) { return sweep * (1.0 - sqrt(max(0.0, 1.0 - s))); }
void ball(vec2 p, vec2 c, float R, inout float d, inout float lit, inout vec3 near) { // one lump of foam
	if (R < 2.0) return;
	float k = length(p - c) - R; if (k < d) near = vec3((p - c) / R, R); d = min(d, k) - max(7.0 - abs(d - k), 0.0) * max(7.0 - abs(d - k), 0.0) / 28.0; lit = min(lit, length(p - c + R * vec2(0.20, 0.30)) - R * 0.80);
}
void fragment() {
	float T = floor(t * 24.0 + 0.001) / 24.0; vec2 p = (UV - 0.5) * size; if (half_ * p.y < 0.0) discard;
	p.x *= turn; float h = head(T) * 1.02; float end = smoothstep(fall, fall + 0.17, T); vec2 e = p / axes; float r = length(e);
	float ang = mod(atan(e.y, e.x) - A0, TAU); float s = ang / (TAU - GAP); float grad = length(e / axes) / max(r, 0.001); vec4 o = vec4(0.0);
	// the blade
	float w = 0.62 * pow(max(0.0, sin(PI * clamp(s, 0.0, 1.0))), 0.80) * (0.92 + 0.22 * sin(s * 9.0 + 1.0)); w *= pow(smoothstep(h, h - 0.24, s), 0.7) * (1.0 - end); w *= 1.0 - smoothstep(0.0, 1.0, end * 1.6 - s * 0.6);
	float wob = 0.020 * sin(s * 31.0 + T * 20.0) + 0.05 * (n2(vec2(s * 13.0, T * 6.0)) - 0.5); float ro = 1.0 + wob * 0.5; float v = (ro - r) / max(w, 1e-3); float px = min(ro - r, r - (ro - w)) / grad; // px: how far inside the edge
	float die_ = 1.0 - end; float hot = smoothstep(h - 0.42, h - 0.05, s) * (1.0 - smoothstep(sweep, sweep + 0.12, T));
	if (s < 1.0 && w > 0.004 && die_ > 0.12) {
		float sh = smoothstep(16.0, -4.0, abs((r - (ro - w * 0.5)) / grad - 10.0) - w * 0.5 / grad); o = vec4(ink, 0.34 * sh * (1.0 - hot)); // it throws a shadow on the stone
		float halo = exp(-max(0.0, -px) / 26.0) * hot; o = over(o, vec4(rim, 0.80 * halo * step(px, 0.0) * smoothstep(h + 0.01, h - 0.10, s) * smoothstep(0.0, 0.06, s)));
		if (px > -2.4 * pen) {
			float q = v + 0.16 * (n2(vec2(s * 7.0 - T * 2.0, v * 4.0)) - 0.5); vec3 c = q < 0.15 ? rim : q < 0.47 ? mid : q < 0.74 ? deep : dark;
			float l1 = abs(v - 0.55 - 0.05 * sin(s * 6.0)); c = mix(c, rim, step(l1, 0.035 * sin(PI * s)) * step(0.12, s)); float l2 = abs(v - 0.80 - 0.03 * sin(s * 8.0 + 2.0)); c = mix(c, mid, step(l2, 0.022) * step(0.2, s)); float l3 = abs(v - 0.31 + 0.04 * sin(s * 5.0)); c = mix(c, thread, step(l3, 0.013) * step(0.25, s) * step(s, 0.85)); // a thread of the captain's gold in the water
			c = mix(c, vec3(1.0), clamp(hot * 1.5 - v * 0.75, 0.0, 1.0)); c = mix(c, ink, (1.0 - step(2.0 * pen, px)) * (1.0 - clamp(hot * 1.6, 0.0, 1.0))); o = over(o, vec4(c, 1.0));
		}
	}
	// the foam: lumps along the outer edge, and four crests that curl over like claws
	float d = 1e4, lit = 1e4; vec3 near = vec3(0.0); float die = 1.0 - end;
	for (int c = 0; c < 8; c++) { // eight clouds of five lumps, large in the belly of the wave and small at its ends
		float f = float(c); float sc = (f + 0.25 + 0.5 * h1(f)) / 8.0 * 0.86 + 0.07; float belly = sin(PI * sc); float age = T - passed(sc) - 0.02; if (age <= 0.0) continue;
		vec2 b = on_arc(sc, 0.99); vec2 dir = normalize(b / axes / axes); vec2 tan_ = vec2(-dir.y, dir.x); vec2 mid_ = b + dir * 20.0 * (1.0 - exp(-age * 6.0)) * belly; if (length(p - mid_) > 120.0) continue;
		for (int k = 0; k < 5; k++) {
			float g = f * 5.0 + float(k) + 20.0; float late = age - 0.025 * float(k); if (late <= 0.0) continue; float pop = smoothstep(0.0, 0.12, late) * (1.0 + 0.25 * exp(-late * 10.0)); float R = (k == 0 ? 27.0 : mix(10.0, 21.0, h1(g))) * (0.45 + 0.65 * belly);
			vec2 off = k == 0 ? vec2(0.0) : tan_ * (float(k) - 2.5) * 21.0 * (0.8 + 0.4 * h1(g + 5.0)) + dir * mix(-8.0, 15.0, h1(g + 9.0)); ball(p, mid_ + off * (0.5 + 0.6 * belly) * min(1.0, 0.5 + late * 4.0), R * pop * die, d, lit, near);
		}
	}
	for (int j = 0; j < 4; j++) { // crests
		float g = float(j); float si = 0.15 + g * 0.22 + 0.05 * h1(g + 70.0); float age = T - passed(si) - 0.05; if (age <= 0.0) continue; vec2 b = on_arc(si, 1.02); if (length(p - b) > 130.0) continue; vec2 dir = normalize(b / axes / axes); vec2 tan_ = vec2(-dir.y, dir.x); float up = smoothstep(0.0, 0.20, age) * (0.8 + 0.4 * h1(g + 80.0));
		vec2 q0 = b - dir * 6.0;
		for (int k = 1; k < 7; k++) { // a claw: thick at the root, a point at the tip, bent back over the wave
			float u = float(k) / 6.0; float a = u * 2.35; vec2 q1 = b + (dir * (sin(min(a, 1.75)) * 58.0 - max(0.0, a - 1.75) * 30.0) - tan_ * (1.0 - cos(a)) * 27.0) * up; vec2 ba = q1 - q0; float f = clamp(dot(p - q0, ba) / max(dot(ba, ba), 0.01), 0.0, 1.0);
			float R = mix(17.0, 1.2, pow((float(k) - 1.0 + f) / 6.0, 0.8)) * up * die; if (R < 0.8) { q0 = q1; continue; } float z = length(p - q0 - ba * f) - R; if (z < d) near = vec3(0.0); float m = max(6.0 - abs(d - z), 0.0); d = min(d, z) - m * m / 24.0; lit = min(lit, length(p - q0 - ba * f + R * vec2(0.18, 0.28)) - R * 0.78); q0 = q1;
		}
	}
	for (int i = 0; i < 12; i++) { // drops
		float f = float(i) + 100.0; float si = h1(f) * 0.92 + 0.04; float age = T - passed(si) - 0.02; if (age <= 0.0) continue; vec2 dir = normalize(on_arc(si, 1.0)); ball(p, on_arc(si, 1.05) + dir * (18.0 + 74.0 * h1(f + 7.0)) * (1.0 - exp(-age * 4.5)) + vec2(0.0, 60.0 * age * age), mix(2.2, 5.0, h1(f + 3.0)) * die * (1.0 - 0.5 * age), d, lit, near);
	}
	if (d < 2.4 * pen && die > 0.34) {
		vec3 c = lit < 0.0 ? foam : mix(rim, foam, 0.35); vec2 cu = near.xy - vec2(0.10, 0.06); float an = atan(cu.y, cu.x); if (near.z > 9.0 && abs(length(cu) - 0.52) * near.z < 1.1 && an > -0.6 && an < 2.4) c = ink; // the curl in a lump
		if (d > -1.7 * pen) c = ink; o = over(o, vec4(c, smoothstep(2.4 * pen, 1.6 * pen, d)));
	}
	COLOR = o;
}
