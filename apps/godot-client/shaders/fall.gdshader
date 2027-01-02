shader_type canvas_item;
// The portrait of a Hero who falls: a tone over it, and an edge of light that eats it (fall.gd). way: where it is eaten last
uniform vec3 mul = vec3(1.0); uniform float gray = 0.0; uniform vec3 add = vec3(0.0); uniform float eaten = 0.0; uniform vec2 way = vec2(0.0, -1.0); uniform vec3 hot = vec3(1.0, 0.55, 0.15); uniform sampler2D noise : repeat_enable; uniform float foot = 1.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV); float l = dot(c.rgb, vec3(0.3, 0.55, 0.15)); c.rgb = mix(c.rgb, vec3(l), gray) * mul + add * (0.25 + l) * 0.5;
	float d = dot(UV - 0.5, way) + 0.5 + (texture(noise, UV * 0.9).r - 0.5) * 0.36; float e = d - (1.0 - eaten) * 1.36 + 0.18; // > 0: gone
	if (eaten > 0.0) { c.a *= 1.0 - smoothstep(-0.01, 0.01, e); c.rgb = mix(c.rgb, hot * 1.7, smoothstep(-0.10, -0.01, e)); }
	c.a *= mix(1.0, smoothstep(1.0, 0.86, UV.y), foot); COLOR = c * COLOR;
}
