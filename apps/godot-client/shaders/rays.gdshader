shader_type canvas_item;
render_mode unshaded, blend_add;
// Light that stands out of a hole in the floor: a fan of beams that wander. (entry.gd)
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform vec2 size = vec2(700.0, 760.0); uniform float clock = 0.0; uniform float power = 0.0; uniform vec4 tint : source_color = vec4(0.25, 1.0, 0.85, 1.0);
void fragment() {
	vec2 p = vec2((UV.x - 0.5) * size.x, (1.0 - UV.y) * size.y); float wide = 90.0 + p.y * 0.34; float u = p.x / wide; float a = p.x / (p.y + 240.0); float b = texture(noise, vec2(a * 0.55 + clock * 0.05, clock * 0.07)).r * texture(noise, vec2(a * 1.3 - clock * 0.06, 0.4 + clock * 0.05)).g;
	float beam = smoothstep(0.10, 0.42, b); float fade = pow(clamp(1.0 - p.y / size.y, 0.0, 1.0), 1.5) * smoothstep(1.0, 0.45, abs(u)) * smoothstep(0.0, 40.0, p.y + 20.0); COLOR = vec4(tint.rgb * (0.16 + beam * 1.15) * fade * power, 1.0);
}
