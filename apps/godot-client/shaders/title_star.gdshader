shader_type canvas_item; render_mode blend_add, unshaded;
// The star that climbs the stair. alive: it only wakes when the light has run over the whole name.
uniform float power = 1.0; uniform bool alive = false;
void fragment() {
	vec2 p = (UV - 0.5) * 2.0; float w = alive ? pow(max(0.0, sin(clamp((fract(TIME / 5.6) - 0.24) / 0.16, 0.0, 1.0) * PI)), 2.0) : power; float r = length(p); float ray = max(0.0, 1.0 - abs(p.x) * 1.05) * exp(-abs(p.y) * (46.0 + 70.0 * abs(p.x))) + max(0.0, 1.0 - abs(p.y)) * exp(-abs(p.x) * (46.0 + 70.0 * abs(p.y)));
	vec2 d = vec2(p.x + p.y, p.x - p.y) * 0.707; float small = max(0.0, 0.45 - abs(d.x)) * exp(-abs(d.y) * 70.0) + max(0.0, 0.45 - abs(d.y)) * exp(-abs(d.x) * 70.0); float core = exp(-r * r * 120.0), halo = pow(max(0.0, 1.0 - r), 3.0);
	COLOR = vec4((vec3(1.0, 0.97, 0.86) * (core * 1.6 + ray * 1.1 + small) + vec3(1.0, 0.62, 0.22) * halo * 0.55) * w, 1.0);
}
