shader_type spatial;
// Soft smoke, lit from below by the fire. INSTANCE_CUSTOM: birth 0-1, direction, speed, size.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float born = -9.0; uniform bool loop = true; uniform float amount = 1.0; uniform vec3 fire = vec3(0.0); uniform float dens = 0.5;
varying float fade; varying vec4 cu; varying float hot;
void vertex() {
	vec4 c = INSTANCE_CUSTOM; cu = c; float len = loop ? 1.9 + c.w * 1.2 : 1.3 + c.w * 0.9, age = loop ? fract(t / len + c.x) * len : t - born - c.x * 0.10, k = clamp(age / len, 0.0, 1.0), alive = step(0.0, age) * step(age, len); vec2 d = vec2(cos(c.y * TAU), sin(c.y * TAU));
	vec3 p = MODEL_MATRIX[3].xyz; float run = (1.0 - exp(-2.0 * age)) * 0.5; if (loop) { p.y += age * (1.5 + c.z * 1.1); p.xz += d * age * 0.45; } else { p.xz += d * run * (6.0 + 4.0 * c.z); p.y += age * (0.5 + 0.9 * c.z); }
	float s = (loop ? mix(1.3, 3.8, k) : mix(1.2, 4.2, sqrt(k))) * (0.75 + 0.5 * c.w) * alive, a = c.x * 9.0 + t * (c.z - 0.5) * 0.7; vec2 q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * VERTEX.xy * s;
	fade = alive * smoothstep(0.0, 0.18, k) * (1.0 - smoothstep(0.35, 1.0, k)) * step(fract(c.x * 7.3), amount); hot = 1.0 - k;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p + INV_VIEW_MATRIX[0].xyz * q.x + INV_VIEW_MATRIX[1].xyz * q.y, 1.0);
}
void fragment() {
	vec2 u = UV - 0.5; float d = length(u) * 2.0, n = texture(noise, UV * 0.42 + cu.xy * 3.0 + t * 0.03).g, m = texture(noise, UV * 0.95 + cu.yx * 2.0 - t * 0.05).r, b = smoothstep(1.0, 0.15, d + (n - 0.5) * 0.9 + (m - 0.5) * 0.4);
	ALBEDO = vec3(0.115, 0.098, 0.100) * (0.45 + 1.1 * m) + fire * (0.10 + 0.55 * hot * hot) * (0.35 + 0.9 * (1.0 - n)); ALPHA = b * b * fade * dens;
}
