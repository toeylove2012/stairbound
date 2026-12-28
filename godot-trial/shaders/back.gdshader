shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled, cull_disabled;
uniform sampler2D pic : source_color, filter_linear;
void fragment() { ALBEDO = texture(pic, SCREEN_UV).rgb; }
