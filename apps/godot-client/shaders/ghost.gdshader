shader_type spatial;
// One colour of a card: three of these on top of each other are the card again.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D pic : source_color, filter_linear; uniform vec4 rect = vec4(0.0, 0.0, 0.25, 1.0); uniform vec3 mask = vec3(1.0); uniform float amount = 1.0; uniform float line = 0.0; uniform float t = 0.0;
void fragment() { vec4 c = texture(pic, rect.xy + UV * rect.zw); float l = dot(c.rgb, vec3(0.35, 0.5, 0.15)); ALBEDO = (mix(c.rgb, vec3(l * 1.5), 0.75) * mask * (1.0 + 0.12 * sin(UV.y * 90.0 + t * 20.0) * line) + mask * line * c.a * 0.10) * amount; }
