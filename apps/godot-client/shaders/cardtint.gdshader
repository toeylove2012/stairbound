shader_type canvas_item;
// The silver card frame in the colour of its class (the owner's picture, 2 Jan 2027): dark places take the colour, high places stay nearly white, the text panel stays dark
uniform vec3 col = vec3(0.36, 0.31, 0.47); uniform float gain = 1.0;
void fragment() {
	vec4 c = texture(TEXTURE, UV); float l = dot(c.rgb, vec3(0.3, 0.55, 0.15)) / 0.40 * gain; vec3 t = l < 1.0 ? col * pow(l, 1.05) : mix(col, vec3(1.0, 0.97, 0.92), clamp((l - 1.0) / 1.7, 0.0, 1.0)); COLOR = vec4(mix(t, c.rgb, 0.10), c.a * COLOR.a);
}
