shader_type canvas_item;
// Still water where the table was. It holds the picture of a low sun; every step, every dash and the first leaf write on it.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float dim = 0.0; uniform float plate = 0.0; uniform float t = 0.0; uniform float rise = 0.0; uniform float aura = 0.0; uniform vec2 from = vec2(0.0); uniform float reach = 0.0; uniform float flash = 0.0;
uniform vec4 rip[8]; uniform vec4 seg[7]; uniform float seg_t[7]; uniform vec4 man = vec4(0.0); // x, z, size, there
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); float r = length(g * vec2(1.0, 1.06)); vec3 n = texture(noise, g * 0.10 + vec2(t * 0.008, t * 0.004)).rgb;
	float here = smoothstep(reach, reach - 0.9, length(g - from) + (n.r - 0.5) * 1.1), on = here * plate * smoothstep(4.75, 4.05, r + (n.g - 0.5) * 1.5);
	float haze = smoothstep(0.35, 0.8, texture(noise, g * vec2(0.05, 0.085) + vec2(t * 0.010, 0.0)).g); vec4 c = vec4(vec3(0.030, 0.018, 0.040) + vec3(0.20, 0.075, 0.070) * haze * smoothstep(7.5, 3.5, r) * 0.8, dim * 0.86 * smoothstep(reach * 1.25 + 0.4, reach * 1.25 - 1.6, length(g - from)));
	if (on > 0.002) {
		vec2 d = (texture(noise, g * vec2(0.16, 0.42) + vec2(0.0, t * 0.030)).rg - 0.5) * vec2(0.26, 0.10); float crest = 0.0;
		for (int i = 0; i < 8; i++) { float age = t - rip[i].z; if (age <= 0.0 || age > 2.6) continue; vec2 q = g - rip[i].xy; float l = length(q) + 0.001, x = l - age * 1.75, e = exp(-x * x * 5.0) * exp(-age * 1.25) * rip[i].w, w = sin(x * 17.0) * e; d += q / l * w * 0.34; crest += max(w, 0.0) * 0.8; }
		for (int i = 0; i < 7; i++) { float age = t - seg_t[i]; if (age <= 0.0 || age > 2.2) continue; vec2 a = seg[i].xy, b = seg[i].zw, u = b - a; float len = length(u); u /= len; vec2 q = g - a; float al = dot(q, u), s = dot(q, vec2(-u.y, u.x)); if (al < -0.3 || al > len + 0.3) continue;
			float x = abs(s) - age * 0.85 - 0.02, e = exp(-x * x * 34.0) * exp(-age * 1.5), w = sin(x * 26.0 + 1.4) * e; d += vec2(-u.y, u.x) * sign(s) * w * 0.30; crest += max(w, 0.0) * 0.9; }
		vec2 q = g + d; // where the mirror looks
		float k = clamp(0.5 - q.y * 0.105, 0.0, 1.0); vec3 sky = mix(vec3(0.045, 0.026, 0.070), vec3(0.20, 0.050, 0.095), smoothstep(0.15, 0.75, k)); sky = mix(sky, vec3(0.42, 0.11, 0.055), smoothstep(0.66, 1.05, k));
		float cl = texture(noise, vec2(q.x * 0.045 + t * 0.004, q.y * 0.21)).r; sky *= 0.55 + 0.95 * smoothstep(0.30, 0.75, cl);
		vec2 s = q - vec2(0.0, -0.55); float R = mix(0.2, 1.95, rise) + 0.22 * aura, sd = length(s), disc = smoothstep(R + 0.03, R - 0.03, sd); float bands = smoothstep(0.0, 0.10, abs(fract(s.y * 1.55 - 0.08 * t) - 0.5) - 0.5 + 0.44 - 0.17 * smoothstep(-0.2, 1.5, s.y)); disc *= mix(1.0, bands, smoothstep(-0.1, 0.35, s.y));
		vec3 sun = mix(vec3(1.0, 0.42, 0.13), vec3(0.74, 0.055, 0.035), smoothstep(-1.4, 1.1, s.y / max(R, 0.1) + (cl - 0.5) * 0.5)); sky = mix(sky, sun * (0.92 + 0.35 * aura), disc * rise * 0.94); sky += vec3(0.85, 0.20, 0.07) * exp(-max(0.0, sd - R) * 1.5) * 0.26 * rise * (1.0 - disc) * (1.0 + aura);
		float gl = texture(noise, g * vec2(0.40, 1.5) + vec2(0.0, t * 0.05)).b * texture(noise, g * vec2(0.55, 1.9) - vec2(t * 0.03, 0.0)).r; gl = smoothstep(0.42, 0.60, gl); sky += vec3(1.0, 0.55, 0.28) * gl * exp(-g.x * g.x * 0.30) * smoothstep(-0.6, 1.6, g.y) * smoothstep(3.9, 2.0, g.y) * rise * 0.55;
		sky += vec3(1.0, 0.62, 0.46) * crest * (0.16 + 0.30 * rise);
		vec2 m = (g - man.xy) / max(man.z, 0.01); float sh = exp(-dot(m * vec2(1.5, 2.2), m * vec2(1.5, 2.2))) * 0.6 + smoothstep(0.42, 0.10, abs(m.x + d.x * 1.4)) * smoothstep(-0.05, 0.15, m.y) * smoothstep(1.55, 0.3, m.y) * 0.72; sky *= 1.0 - clamp(sh, 0.0, 0.88) * man.w;
		float edge = smoothstep(4.6, 3.2, r); sky *= 0.25 + 0.75 * edge; float front = exp(-pow((length(g - from) + (n.r - 0.5) * 1.1 - reach + 0.75) * 3.2, 2.0)) * step(reach, 6.5); sky += vec3(1.0, 0.55, 0.40) * front * 0.42;
		c = mix(c, vec4(sky, 1.0), on);
	}
	c.rgb += flash; COLOR = c;
}
