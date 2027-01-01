shader_type canvas_item;
// a painting that fades into the night: an uneven brushed edge, rounder than the sheet it was painted on (tale.gd)
uniform sampler2D noise : repeat_enable, hint_default_white;
uniform vec2 lo = vec2(0.0); uniform vec2 part = vec2(1.0);
void fragment() {
	vec2 u = (UV - lo) / part;
	vec2 q = abs(u - vec2(0.5, 0.53)) * 2.0; float r = pow(pow(q.x, 2.6) + pow(q.y, 2.6), 1.0 / 2.6);
	float n = textureLod(noise, u * 0.55 + 0.17, 0.0).r * 0.65 + textureLod(noise, u * 1.9, 0.0).r * 0.35;
	COLOR.a *= 1.0 - smoothstep(0.62, 1.0, r + (n - 0.5) * 0.42);
}
