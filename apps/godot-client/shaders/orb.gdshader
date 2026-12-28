shader_type spatial;
// A ball that burns: a surface that boils and an edge that glows. The colours make it fire, frost, storm or gale.
render_mode unshaded, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform vec3 c1 = vec3(0.45, 0.04, 0.0); uniform vec3 c2 = vec3(1.0, 0.42, 0.06); uniform vec3 c3 = vec3(1.0, 0.92, 0.66); uniform float hot = 0.5; uniform float fine = 1.0; uniform float eaten = 0.0; uniform float boil = 0.0;
varying vec3 o; varying vec3 nw; varying vec3 pw;
float f(vec3 p) { vec3 w = abs(p); w /= w.x + w.y + w.z; vec2 k = vec2(t * 0.045, -t * 0.03); return texture(noise, p.yz * 0.42 * fine + k).g * w.x + texture(noise, p.xz * 0.42 * fine - k).g * w.y + texture(noise, p.xy * 0.42 * fine + k.yx).g * w.z; }
void vertex() { o = VERTEX * 2.0; if (boil > 0.0) VERTEX *= 1.0 + boil * (sin(o.x * 5.0 + t * 9.0) * sin(o.y * 6.0 - t * 7.0) + sin(o.z * 7.0 + t * 8.0) * 0.6); pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - pw); float r = max(dot(normalize(nw), v), 0.0), a = f(o), b = f(o * 2.3 + a * 1.4), k = clamp(smoothstep(0.30, 0.68, a * 0.6 + b * 0.4) + (hot - 0.5) * 1.3 + (1.0 - r) * 0.30, 0.0, 1.3);
	vec3 c = mix(c1, c2, smoothstep(0.0, 0.55, k)); c = mix(c, c3, smoothstep(0.55, 1.15, k)); c += c2 * pow(1.0 - r, 2.5) * 0.7; if (eaten > 0.0 && b * 0.9 + 0.05 < eaten) discard; ALBEDO = c;
}
