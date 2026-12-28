shader_type canvas_item;
// A minion's picture: cut to the oval of its frame; `burn` eats it away from below when it dies, `lightup` is the fire's light on it.
uniform sampler2D noise : repeat_enable; uniform float burn = 0.0; uniform float flash = 0.0; uniform vec3 lightup = vec3(0.0); uniform bool oval = true; uniform vec2 crop = vec2(0.45, 0.78); uniform vec2 mid = vec2(0.5, 0.5); uniform float dark = 0.0;
void fragment() {
	vec2 u = oval ? mid + (UV - 0.5) * crop : UV; vec4 c = texture(TEXTURE, u); vec2 q = (UV - 0.5) * 2.0; if (oval) c.a *= smoothstep(1.0, 0.96, length(q * vec2(1.0, 1.0)));
	c.rgb *= 1.0 - dark * 0.62; c.rgb = c.rgb * (1.0 + lightup * 2.0) + lightup * 0.10 * c.a; c.rgb = mix(c.rgb, vec3(1.0, 0.95, 0.85), flash);
	float n = texture(noise, UV * 0.7).r * 0.7 + (UV.y) * 0.5, e = burn * 1.35; float cut = smoothstep(e - 0.02, e + 0.02, 1.2 - n); c.rgb += vec3(1.0, 0.4, 0.06) * smoothstep(0.16, 0.0, abs(1.2 - n - e)) * step(0.001, burn) * 1.6; c.a *= cut; COLOR = c;
}
