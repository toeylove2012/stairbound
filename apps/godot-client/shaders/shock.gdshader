shader_type canvas_item;
// A blow that is seen in the air: a ring runs out over everything and bends the picture behind it, its edge split into colours. (entry.gd)
uniform sampler2D screen : hint_screen_texture, filter_linear; uniform vec2 size = vec2(2400.0, 1400.0); uniform float t = 0.0; uniform vec4 tint : source_color = vec4(0.5, 1.0, 0.92, 1.0); uniform float hard = 1.0;
void fragment() {
	vec2 q = (UV - 0.5) * size * vec2(1.0, 1.45); float r = length(q), R = 1150.0 * (1.0 - exp(-3.4 * t)), W = 60.0 + 120.0 * t; float d = (r - R) / W; float k = exp(-d * d * 3.0) * smoothstep(0.62, 0.1, t) * hard; if (k < 0.01) discard;
	vec2 o = q / max(r, 1.0) * k * 0.030 * sign(d + 0.2); vec3 c = vec3(texture(screen, SCREEN_UV - o * 1.25).r, texture(screen, SCREEN_UV - o).g, texture(screen, SCREEN_UV - o * 0.75).b); c += tint.rgb * k * k * 0.30; COLOR = vec4(c, smoothstep(0.01, 0.10, k));
}
