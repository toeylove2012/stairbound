shader_type canvas_item;
// A kitchen after hours: the light goes out, one lamp stays over the block, later a second one over the Hero.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform float plate = 0.0; uniform vec4 lamp = vec4(0.0, 0.0, 3.0, 0.0); uniform vec4 lamp2 = vec4(0.0, -2.1, 1.0, 0.0); uniform vec4 block = vec4(0.0, 0.0, 2.4, 1.3); uniform float gap = 0.0; uniform float ring = 9.0;
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); float n = texture(noise, g * 0.09 + vec2(t * 0.01, 0.0)).g;
	float a = length((g - lamp.xy) / lamp.z), l = smoothstep(1.05, 0.35, a + (n - 0.5) * 0.10) * lamp.w, b = length((g - lamp2.xy) / lamp2.z), l2 = smoothstep(1.05, 0.55, b) * lamp2.w;
	vec3 c = vec3(0.022, 0.014, 0.020) + vec3(0.10, 0.045, 0.03) * smoothstep(2.4, 0.8, a) * lamp.w; float al = dim * (0.93 - 0.52 * l) * (1.0 - 0.80 * l2);
	vec2 q = abs(g - block.xy - vec2(0.10, 0.22)) - block.zw; float sh = exp(-max(0.0, max(q.x, q.y)) * 3.6) * plate; al = max(al, sh * 0.80); c = mix(c, vec3(0.012, 0.007, 0.008), sh);
	float w = exp(-pow((length(g - block.xy) - ring) * 3.5, 2.0)) * smoothstep(6.0, 2.0, ring); c += vec3(1.0, 0.72, 0.45) * w * 0.16 * texture(noise, g * 0.5).r; COLOR = vec4(c, al);
}
