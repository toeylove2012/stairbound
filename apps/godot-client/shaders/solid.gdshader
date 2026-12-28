shader_type spatial;
// Everything solid in the moves: paint in COLOR (alpha: 0 matte, 0.5 satin, 1 metal), CUSTOM0 = how much it glows, where it lies on the way it grows, phase, -.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0;
uniform vec3 key_dir = vec3(-0.45, 0.72, 0.40); uniform vec3 key = vec3(1.0, 0.88, 0.72); uniform vec3 fill = vec3(0.09, 0.10, 0.15); uniform vec3 rim = vec3(0.25, 0.35, 0.65); uniform float lamp = 1.0;
uniform vec3 fire = vec3(0.0); uniform vec3 fire_pos = vec3(0.0, 1.0, 0.0); uniform vec3 glow = vec3(1.0, 0.5, 0.12); uniform float glowing = 1.0;
uniform float grow = 9.0; uniform float tip = 0.0; uniform float eaten = 0.0; uniform vec3 eat_c = vec3(1.0, 0.4, 0.08); uniform float stark = 0.0; uniform float rough = 0.22; uniform float veins = 0.0; uniform float grain = 1.0; uniform vec3 stark_c = vec3(1.0, 0.94, 0.88); uniform float cut_y = -99.0; // the floor: what is under it is not seen
uniform vec4 dye = vec4(0.0); // paints everything over: colour, how much
// a mesh that lies along +z from 0 to 1 is laid from `a` to `b`, as a creeper
uniform bool creep = false; uniform vec3 a = vec3(0.0); uniform vec3 b = vec3(0.0); uniform float wind = 0.5; uniform float seed = 0.0; uniform float arch = 0.4; uniform float thick = 1.0;
varying vec3 pw; varying vec3 nw; varying vec4 x; varying vec3 lp; varying vec4 paint;
void vertex() { x = CUSTOM0; paint = COLOR; vec3 v = VERTEX; if (tip > 0.0) v -= NORMAL * x.w * smoothstep(grow - tip, grow, x.y); lp = VERTEX; vec3 nn = NORMAL;
	if (creep) { float u = clamp(v.z, 0.0, 1.0), e = sin(u * PI); vec3 d = b - a; float L = length(d); vec3 f = d / max(L, 0.01), s = normalize(vec3(-f.z, 0.0, f.x)); float w1 = u * 7.0 + seed; vec3 c = a + d * u + s * e * wind * (sin(w1) + 0.45 * sin(w1 * 2.3)) + vec3(0.0, e * arch * (0.6 + 0.4 * sin(w1 * 1.7)), 0.0); float over = (v.z - u) * L; v = c + (s * v.x + vec3(0.0, v.y, 0.0)) * thick + f * over; nn = normalize(s * NORMAL.x + vec3(0.0, NORMAL.y, 0.0) + f * NORMAL.z); lp.z *= L; }
	VERTEX = v; NORMAL = nn; pw = (MODEL_MATRIX * vec4(v, 1.0)).xyz; nw = normalize(mat3(MODEL_MATRIX) * nn); }
vec3 room(vec3 d) { // what the metal sees
	float w = smoothstep(0.62, 0.97, dot(d, normalize(key_dir))), c = smoothstep(0.74, 0.96, dot(d, normalize(vec3(0.75, 0.35, -0.45)))), s = smoothstep(0.91, 0.99, dot(d, normalize(vec3(0.25, 0.55, 0.80))));
	return fill * 0.9 + fill * 1.3 * smoothstep(-0.2, 0.9, d.y) + key * lamp * (0.95 * w + 0.55 * s) + rim * 1.1 * c;
}
void fragment() {
	if (x.y > grow || pw.y < cut_y) discard; vec3 v = normalize(CAMERA_POSITION_WORLD - pw), n = normalize(nw); if (dot(n, v) < 0.0) n = -n;
	vec3 q = lp * 0.42 * grain, tx = texture(noise, q.xz + q.y * 0.31).rgb, ty = texture(noise, q.xy * 1.3 + q.z * 0.27 + 0.4).rgb; float m = paint.a;
	n = normalize(n + (vec3(tx.b, ty.r, ty.b) - 0.5) * rough * (1.0 - 0.55 * m)); vec3 k = normalize(key_dir), f = fire_pos - pw; float fd = dot(f, f); f = normalize(f); float fall = 1.0 / (1.0 + fd * 0.22);
	vec3 r = reflect(-v, n), h = normalize(k + v), base = mix(paint.rgb, dye.rgb, dye.a) * (0.72 + 0.56 * tx.g); float fres = pow(1.0 - max(dot(n, v), 0.0), 3.0);
	vec3 dif = base * (fill * 1.6 + key * lamp * max(dot(n, k) * 0.85 + 0.12, 0.0) + fire * max(dot(n, f) * 0.8 + 0.2, 0.0) * fall * 2.6) + key * lamp * pow(max(dot(n, h), 0.0), 34.0) * 0.30 * smoothstep(0.0, 0.5, m);
	vec3 met = base * (room(r) * 1.45 + fire * pow(max(dot(r, f), 0.0), 5.0) * fall * 3.0 + fire * fall * 0.35) + key * lamp * pow(max(dot(n, h), 0.0), 60.0) * 0.45; vec3 c = mix(dif, met, smoothstep(0.5, 1.0, m)) + rim * fres * 0.35;
	c += glow * x.x * glowing; if (veins > 0.0) { float w = abs(tx.r - 0.5) + abs(ty.g - 0.5) * 0.6; c = c * (1.0 - 0.35 * veins) + glow * (smoothstep(0.13, 0.0, w) * 1.5 + 0.22 * smoothstep(0.34, 0.05, w)) * veins * (0.8 + 0.2 * sin(t * 5.0 + lp.y * 4.0)); }
	if (eaten > 0.0) { float e = tx.r * 0.55 + ty.g * 0.45; e = smoothstep(0.22, 0.78, e); if (e < eaten * 1.12 - 0.06) discard; c += eat_c * smoothstep(0.10, 0.0, e - eaten * 1.12 + 0.06) * 1.3; }
	c = mix(c, dot(c, vec3(0.4, 0.45, 0.15)) > 0.24 ? stark_c : vec3(0.008, 0.005, 0.010), stark); ALBEDO = c;
}
