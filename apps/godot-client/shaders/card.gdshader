shader_type canvas_item;
// A minion's picture: cut to the window of its frame (`cut`: the mask of that frame) or to an oval; `burn` eats it away from below when it dies, `lightup` is the fire's light on it.
#include "res://shaders/night.gdshaderinc"
uniform sampler2D noise : repeat_enable; uniform float burn = 0.0; uniform float flash = 0.0; uniform vec3 lightup = vec3(0.0); uniform bool oval = true; uniform bool cut = false; uniform sampler2D window; uniform vec3 tone = vec3(1.0); uniform float pale = 0.0; uniform vec3 dye = vec3(0.0); uniform vec2 crop = vec2(0.45, 0.78); uniform vec2 mid = vec2(0.5, 0.5); uniform float dark = 0.0;
void fragment() {
	vec2 u = oval || cut ? mid + (UV - 0.5) * crop : UV; vec4 c = texture(TEXTURE, u); vec2 q = (UV - 0.5) * 2.0; if (cut) c.a *= texture(window, UV).a; else if (oval) c.a *= smoothstep(1.0, 0.96, length(q * vec2(1.0, 1.0)));
	if (lamp > 0.0) c.rgb = night(c.rgb, UV, 0.8); float g = dot(c.rgb, vec3(0.3, 0.55, 0.15)); c.rgb = mix(c.rgb, vec3(g), pale) * tone; if (dye.r > 0.0) { float l = g / 0.34; c.rgb = l < 1.0 ? dye * l : mix(dye, vec3(1.0, 0.97, 0.86), clamp((l - 1.0) / 1.5, 0.0, 1.0)); }
	c.rgb *= 1.0 - dark * 0.62; c.rgb = c.rgb * (1.0 + lightup * 2.0) + lightup * 0.10 * c.a; c.rgb = mix(c.rgb, vec3(1.0, 0.95, 0.85), flash);
	float n = texture(noise, UV * 0.7).r * 0.7 + (UV.y) * 0.5, e = burn * 1.35; float eaten = smoothstep(e - 0.02, e + 0.02, 1.2 - n); c.rgb += vec3(1.0, 0.4, 0.06) * smoothstep(0.16, 0.0, abs(1.2 - n - e)) * step(0.001, burn) * 1.6; c.a *= eaten; COLOR = c;
}
