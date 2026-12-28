shader_type canvas_item;
// A graveyard at midnight that is a concert hall: a moon on wet stone, mist, and rings that every beat sends out.
#include "res://ground.gdshaderinc"
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float dim = 0.0; uniform float rz = 0.0; uniform float moon = 0.0; uniform float beat[6]; uniform float power = 0.0; uniform vec2 who = vec2(0.0); uniform float dir = 1.0;
void fragment() {
	vec2 g = ground(UV * vec2(2400.0, 1100.0) - vec2(400.0, 100.0)); vec3 n = texture(noise, g * 0.12).rgb, m = texture(noise, g * vec2(0.05, 0.09) + vec2(t * 0.012, t * 0.004)).rgb; vec2 q = g - vec2(0.0, rz);
	vec2 cell = vec2(q.x * 0.42 + 0.21 * mod(floor(q.y * 0.62), 2.0), q.y * 0.62); vec2 f = abs(fract(cell) - 0.5); float joint = smoothstep(0.455, 0.5, max(f.x, f.y) + (n.b - 0.5) * 0.05), id = fract(sin(dot(floor(cell), vec2(12.9, 78.2))) * 437.5);
	float wet = smoothstep(0.35, 0.65, texture(noise, g * 0.21 + 0.3).g); vec3 c = mix(vec3(0.030, 0.050, 0.062), vec3(0.060, 0.088, 0.10), n.g * 0.7 + id * 0.4) * (1.0 - 0.65 * joint);
	vec2 mq = q - vec2(0.0, 0.2); mq += (n.rb - 0.5) * 0.10; float mr = length(mq * vec2(1.0, 1.06)), disc = smoothstep(4.55, 4.35, mr), crater = texture(noise, mq * 0.075 + 0.17).r * 0.7 + texture(noise, mq * 0.21).g * 0.3; c += moon * (vec3(0.30, 0.66, 0.60) * disc * (0.16 + 0.55 * smoothstep(0.32, 0.72, crater)) * (0.35 + 0.65 * wet) + vec3(0.10, 0.36, 0.33) * exp(-max(0.0, mr - 4.4) * 0.75) * 0.55);
	float s = 0.0; for (int i = 0; i < 6; i++) { float a = t - beat[i]; if (a > 0.0 && a < 2.0) { float r = length(g - who), w = exp(-pow((r - a * 7.5) * 2.6, 2.0)); s += w * exp(-a * 1.8); } } c += vec3(0.35, 1.0, 0.82) * s * (0.22 + 0.5 * power) * (0.6 + 0.8 * wet);
	c += vec3(0.09, 0.27, 0.26) * smoothstep(0.45, 0.85, m.g * 0.7 + m.r * 0.4) * (0.20 + 0.35 * smoothstep(3.0, 8.0, length(q))) * (0.5 + moon * 0.6); COLOR = vec4(c, dim * 0.95);
}
