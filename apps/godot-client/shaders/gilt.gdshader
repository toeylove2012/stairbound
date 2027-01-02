shader_type canvas_item;
// A golden frame: a band of light runs over the metal now and then, and its high places glitter
uniform sampler2D noise : repeat_enable; uniform float seed = 0.0; uniform float burn = 0.0; uniform float flash = 0.0; uniform vec3 lightup = vec3(0.0); uniform float dark = 0.0; uniform bool all = false;
void fragment() {
	vec4 c = texture(TEXTURE, UV); if (all) { float l = dot(c.rgb, vec3(0.3, 0.55, 0.15)) / 0.36; vec3 k = vec3(0.62, 0.40, 0.10); c.rgb = l < 1.0 ? k * pow(l, 1.1) : mix(k, vec3(1.0, 0.94, 0.70), clamp((l - 1.0) / 1.5, 0.0, 1.0)); } float lum = dot(c.rgb, vec3(0.35, 0.5, 0.15)); float gold = smoothstep(0.05, 0.25, c.r - c.b) * smoothstep(0.18, 0.75, lum); float t = TIME + seed * 5.0;
	float pos = fract(t / 4.6) * 2.6 - 0.6, g = (UV.x * 0.62 + UV.y) / 1.62, d = abs(g - pos); c.rgb += vec3(1.0, 0.86, 0.52) * gold * (0.95 * exp(-d * d * 900.0) + 0.40 * exp(-d * d * 60.0)) * c.a;
	vec2 cell = floor(UV * vec2(34.0, 52.0)); vec2 r = texture(noise, cell * 0.137 + 0.5).rg; vec2 q = fract(UV * vec2(34.0, 52.0)) - 0.5; float tw = pow(max(0.0, sin(t * (0.7 + r.x) + r.y * 60.0)), 40.0); float star = exp(-abs(q.x) * 9.0 - abs(q.y) * 34.0) + exp(-abs(q.y) * 9.0 - abs(q.x) * 34.0); c.rgb += vec3(1.0, 0.95, 0.75) * star * tw * step(0.60, r.x) * smoothstep(0.35, 0.7, lum) * c.a;
	c.rgb *= 1.0 - dark * 0.62; c.rgb = mix(c.rgb * (1.0 + lightup * 2.0), vec3(1.0, 0.95, 0.85), flash); float n = texture(noise, UV * 0.7).r * 0.7 + UV.y * 0.5, e = burn * 1.35; float cut = smoothstep(e - 0.02, e + 0.02, 1.2 - n); c.rgb += vec3(1.0, 0.4, 0.06) * smoothstep(0.16, 0.0, abs(1.2 - n - e)) * step(0.001, burn) * 1.6; c.a *= cut; COLOR = vec4(c.rgb, c.a * COLOR.a);
}
