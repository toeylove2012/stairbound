shader_type canvas_item; render_mode unshaded;
// The dark before the menu. The star is a lantern in it: near it one sees a little of what lies behind. Then the dark is cut (gap, along the line through `mid`) and its edges burn.
uniform vec2 size = vec2(1600.0, 900.0); uniform float t = 0.0; uniform vec2 star = vec2(800.0, 450.0); uniform float light = 0.0; uniform float gap = 0.0; uniform vec2 mid = vec2(800.0, 450.0); uniform vec2 dir = vec2(1.0, 0.0); uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
void fragment() {
	vec2 p = UV * size; float f = texture(noise, p * 0.0011 + vec2(t * 0.020, -t * 0.012)).r * 0.6 + texture(noise, p * 0.0026 - vec2(t * 0.030, 0.0)).g * 0.4; float d = length((p - star) * vec2(1.0, 1.15));
	float near = exp(-d * d / 62000.0) * light, wide = exp(-d * d / 420000.0) * light; vec2 v = (UV - 0.5) * 2.0; vec3 c = vec3(0.026, 0.032, 0.070) + vec3(0.050, 0.040, 0.085) * smoothstep(0.40, 0.72, f) * (1.0 - 0.6 * dot(v, v)); c += vec3(0.95, 0.48, 0.16) * (near * 0.20 + wide * 0.10) * (0.35 + f);
	float a = 1.0 - clamp(near * 0.62 + wide * 0.16, 0.0, 0.70) * smoothstep(0.25, 0.70, f + near * 0.4);
	if (gap > 0.0) { vec2 n = vec2(-dir.y, dir.x); float along = dot(p - mid, dir); float rag = (texture(noise, vec2(along * 0.0032, 0.31)).r - 0.5) * 90.0 + (texture(noise, vec2(along * 0.013, 0.77)).g - 0.5) * 30.0; float s = abs(dot(p - mid, n)) + rag * smoothstep(0.0, 60.0, gap) - gap; a *= smoothstep(-2.0, 2.0, s); float e = exp(-max(s, 0.0) / 9.0) * step(-2.0, s), g2 = exp(-max(s, 0.0) / 55.0) * step(-2.0, s); c += (vec3(1.0, 0.92, 0.66) * e * 1.5 + vec3(1.0, 0.42, 0.08) * g2 * 0.8); }
	COLOR = vec4(c, a);
}
