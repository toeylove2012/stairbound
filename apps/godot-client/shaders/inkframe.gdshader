shader_type canvas_item;
// One drawing in black and white at the moment of the blow: the table as ink, lines running in to the place that is struck.
uniform sampler2D seen : hint_screen_texture, filter_linear; uniform vec2 at = vec2(0.5); uniform float ratio = 1.78; uniform float night = 0.0; uniform vec4 lit : source_color = vec4(1.0, 0.1, 0.05, 1.0); // night: the drawing of the Ronin, black, with one colour of light
float h1(float n) { return fract(sin(n * 78.233) * 43758.5453); }
void fragment() {
	vec3 c = texture(seen, SCREEN_UV).rgb; float l = dot(c, vec3(0.3, 0.59, 0.11)); vec2 d = (SCREEN_UV - at) * vec2(ratio, 1.0); float r = length(d); float a = atan(d.y, d.x) / TAU + 0.5; float k = floor(a * 150.0); float w = abs(fract(a * 150.0) - 0.5); float ray = step(w, (0.08 + 0.34 * h1(k)) * smoothstep(0.20 + 0.35 * h1(k + 9.0), 0.95, r)); float glow = smoothstep(0.30, 0.0, r);
	float v = step(0.40 - 0.30 * glow, l); v = max(v, ray); COLOR = vec4(mix(vec3(0.015, 0.02, 0.07), vec3(0.93, 0.97, 1.0), v), 1.0);
	if (night > 0.5) { float fig = step(0.34, l); vec3 far = lit.rgb * (0.9 * fig * smoothstep(0.62, 0.10, r) + 1.1 * ray * smoothstep(1.3, 0.2, r)); COLOR = vec4(mix(far, vec3(1.0) * fig, smoothstep(0.20, 0.13, r)) + vec3(0.012, 0.006, 0.010), 1.0); }
}
