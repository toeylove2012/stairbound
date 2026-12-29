shader_type canvas_item;
// The Golden Hero: warm metal light on his picture, a gleam that crosses it now and then, slow glitter in the bright parts.
uniform float strength = 1.0;
void fragment() {
	vec4 c = COLOR; float l = dot(c.rgb, vec3(0.3, 0.55, 0.15)); vec3 g = mix(c.rgb, mix(vec3(0.42, 0.22, 0.04), vec3(1.0, 0.90, 0.58), smoothstep(0.05, 0.85, l)) * (0.70 + l * 0.75), 0.34 * strength);
	float s = UV.x + UV.y * 0.6 - fract(TIME / 4.4) * 4.0 + 0.9; float band = exp(-s * s * 90.0) + 0.5 * exp(-(s + 0.12) * (s + 0.12) * 900.0); float gl = pow(max(0.0, sin(UV.x * 61.0 + sin(UV.y * 47.0 + TIME * 0.9) * 2.6 + TIME * 0.7)), 22.0) * smoothstep(0.45, 0.85, l);
	g += vec3(1.0, 0.82, 0.42) * (band * (0.30 + l * 0.6) + gl * 0.35) * strength; COLOR = vec4(g, c.a);
}
