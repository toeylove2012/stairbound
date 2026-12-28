shader_type spatial;
// Red maple leaves. They fall, stop in the air when he moves, circle him while he waits, and come apart in two when the blade is home.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform float lt = 0.0; uniform float amount = 1.0; uniform float orbit = 0.0; uniform float turn = 0.0; uniform vec3 man = vec3(0.0); uniform float split = -1.0; uniform bool solo = false; uniform float fade = 1.0; uniform float gust = 0.0;
varying vec3 nw; varying float sh; varying float px;
mat3 rot(vec3 a, float g) { float s = sin(g), c = cos(g), o = 1.0 - c; return mat3(vec3(o * a.x * a.x + c, o * a.x * a.y + a.z * s, o * a.z * a.x - a.y * s), vec3(o * a.x * a.y - a.z * s, o * a.y * a.y + c, o * a.y * a.z + a.x * s), vec3(o * a.z * a.x + a.y * s, o * a.y * a.z - a.x * s, o * a.z * a.z + c)); }
void vertex() {
	float half_ = COLOR.r * 2.0 - 1.0; px = VERTEX.x;
	if (!solo) {
		vec4 c = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; float sp = 0.55 + 0.45 * c.y, y = 5.6 - mod(c.x * 5.6 + lt * sp, 5.6); vec3 p = vec3(o.x + sin(lt * 1.1 + c.y * 30.0) * 0.45 + lt * 0.25, y, o.z + cos(lt * 0.9 + c.z * 30.0) * 0.35);
		float a = c.y * TAU + turn * (0.7 + 0.8 * c.z), R = 1.15 + 1.9 * c.z; vec3 q = man + vec3(cos(a) * R, 0.25 + 2.7 * c.x + 0.15 * sin(turn * 2.0 + c.w * 9.0), sin(a) * R * 0.9); p = mix(p, q, orbit * smoothstep(0.0, 0.6, orbit + c.w * 0.4));
		vec3 ax = normalize(vec3(c.y - 0.5, c.z - 0.5, c.w - 0.5) + 0.01); mat3 m = rot(ax, lt * (1.2 + 2.0 * c.w) + turn * 1.4 + c.x * 20.0); float s = (0.13 + 0.12 * c.w) * step(c.w * 0.97, amount) * fade; vec3 v = VERTEX;
		if (split >= 0.0) { float k = split; v.x += half_ * k * 1.6; p += m * vec3(half_, 0.0, 0.0) * k * 0.55 + vec3(0.0, -2.6 * k * k - 0.3 * k, 0.0) + vec3(sin(c.y * 40.0), 0.0, cos(c.z * 40.0)) * k * gust; m = m * rot(vec3(0.0, 0.0, 1.0), half_ * k * 3.0); }
		p.y = max(p.y, 0.02); POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + m * v * s, 1.0); nw = m * NORMAL; sh = c.z;
	} else { nw = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); sh = 0.5; }
}
void fragment() { float d = abs(dot(normalize(nw), normalize(vec3(-0.35, 0.42, -0.85)))); ALBEDO = mix(vec3(0.34, 0.020, 0.018), vec3(1.0, 0.24, 0.07), d * 0.75 + 0.18 * sh) * (0.85 + 0.25 * step(0.02, abs(px))); }
