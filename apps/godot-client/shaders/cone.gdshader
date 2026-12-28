shader_type spatial;
// The light of the lamp in the air, with dust in it.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float amount = 0.0; uniform vec3 tint = vec3(1.0, 0.66, 0.36);
void fragment() { float y = UV.y, w = mix(0.10, 0.48, y), x = abs(UV.x - 0.5), e = smoothstep(w, w * 0.35, x); float n = texture(noise, vec2((UV.x - 0.5) / w * 0.12 + t * 0.012, y * 0.22 - t * 0.02)).g; ALBEDO = tint * amount * e * (smoothstep(0.0, 0.10, y) * smoothstep(1.0, 0.55, y)) * (0.10 + 0.16 * n); }
