shader_type canvas_item;
// Golden "living art", from the web game (goldenCardShader.js): the painting itself never moves; only fire, magic and light IN it flow along their own brush strokes, and one quiet
// weather per picture passes behind the figure (golden-kinds.json). What is near, what is light and which way it streams comes from a small map (tools/make_motion_maps.py). No extra art.
// `whole`: UV already is the place in the picture (a card); else it is the place in the frame (a minion, cut to its oval). burn, flash, lightup, dark: as in card.gdshader
#include "res://shaders/night.gdshaderinc"
uniform sampler2D noise : repeat_enable; uniform sampler2D art : filter_linear_mipmap, repeat_disable; uniform sampler2D map : filter_linear, repeat_disable;
uniform float burn = 0.0; uniform float flash = 0.0; uniform vec3 lightup = vec3(0.0); uniform bool oval = true; uniform bool cut = false; uniform sampler2D window; uniform vec3 tone = vec3(1.0); uniform float pale = 0.0; uniform vec2 crop = vec2(0.45, 0.78); uniform vec2 mid = vec2(0.5, 0.5); uniform float dark = 0.0;
uniform bool whole = false; uniform int kind = 0; uniform vec3 tint = vec3(1.0, 0.82, 0.42); uniform float seed = 0.0; uniform float aspect = 1.0;
float hs(vec2 p) { p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
vec2 hs2(vec2 p) { return vec2(hs(p), hs(p + 17.7)); }
float ns(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(hs(i), hs(i + vec2(1.0, 0.0)), f.x), mix(hs(i + vec2(0.0, 1.0)), hs(i + vec2(1.0, 1.0)), f.x), f.y); }
float fbm(vec2 p) { return ns(p) * 0.55 + ns(p * 2.1 + 5.2) * 0.3 + ns(p * 4.3 + 9.1) * 0.15; }
vec3 pic(vec2 a) { a = clamp(a, 0.002, 0.998); return texture(art, vec2(a.x, 1.0 - a.y)).rgb; } // up is up here, as in the web game
vec3 flow_at(vec2 a) { a = clamp(a, 0.01, 0.99); return texture(map, vec2(a.x * 0.5, 1.0 - a.y)).rgb; }
vec3 deep_at(vec2 a) { a = clamp(a, 0.01, 0.99); return texture(map, vec2(0.5 + a.x * 0.5, 1.0 - a.y)).rgb; }
float specks(vec2 q, float n, vec2 v, float sway, float size, float keep, float t, float k) { // soft specks in a drifting grid
	vec2 g = q * n - v * t; g.x += sin(g.y * 0.9 + k * 3.0 + t * 0.7) * sway; vec2 c = floor(g), h = hs2(c + k * 31.0); if (hs(c + k * 7.0 + 3.3) > keep) return 0.0;
	vec2 d = fract(g) - (0.25 + 0.5 * h); float r = size * (0.5 + 0.9 * h.y), tw = 0.55 + 0.45 * sin(t * (2.0 + 4.0 * h.x) + h.y * 40.0); float l = length(d); return (smoothstep(r, r * 0.25, l) + 0.35 * smoothstep(r * 3.2, 0.0, l)) * tw;
}
float bolt(vec2 q, float x, float k) { float y = q.y * 5.0; float w = (ns(vec2(y, k)) - 0.5) * 0.34 + (ns(vec2(y * 3.1, k + 4.0)) - 0.5) * 0.12 + (ns(vec2(y * 9.0, k + 8.0)) - 0.5) * 0.035; float d = abs(q.x - x - w); return 0.0035 / (d + 0.0035) + 0.018 / (d + 0.05) * 0.5; }
vec3 living(vec2 a, vec2 uv, vec2 scale) { // a: place in the picture, uv: place in the frame, both with y up
	float t = TIME + seed * 13.0, s = seed; vec2 q = vec2(uv.x, uv.y * aspect); vec3 F = flow_at(a), D = deep_at(a); float d = D.r, L = D.g, back = 1.0 - smoothstep(0.3, 0.65, d); vec2 dir = vec2(F.r - 0.5, 0.5 - F.g) * 2.0; vec3 base = pic(a), c = base;
	float m = smoothstep(0.16, 0.5, L) * (1.0 - 0.6 * d); // energy: in place, only inside the light
	if (m > 0.01) { float up = kind == 1 ? 1.5 : 0.8; vec2 w = a * vec2(15.0, 11.0) - dir * t * up; vec2 off = (dir * (ns(w) - 0.5) * 1.5 + vec2(-dir.y, dir.x) * (ns(w * 1.6 + 7.0) - 0.5)) * 0.02 * m; vec2 px = scale * 0.0035, b = a + off; vec3 e = pic(b); e += (e * 4.0 - pic(b + vec2(px.x, 0.0)) - pic(b - vec2(px.x, 0.0)) - pic(b + vec2(0.0, px.y)) - pic(b - vec2(0.0, px.y))) * 0.16; c = mix(c, clamp(e, 0.0, 1.0), smoothstep(0.0, 0.05, m)); }
	float gain = kind == 2 || kind == 7 ? 0.35 : kind == 0 ? 0.45 : 0.75, breathe = 0.5 + 0.5 * sin(t * 0.9 + s * 5.0), run = smoothstep(0.5, 0.86, ns(a * 7.0 - dir * t * 0.7 + s)); c += base * L * gain * (1.0 - 0.6 * d) * (0.12 * breathe + 0.6 * run); // a slow glow along the strokes
	vec3 add = vec3(0.0); float P = 0.0;
	if (kind == 1) { P = specks(q, 8.0, vec2(0.12, 0.85), 0.3, 0.07, 0.36, t, 1.0) * back + specks(q, 5.0, vec2(0.1, 0.7), 0.35, 0.05, 0.2, t, 3.0) * (0.35 + 0.65 * back); add = mix(vec3(1.0, 0.36, 0.07), vec3(1.0, 0.85, 0.45), clamp(P, 0.0, 1.0)) * P; }
	else if (kind == 2) { P = specks(q, 11.0, vec2(-0.35, -0.75), 0.4, 0.1, 0.36, t, 1.0) * 0.6 * back + specks(q, 6.0, vec2(-0.25, -0.55), 0.4, 0.075, 0.26, t, 2.0) * (0.3 + 0.7 * back); add = vec3(0.92, 0.97, 1.0) * P * 0.85; }
	else if (kind == 3) { float beat = floor(t * 0.3 + s), u = fract(t * 0.3 + s) / 0.3, on = exp(-u * 5.0) * smoothstep(0.0, 0.05, u); add = tint * bolt(q, 0.12 + 0.76 * hs(vec2(beat, s + 3.0)), beat + s) * on * back * 0.7 + tint * base * L * on * 0.8; P = specks(q, 8.0, vec2(0.15, 0.25), 0.4, 0.05, 0.3, t, 1.0); add += tint * P * 0.7; }
	else if (kind == 4) { vec2 e = q - vec2(0.72, aspect * 1.25); float an = atan(e.x, -e.y), ray = smoothstep(0.45, 0.95, ns(vec2(an * 9.0 + t * 0.05, s))); add = vec3(1.0, 0.9, 0.62) * ray * (0.16 + 0.05 * breathe) * smoothstep(0.0, 1.0, uv.y) * back; P = specks(q, 7.0, vec2(0.05, 0.22), 0.3, 0.055, 0.38, t, 1.0) * (0.3 + 0.7 * back); add += tint * P; }
	else if (kind == 5 || kind == 6) { float fog = smoothstep(0.42, 0.8, fbm(q * 2.6 + vec2(t * 0.05, -t * 0.03))) * smoothstep(0.42, 0.0, uv.y) * 0.42 * back; c = mix(c, tint * vec3(0.4, 0.34, 0.44), fog); P = specks(q, 7.0, vec2(0.08, 0.4), 0.45, kind == 6 ? 0.085 : 0.06, 0.34, t, 1.0) * (0.25 + 0.75 * back); add = tint * P * 0.9; }
	else if (kind == 7) { for (int i = 0; i < 4; i++) { float n = float(i) + s * 3.0, sp = 0.05 + 0.05 * hs(vec2(n, 1.0)), x = fract(t * sp + hs(vec2(n, 2.0))) * 1.3 - 0.15, y = (fract(hs(vec2(n, 3.0)) - t * sp * 0.5) + 0.05 * sin(t * 0.7 + n * 5.0)) * aspect; vec2 l = q - vec2(x, y);
		float an = sin(t * 0.6 + n * 2.0) * 1.2 + n, tip = 0.35 + 0.65 * abs(sin(t * 0.8 + n * 3.0)), big = 0.65 + 0.4 * hs(vec2(n, 6.0)); l = mat2(vec2(cos(an), -sin(an)), vec2(sin(an), cos(an))) * l / big; l.y /= tip; float lf = smoothstep(0.034, 0.03, length(vec2(abs(l.y) + 0.018, l.x))) * 0.92 * (i == 0 ? 1.0 : back); c = mix(c, clamp(tint * (0.5 + 0.45 * hs(vec2(n, 5.0)) + 0.25 * smoothstep(0.004, 0.0, abs(l.y)) + 6.0 * l.y), 0.0, 1.0), lf); } }
	else { P = specks(q, 7.0, vec2(0.06, 0.2), 0.35, 0.05, 0.36, t, 1.0) * (0.3 + 0.7 * back); add = tint * P; }
	c += add * (1.0 - base * 0.5);
	float pos = fract(t / 6.0 + s * 0.37) * 3.6 - 0.9, diag = (uv.x + (1.0 - uv.y) * 0.55) / 1.55, gd = abs(diag - pos); return c + vec3(1.0, 0.86, 0.5) * ((1.0 - smoothstep(0.0, 0.016, gd)) * 0.32 + (1.0 - smoothstep(0.0, 0.10, gd)) * 0.13) * (0.35 + 0.65 * dot(base, vec3(0.3, 0.6, 0.1))); // the gold glint
}
void fragment() {
	vec2 a = whole ? UV : mid + (UV - 0.5) * crop; vec2 f = (a - mid) / crop + 0.5; vec4 c = vec4(living(vec2(a.x, 1.0 - a.y), vec2(f.x, 1.0 - f.y), crop), 1.0); if (lamp > 0.0) c.rgb = night(c.rgb, whole ? clamp(f, 0.0, 1.0) : UV, 0.8); if (cut) c.a = texture(window, UV).a; else if (oval) c.a = smoothstep(1.0, 0.96, length((UV - 0.5) * 2.0)); c.rgb = mix(c.rgb, vec3(dot(c.rgb, vec3(0.3, 0.55, 0.15))), pale) * tone;
	c.rgb *= 1.0 - dark * 0.62; c.rgb = c.rgb * (1.0 + lightup * 2.0) + lightup * 0.10 * c.a; c.rgb = mix(c.rgb, vec3(1.0, 0.95, 0.85), flash);
	float n = texture(noise, UV * 0.7).r * 0.7 + UV.y * 0.5, e = burn * 1.35; float eaten = smoothstep(e - 0.02, e + 0.02, 1.2 - n); c.rgb += vec3(1.0, 0.4, 0.06) * smoothstep(0.16, 0.0, abs(1.2 - n - e)) * step(0.001, burn) * 1.6; c.a *= eaten; COLOR = vec4(c.rgb, c.a * COLOR.a);
}
