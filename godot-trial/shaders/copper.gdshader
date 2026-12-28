shader_type spatial;
// The pan: hammered copper outside, tin inside, lit by a painted room (no reflection probe). Every shard knows its own middle (CUSTOM0) and flies on its own when it breaks.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float heat = 0.0; uniform float crack = 0.0; uniform float burst = 0.0; uniform float t = 0.0; uniform vec3 under = vec3(0.1, 0.4, 1.0); uniform float under_power = 0.0; uniform float inner_fire = 0.0; uniform float floor_y = -0.65; uniform vec3 outer_c = vec3(0.98, 0.47, 0.25); uniform vec3 inner_c = vec3(0.62, 0.58, 0.55); uniform float eaten = 0.0; uniform vec3 fire = vec3(0.0);
varying vec3 nw; varying vec3 pw; varying vec3 lp; varying float inside; varying float seed; varying float gone;
mat3 spin(vec3 a, float g) { float s = sin(g), c = cos(g), o = 1.0 - c; return mat3(vec3(o * a.x * a.x + c, o * a.x * a.y + a.z * s, o * a.z * a.x - a.y * s), vec3(o * a.x * a.y - a.z * s, o * a.y * a.y + c, o * a.y * a.z + a.x * s), vec3(o * a.z * a.x + a.y * s, o * a.y * a.z - a.x * s, o * a.z * a.z + c)); }
varying float raw; varying float cool;
void vertex() {
	vec3 mid = CUSTOM0.xyz; seed = CUSTOM0.w; lp = VERTEX; inside = COLOR.r; raw = COLOR.g; vec3 v = VERTEX, n = NORMAL; cool = 0.0;
	if (burst > 0.0) { // thrown, falls, bounces once, lies there
		vec3 h = vec3(fract(seed * 17.3), fract(seed * 41.7), fract(seed * 91.1)) - 0.5; float far = length(mid.xz), g = 11.0, vy = 3.4 + 4.6 * fract(seed * 3.3) + 0.5 * (2.5 - min(far, 2.5)), vh = 2.1 + 2.2 * fract(seed * 5.1) + 0.55 * far;
		float t1 = (vy + sqrt(vy * vy + 2.0 * g * (mid.y - floor_y))) / g, air = min(burst, t1), tt = max(0.0, burst - t1), v2 = (g * t1 - vy) * 0.30, t2 = 2.0 * v2 / g, w = (5.0 + 9.0 * fract(seed * 7.7)) * (h.x > 0.0 ? 1.0 : -1.0);
		float y = tt <= 0.0 ? mid.y + vy * air - 0.5 * g * air * air : floor_y + max(0.0, v2 * tt - 0.5 * g * tt * tt) * step(tt, t2), run = vh * (air + (1.0 - exp(-3.5 * tt)) * 0.12);
		float ang = w * (air + (1.0 - exp(-4.0 * tt)) * 0.10), rest = floor(w * (t1 + 0.10) / PI + 0.5) * PI; ang = mix(ang, rest, smoothstep(0.0, t2 + 0.25, tt)); mat3 m = spin(normalize(vec3(h.x + 0.01, 0.12 * h.y, h.z)), ang);
		vec3 od = normalize(vec3(mid.x, 0.0, mid.z) + h * 0.8 + 0.001); v = m * (VERTEX - mid) + vec3(mid.x, 0.0, mid.z) + od * run + vec3(0.0, y + 0.04 * fract(seed * 23.0), 0.0); n = m * NORMAL; cool = smoothstep(0.0, 1.1, burst + 0.35 * fract(seed * 9.0));
	}
	gone = burst; VERTEX = v; pw = (MODEL_MATRIX * vec4(v, 1.0)).xyz; nw = normalize((MODEL_MATRIX * vec4(n, 0.0)).xyz);
}
vec3 room(vec3 d) { // what the metal sees: a dark kitchen, a warm window above left, a cool one behind right
	float w = smoothstep(0.55, 0.95, dot(d, normalize(vec3(-0.55, 0.75, 0.25)))), c = smoothstep(0.72, 0.97, dot(d, normalize(vec3(0.7, 0.45, -0.5)))), s = smoothstep(0.90, 0.99, dot(d, normalize(vec3(-0.15, 0.5, 0.85))));
	return vec3(0.05, 0.05, 0.07) + mix(vec3(0.02), vec3(0.16, 0.13, 0.12), smoothstep(-0.2, 0.9, d.y)) + vec3(1.25, 0.95, 0.65) * w + vec3(0.35, 0.55, 0.95) * c + vec3(0.9, 0.8, 0.7) * s;
}
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - pw), n = normalize(nw); if (dot(n, v) < 0.0) n = -n;
	vec3 tx = texture(noise, vec2(atan(lp.z, lp.x) * 1.273, lp.y * 0.5 + length(lp.xz) * 0.55)).rgb, tx2 = texture(noise, lp.xz * 0.6 + lp.y).rgb;
	float hammer = (1.0 - inside) * 0.26 + 0.05; hammer = mix(hammer, 0.03, step(0.2, inside) * step(inside, 0.5)); n = normalize(n + (vec3(tx.b, tx2.b, tx.r) - 0.5) * hammer);
	vec3 r = reflect(-v, n), e = room(r); float fres = pow(1.0 - max(dot(n, v), 0.0), 3.0);
	vec3 metal = mix(outer_c, inner_c, inside * 0.72); metal = mix(metal, outer_c * 1.25, raw); float soot = smoothstep(0.35, 0.75, tx2.g) * smoothstep(0.9, 0.0, lp.y) * (1.0 - inside);
	metal *= (0.70 + 0.40 * tx.g) * (1.0 - 0.45 * soot); vec3 col = e * metal * 1.25 + vec3(1.0, 0.75, 0.6) * fres * 0.20;
	float shine = pow(max(dot(n, normalize(v + normalize(vec3(-0.55, 0.75, 0.25)))), 0.0), 90.0); col += vec3(1.0, 0.9, 0.75) * shine * 0.9 * (1.0 - cool * 0.5);
	col += under * under_power * clamp(-n.y * 0.9 + 0.35, 0.0, 1.0) * outer_c * (0.7 + 0.3 * sin(t * 17.0 + lp.x * 3.0)) * (1.0 - inside);
	col += vec3(1.0, 0.36, 0.06) * inner_fire * inside * (0.16 + 0.42 * max(n.y, 0.0) * tx.g + 0.28 * smoothstep(0.75, 0.15, lp.y));
	if (burst > 0.0) { // flying copper: dark, with hard bright glints that sweep over it while it turns
		vec3 l1 = normalize(vec3(-pw.x, 1.4 - pw.y, -pw.z)), l2 = normalize(vec3(-0.5, 0.8, 0.35)); float d1 = max(dot(r, l1), 0.0), d2 = max(dot(r, l2), 0.0), d3 = max(dot(r, normalize(vec3(0.75, 0.5, -0.4))), 0.0);
		vec3 mm = mix(metal, outer_c * 1.1, raw); col = mm * (vec3(0.10, 0.075, 0.07) + e * 0.9 + fire * (0.10 * max(dot(n, l1), 0.0) + 1.5 * pow(d1, 7.0) + 2.2 * pow(d1, 40.0)) + vec3(1.1, 0.95, 0.8) * (0.55 * pow(d2, 10.0) + 1.6 * pow(d2, 70.0)) + vec3(0.35, 0.5, 0.9) * 0.8 * pow(d3, 14.0));
	}
	// red heat climbs from the bottom; the rim stays metal, so the pan can still be read
	float climb = smoothstep(1.05, 0.0, lp.y - heat * 0.55 + (tx2.g - 0.5) * 0.45) * heat * (1.0 - cool); col += mix(vec3(0.55, 0.04, 0.0), vec3(1.0, 0.36, 0.06), climb) * climb * climb * 0.75;
	float cr = 1.0 - smoothstep(0.015, 0.05 + crack * 0.08, tx2.b * (0.6 + tx.r)); col += vec3(1.0, 0.50, 0.14) * cr * crack * 1.35 * (1.0 - cool * 0.90);
	col += mix(vec3(0.75, 0.10, 0.01), vec3(1.0, 0.72, 0.32), 1.0 - cool) * raw * 0.95 * (1.0 - cool) * (1.0 - cool); // the broken edges glow longest
	if (eaten > 0.0) { float q = tx.g * 0.6 + tx2.r * 0.5; if (q < eaten * 1.15) discard; col += vec3(1.0, 0.4, 0.06) * smoothstep(0.10, 0.0, q - eaten * 1.15) * 1.5; }
	ALBEDO = col;
}
