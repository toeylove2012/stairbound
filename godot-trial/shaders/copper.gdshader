shader_type spatial;
// The pan: hammered copper outside, tin inside, lit by a painted room (no reflection probe). Every shard knows its own middle (CUSTOM0) and flies on its own when it breaks.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform float heat = 0.0; uniform float crack = 0.0; uniform float burst = 0.0; uniform float t = 0.0; uniform vec3 under = vec3(0.1, 0.4, 1.0); uniform float under_power = 0.0; uniform float inner_fire = 0.0;
varying vec3 nw; varying vec3 pw; varying vec3 lp; varying float inside; varying float seed; varying float gone;
mat3 spin(vec3 a, float g) { float s = sin(g), c = cos(g), o = 1.0 - c; return mat3(vec3(o * a.x * a.x + c, o * a.x * a.y + a.z * s, o * a.z * a.x - a.y * s), vec3(o * a.x * a.y - a.z * s, o * a.y * a.y + c, o * a.y * a.z + a.x * s), vec3(o * a.z * a.x + a.y * s, o * a.y * a.z - a.x * s, o * a.z * a.z + c)); }
void vertex() {
	vec3 mid = CUSTOM0.xyz; seed = CUSTOM0.w; lp = VERTEX; inside = COLOR.r; vec3 v = VERTEX, n = NORMAL;
	if (burst > 0.0) {
		vec3 h = vec3(fract(seed * 17.3), fract(seed * 41.7), fract(seed * 91.1)) - 0.5; mat3 m = spin(normalize(h + 0.001), burst * (6.0 + 12.0 * fract(seed * 7.7)));
		vec3 out_d = normalize(vec3(mid.x, 0.0, mid.z) + h * 0.7); float dr = (1.0 - exp(-1.6 * burst)) / 1.6;
		v = m * (VERTEX - mid) * (1.0 - smoothstep(0.7, 1.7, burst)) + mid + out_d * (3.0 + 5.0 * fract(seed * 5.1)) * dr + vec3(0.0, (5.0 + 6.0 * fract(seed * 3.3)) * dr - 4.6 * burst * burst, 0.0); n = m * NORMAL;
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
	vec3 copper = vec3(0.98, 0.47, 0.25), tin = vec3(0.62, 0.58, 0.55), metal = mix(copper, tin, inside * 0.72);
	metal *= 0.78 + 0.35 * tx.g; vec3 col = e * metal * 1.25 + vec3(1.0, 0.75, 0.6) * fres * 0.22;
	col += under * under_power * clamp(-n.y * 0.9 + 0.35, 0.0, 1.0) * copper * (0.7 + 0.3 * sin(t * 17.0 + lp.x * 3.0)) * (1.0 - inside);
	col += vec3(1.0, 0.38, 0.07) * inner_fire * inside * (0.5 + 0.5 * n.y + tx.g * 0.4);
	col += mix(vec3(0.55, 0.05, 0.0), vec3(1.0, 0.45, 0.10), heat) * heat * heat * (0.35 + 0.65 * tx2.g) * (1.2 - 0.5 * smoothstep(0.0, 0.9, lp.y));
	float cr = 1.0 - smoothstep(0.02, 0.10 + crack * 0.12, tx2.b * (0.6 + tx.r)); col += vec3(1.0, 0.62, 0.22) * cr * crack * 2.0;
	col = mix(col, e * metal * 1.3 + vec3(1.0, 0.30, 0.04) * cr * 1.2, smoothstep(0.15, 0.95, gone)); ALBEDO = col;
}
