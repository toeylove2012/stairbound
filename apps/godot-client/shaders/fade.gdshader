shader_type canvas_item;
// a painting that fades into the night at its edges, in an uneven brushed line (tale.gd)
uniform sampler2D noise : repeat_enable, hint_default_white;
void fragment() {
	vec2 d = min(UV, 1.0 - UV); float n = textureLod(noise, UV * 1.3, 0.0).r;
	COLOR.a *= smoothstep(0.0, 0.16, min(d.x, d.y) - 0.07 * n);
}
