shader_type spatial;
// Cut glass: each face has its own sparkle, its edges break the light into colours. Drawn as light over what lies behind it.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float t = 0.0; uniform float power = 1.0; uniform float inner = 0.0; uniform vec3 tint = vec3(0.75, 0.88, 1.0); uniform float spread = 1.0; varying vec3 pw; varying vec3 nw; varying vec4 x; varying vec3 lp;
void vertex() { x = CUSTOM0; lp = VERTEX; pw = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; nw = normalize(mat3(MODEL_MATRIX) * NORMAL); }
vec3 hue(float h) { return clamp(abs(mod(h * 6.0 + vec3(0.0, 4.0, 2.0), 6.0) - 3.0) - 1.0, 0.0, 1.0); }
void fragment() {
	vec3 v = normalize(CAMERA_POSITION_WORLD - pw), n = normalize(nw); float f = abs(dot(n, v)), fres = pow(1.0 - f, 2.2); vec3 r = reflect(-v, FRONT_FACING ? n : -n); float s = pow(max(0.0, dot(r, normalize(vec3(-0.35, 0.8, 0.45)))), 18.0) + 0.7 * pow(max(0.0, dot(r, normalize(vec3(0.6, 0.55, 0.3)))), 30.0) + 0.4 * pow(max(0.0, dot(r, normalize(vec3(0.0, 0.3, -0.9)))), 8.0);
	float e = smoothstep(0.86, 1.0, x.x), m = texture(noise, lp.xy * 0.35 + r.xy * 0.4).g; ALBEDO = (tint * (0.045 + 0.10 * m + fres * 0.45 + s * 0.95) + hue(r.x * 0.9 + r.y * 0.7 + t * 0.03) * (0.10 + 0.55 * s + 0.20 * fres) * spread + tint * e * 0.85 + vec3(1.0) * inner * (0.16 + 0.6 * m) ) * power;
}
