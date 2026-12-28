shader_type spatial;
// Sparks without a simulation: every spark's path is a formula of its birth time. INSTANCE_CUSTOM: birth 0-1, direction, speed, size.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float t = 0.0; uniform float born = -9.0; uniform bool loop = false; uniform float amount = 1.0; uniform float heat = 1.0; uniform float force = 1.0;
varying float fade; varying float hot;
void vertex() {
	vec4 c = INSTANCE_CUSTOM; float len = 0.7 + c.w * 1.3, age = loop ? fract(t / len + c.x) * len : t - born - c.x * 0.12, k = age / len;
	float alive = step(0.0, age) * step(k, 1.0) * step(fract(c.x * 7.3), amount); vec2 d = vec2(cos(c.y * TAU), sin(c.y * TAU));
	float sp = c.z * (loop ? 0.7 : 4.6 * force), drag = (1.0 - exp(-2.2 * age)) / 2.2; vec3 p = MODEL_MATRIX[3].xyz + vec3(d.x, 0.0, d.y) * sp * drag;
	p.y += loop ? age * (1.6 + c.z) : (2.0 + c.w * 6.5) * force * drag - 2.4 * age * age; p.xz += vec2(sin(t * 5.0 + c.x * 50.0), cos(t * 4.0 + c.y * 50.0)) * 0.10 * age; p.y = max(p.y, 0.02);
	float s = (0.022 + 0.045 * c.w) * alive * (1.0 - k * 0.7); fade = alive * (1.0 - k) * (0.6 + 0.4 * sin(t * 30.0 + c.x * 90.0)); hot = 1.0 - k;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + INV_VIEW_MATRIX[0].xyz * VERTEX.x * s + INV_VIEW_MATRIX[1].xyz * VERTEX.y * s * 1.6, 1.0);
}
void fragment() { float d = length(UV - 0.5) * 2.0, g = max(0.0, 1.0 - d); ALBEDO = mix(vec3(0.12, 0.40, 1.0), mix(vec3(1.0, 0.18, 0.02), vec3(1.0, 0.66, 0.25), hot), heat) * (g * g * 1.4 + smoothstep(0.45, 0.2, d)) * fade; }
