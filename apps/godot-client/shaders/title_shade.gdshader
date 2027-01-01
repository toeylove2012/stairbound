shader_type canvas_item; render_mode unshaded;
// The dark behind the name: gold letters over the gold stair would be lost (the owner, 1 Jan 2027)
uniform float power = 0.85; uniform float upto = 9999.0;
void fragment() { float v = texture(TEXTURE, UV).r; float x = UV.x * 1420.0 - 90.0; COLOR = vec4(0.02, 0.015, 0.06, smoothstep(0.02, 0.50, v) * power * (1.0 - smoothstep(upto - 70.0, upto + 80.0, x))); }
