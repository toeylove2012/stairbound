shader_type canvas_item;
// What a minion can do is seen on its body, not read from a badge. mode 0: poison drips from it; 1: it drinks life; 2: a film of facets throws spells back; 3: arcane stars go round it (Spell Damage)
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform int mode = 0; uniform float seed = 0.0; uniform float many = 1.0; uniform bool front = true; const vec2 SIZE = vec2(250.0, 250.0); const vec2 RIM = vec2(60.0, 78.0);
float h1(float x) { return fract(sin(x * 91.7) * 4375.5); }
vec4 over(vec4 a, vec4 b) { float o = b.a + a.a * (1.0 - b.a); return vec4((b.rgb * b.a + a.rgb * a.a * (1.0 - b.a)) / max(o, 1e-4), o); }
void fragment() {
	vec2 p = (UV - 0.5) * SIZE; vec2 q = p / RIM; float l = length(q), a = atan(q.y, q.x); float d = (l - 1.0) / max(length(q / RIM) / max(l, 1e-3), 1e-4); vec4 o = vec4(0.0); float t = TIME + seed * 7.0;
	if (mode == 0) { // slime: a wet band on the lower rim, drops that grow, hang and fall, small bubbles
		float low = smoothstep(-0.75, 0.35, q.y); float n = texture(noise, vec2(a * 0.35 + seed, t * 0.03)).r; float band = 5.0 + 9.0 * n;
		float ooze = smoothstep(band, band - 2.5, abs(d - 1.0)) * low; float drip = 0.0;
		for (int i = 0; i < 6; i++) { float k = float(i), x = -46.0 + k * 18.5 + 6.0 * h1(k + seed), ph = fract(t * (0.16 + 0.10 * h1(k + 3.0 + seed)) + h1(k + 9.0)); float top = RIM.y * sqrt(max(0.0, 1.0 - x * x / (RIM.x * RIM.x))); float len = 26.0 * smoothstep(0.0, 0.6, ph) * (0.5 + 0.5 * h1(k + 5.0)); float y = p.y - top;
			drip = max(drip, smoothstep(1.0, 0.0, abs(p.x - x) - 3.6 * (1.0 - 0.45 * clamp(y / max(len, 1.0), 0.0, 1.0)) * step(y, len) + 9.0 * step(len, y) + 9.0 * step(y, -4.0)) * (1.0 - smoothstep(0.6, 0.72, ph))); vec2 b = vec2(x, top + len + 46.0 * pow(max(0.0, ph - 0.6) / 0.4, 2.0)); drip = max(drip, smoothstep(1.2, -0.6, length((p - b) * vec2(1.0, 0.82)) - 4.6) * smoothstep(0.02, 0.2, ph) * (1.0 - smoothstep(0.9, 1.0, ph))); }
		float s = max(ooze, drip); vec3 c = mix(vec3(0.05, 0.22, 0.02), vec3(0.42, 0.95, 0.12), clamp(0.25 + n * 0.9 - 0.02 * d, 0.0, 1.0)); c += vec3(0.7, 0.9, 0.4) * smoothstep(0.62, 0.8, texture(noise, vec2(a * 0.9, d * 0.03 + 0.2)).g) * 0.6; o = vec4(c, s);
		float mist = exp(-pow((d - 9.0) / 13.0, 2.0)) * low * (0.25 + 0.55 * texture(noise, vec2(p.x * 0.006, p.y * 0.006 - t * 0.05)).r); o = over(vec4(0.30, 0.52, 0.03, mist * 0.7), o); o = over(vec4(0.42, 0.72, 0.04, exp(-pow(d / 6.0, 2.0)) * 0.7 * low), o);
		for (int i = 0; i < 5; i++) { float k = float(i) + 20.0, ph = fract(t * (0.22 + 0.12 * h1(k)) + h1(k + 1.0)); vec2 b = vec2((h1(k + 2.0) - 0.5) * 120.0 + 4.0 * sin(t * 3.0 + k), 74.0 - 74.0 * ph); float r = 3.0 + 3.0 * h1(k + 4.0); float e = length(p - b) - r; float g = smoothstep(1.4, 0.0, abs(e)) * 0.95 + smoothstep(0.0, -r, e) * 0.35; o = over(o, vec4(0.62, 1.0, 0.3, g * sin(ph * PI) * step(length(b / RIM), 9.0))); }
	} else if (mode == 1) { // life runs into it: red threads from outside towards the rim, and the rim beats like a heart
		float beat = pow(max(0.0, sin(t * 3.1)), 10.0) + 0.7 * pow(max(0.0, sin(t * 3.1 - 0.75)), 14.0); float w1 = a / TAU + 0.012 * sin(d * 0.16 + t * 2.0 + a * 3.0); float n = texture(noise, vec2(w1 * 5.0, d * 0.010 + t * 0.26)).r; float n2 = texture(noise, vec2(w1 * 9.0 + seed, d * 0.014 + t * 0.38)).g;
		float out_ = smoothstep(-4.0, 2.0, d) * pow(1.0 - smoothstep(4.0, 38.0, d), 1.4); float th = smoothstep(0.50, 0.66, n) * out_ * 0.8 + smoothstep(0.52, 0.68, n2) * out_; float rim = exp(-pow((d + 1.0) / (5.0 + 5.0 * beat), 2.0)) * (0.55 + 0.75 * beat);
		vec3 c = mix(vec3(0.42, 0.0, 0.05), vec3(1.0, 0.16, 0.24), clamp(th + beat * 0.6, 0.0, 1.0)); o = vec4(c, clamp(th * 0.95 + rim, 0.0, 0.95));
	} else if (mode == 2) { // facets of violet glass that light up one after the other
		float seg = 14.0, k = floor(a / TAU * seg + 0.5), f = abs(fract(a / TAU * seg + 0.5) - 0.5) * 2.0; float edge = 6.0 + 12.0 * pow(f, 1.6); float in_ = smoothstep(1.2, -0.6, d - edge) * smoothstep(-13.0, -8.0, d); float line = smoothstep(1.7, 0.2, abs(d - edge)) + smoothstep(0.90, 1.0, f) * in_ * 0.8; float lit = pow(0.5 + 0.5 * sin(t * 2.0 - k * 1.35), 6.0); float glint = smoothstep(9.0, 0.0, abs(p.x + p.y * 0.55 - mod(t * 95.0, 620.0) + 210.0));
		o = vec4(mix(vec3(0.34, 0.16, 0.78), vec3(0.88, 0.76, 1.0), clamp(line * 0.75 + lit * 0.45 + glint, 0.0, 1.0)), clamp(in_ * (0.40 + 0.35 * lit + 0.45 * glint) + line * 0.9, 0.0, 1.0));
	} else { // stars with a tail, near ones over it, far ones behind it
		for (int i = 0; i < 4; i++) { if (float(i) >= many) break; float g = t * 1.5 + float(i) * TAU / many; float tilt = i % 2 == 0 ? 0.28 : -0.24; for (int j = 0; j < 9; j++) { float u = g - float(j) * 0.075; bool near = sin(u) > 0.0; if (near != front) continue; vec2 c = vec2(cos(u) * 86.0, sin(u) * 30.0 + (i % 2 == 0 ? -8.0 : 8.0)); c = vec2(cos(tilt) * c.x - sin(tilt) * c.y, sin(tilt) * c.x + cos(tilt) * c.y); vec2 e = abs(p - c); float s = j == 0 ? 1.0 : 0.0; float core = exp(-dot(e, e) / (j == 0 ? 26.0 : 13.0 - float(j))); float ray = s * (exp(-e.x * 0.9 - e.y * 0.13) + exp(-e.y * 0.9 - e.x * 0.13)); float f = 1.0 - float(j) / 9.0; o = over(o, vec4(mix(vec3(0.16, 0.38, 1.0), vec3(0.88, 0.96, 1.0), clamp(core * 1.2 + ray, 0.0, 1.0) * f), clamp((core * 1.3 + ray) * f + s * exp(-dot(e, e) / 150.0) * 0.55, 0.0, 1.0))); } }
	}
	COLOR = vec4(o.rgb, o.a * COLOR.a);
}
