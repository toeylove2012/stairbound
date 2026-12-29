shader_type canvas_item; render_mode blend_add, unshaded;
// The light round the name. upto: how far the name is already there (in its own units)
uniform float power = 0.3; uniform float upto = 9999.0; uniform bool alive = false; uniform vec3 tint : source_color = vec3(1.0, 0.55, 0.16);
void fragment() { float v = texture(TEXTURE, UV).r; float x = UV.x * 1420.0 - 90.0; float p = alive ? 0.20 + 0.07 * sin(TIME * 1.1) : power; COLOR = vec4((tint * v + vec3(1.0, 0.9, 0.7) * pow(v, 4.0) * max(0.0, p - 0.5)) * p * (1.0 - smoothstep(upto - 70.0, upto + 80.0, x)), 1.0); }
