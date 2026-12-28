shader_type spatial;
// Sparks without a simulation: every spark's path is a formula of its birth time. INSTANCE_CUSTOM: birth 0-1, direction, speed, size.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float t = 0.0; uniform float born = -9.0; uniform bool loop = false; uniform float amount = 1.0; uniform float heat = 1.0; uniform float force = 1.0;
varying float fade; varying float hot;
vec3 path(vec3 o, vec4 c, float age) {
	vec2 d = vec2(cos(c.y * TAU), sin(c.y * TAU)); float sp = c.z * (loop ? 0.7 : 5.2 * force), drag = (1.0 - exp(-2.0 * age)) / 2.0; vec3 p = o + vec3(d.x, 0.0, d.y) * sp * drag;
	p.y += loop ? age * (1.7 + c.z * 1.2) : (1.5 + c.w * 7.0) * force * drag - 2.8 * age * age; p.xz += vec2(sin(age * 5.0 + c.x * 50.0), cos(age * 4.0 + c.y * 50.0)) * 0.13 * age; p.y = max(p.y, 0.03); return p;
}
void vertex() { // a spark is a short line along its own way
	vec4 c = INSTANCE_CUSTOM; float len = 0.6 + c.w * 1.3, age = loop ? fract(t / len + c.x) * len : t - born - c.x * 0.12, k = age / len, alive = step(0.0, age) * step(k, 1.0) * step(fract(c.x * 7.3), amount);
	vec3 o = MODEL_MATRIX[3].xyz, p = path(o, c, max(age, 0.0)), q = path(o, c, max(age - (loop ? 0.045 : 0.035), 0.0)); vec3 vp = (VIEW_MATRIX * vec4(p, 1.0)).xyz, vq = (VIEW_MATRIX * vec4(q, 1.0)).xyz; vec2 w = vp.xy - vq.xy; float l = length(w); vec2 dir = l > 0.0005 ? w / l : vec2(0.0, 1.0);
	float s = (0.016 + 0.026 * c.w * c.w) * alive * (1.0 - k * 0.6); fade = alive * (1.0 - k) * (0.65 + 0.35 * sin(t * 30.0 + c.x * 90.0)); hot = 1.0 - k;
	vec2 at = dir * VERTEX.y * (s * 2.2 + l) + vec2(-dir.y, dir.x) * VERTEX.x * s * 2.0; POSITION = PROJECTION_MATRIX * vec4(vp + vec3(at - dir * l * 0.5, 0.0), 1.0);
}
void fragment() { vec2 u = (UV - 0.5) * 2.0; float g = max(0.0, 1.0 - abs(u.x)) * max(0.0, 1.0 - u.y * u.y); ALBEDO = mix(vec3(0.14, 0.45, 1.0), mix(vec3(1.0, 0.16, 0.02), vec3(1.0, 0.70, 0.30), hot), heat) * (g * 0.8 + g * g * g * 1.6) * fade; }
