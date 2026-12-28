shader_type spatial;
// The Ronin, painted: his own model sheet is his paint (tools/godot-engine/ronin_model.py). Lit by the low sun behind him, a soft light from the player's side and the glow of the water.
// COLOR = (sky seen, front or back of the sheet, matter, wind); CUSTOM0 = (bone / 17, bone / 17, share, along). `ghost` turns him into the ink that is left where he was.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform sampler2D front : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D rear : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D legs : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D cloak : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D hat : source_color, filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D katana : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 bone[51]; // seventeen bones, three rows each
uniform float t = 0.0; uniform vec3 wind = vec3(0.0); uniform float sway = 1.0; uniform float gone = 0.0; uniform float ghost = 0.0; uniform vec3 sun = vec3(1.0, 0.36, 0.12); uniform float sun_k = 1.0; uniform float glint = -1.0; uniform float aura = 0.0; uniform float stark = 0.0; uniform float fill = 1.0; uniform float bare = 9.0; // how much of the blade is out of the scabbard
varying vec3 nw; varying vec3 pw; varying vec3 lp; varying vec4 cu; varying float born; varying vec4 col;
vec3 put(int b, vec3 p, float w) { vec4 q = vec4(p, w); return vec3(dot(bone[b * 3], q), dot(bone[b * 3 + 1], q), dot(bone[b * 3 + 2], q)); }
void vertex() {
	cu = CUSTOM0; col = COLOR; int a = int(cu.x * 17.0 + 0.5), b = int(cu.y * 17.0 + 0.5); vec3 v = mix(put(a, VERTEX, 1.0), put(b, VERTEX, 1.0), cu.z), n = mix(put(a, NORMAL, 0.0), put(b, NORMAL, 0.0), cu.z); lp = VERTEX;
	float w = col.a, s = t * 3.0 - cu.w * 4.6 + VERTEX.x * 5.0; vec3 blow = w * (wind + vec3(sin(s) * 0.13, sin(s * 1.3 + 1.0) * 0.06 + 0.10 * aura, cos(s * 0.9) * 0.11) * sway); v += blow; v.y = max(v.y, 0.02); if (col.b > 0.95) { v = VERTEX; n = NORMAL; }
	n = normalize(n + w * sway * vec3(cos(s) * 0.5, 0.0, -sin(s * 0.9) * 0.4) - w * wind * 0.25);
	born = INSTANCE_CUSTOM.x; VERTEX = v; NORMAL = n; pw = (MODEL_MATRIX * vec4(v, 1.0)).xyz; nw = normalize((MODEL_MATRIX * vec4(n, 0.0)).xyz);
}
vec4 skin(float m, vec2 uv, float f) {
	if (m > 0.85) return vec4(texture(katana, uv).rgb, 1.0);
	if (m > 0.67) return texture(hat, uv);
	if (m > 0.52) { vec4 l = texture(legs, vec2(uv.x, (uv.y - 0.42808) / 0.57192)); return vec4(l.rgb, 1.0); }
	if (m > 0.40) return texture(cloak, uv);
	vec4 c = mix(texture(rear, uv), texture(front, uv), step(0.5, f)); return vec4(c.rgb, m > 0.1 && m < 0.2 ? c.a : 1.0);
}
void fragment() {
	float m = col.b; vec3 v = normalize(CAMERA_POSITION_WORLD - pw), n = normalize(nw); bool inside = dot(n, v) < 0.0; if (inside) n = -n;
	vec4 c4 = skin(m, UV, col.g); if (c4.a < 0.5 || (m > 0.95 && lp.z > bare)) discard;
	bool cloth = m > 0.1 && m < 0.5, straw = m > 0.67 && m < 0.8, steel = m > 0.95 && UV.x > 0.325, lack = m > 0.85 && !steel;
	vec3 alb = c4.rgb; float lum = dot(alb, vec3(0.3, 0.6, 0.1)); // the painter's strokes are relief too
	vec3 dx = dFdx(pw), dy = dFdy(pw); float hx = dFdx(lum), hy = dFdy(lum); vec3 g = (cross(dy, n) * hx + cross(n, dx) * hy); float dt = dot(dx, cross(dy, n)); if (abs(dt) > 1e-9) { g = g / dt; float l = length(g); g *= min(1.0, 9.0 / max(l, 1e-4)); n = normalize(n - g * (cloth ? 0.018 : 0.030)); }
	if (inside && cloth) alb *= 0.32; if (inside && straw) alb *= 0.16;
	if (straw) alb = mix(vec3(lum), alb, 0.62) * vec3(0.60, 0.55, 0.53); else if (m > 0.40 && m < 0.5) alb *= 1.25; else if (m < 0.4 || m > 0.5) alb *= 1.12;
	float sky = col.r; if (m < 0.05 && lp.y > 1.50) sky *= 0.30; // under the hat
	vec3 l = normalize(vec3(-0.35, 0.40, -0.85)); float d = max(dot(n, l) * 0.8 + 0.2, 0.0), nv = max(dot(n, v), 0.0), rim = pow(1.0 - nv, 3.0), up = n.y * 0.5 + 0.5; vec3 h = normalize(l + v);
	float key = max(dot(n, normalize(vec3(0.45, 0.75, 0.62))), 0.0);
	alb = pow(alb, vec3(1.22)) * 1.24;
	vec3 c = alb * (mix(vec3(0.30, 0.13, 0.13), vec3(0.46, 0.40, 0.60), up) * 0.72 * sky + vec3(1.05, 0.90, 0.84) * key * 1.10 * fill * mix(0.55, 1.0, sky) + sun * d * (straw ? 2.1 : 2.9) * sun_k * mix(0.4, 1.0, sky));
	c += sun * rim * sky * (0.10 + 0.95 * max(dot(n, normalize(vec3(l.x, 0.15, l.z))), 0.0)) * sun_k * (straw ? 0.45 : cloth ? 0.55 : 0.9);
	float gl = pow(max(dot(n, h), 0.0), lack ? 60.0 : 26.0); c += sun * gl * sun_k * sky * (lack ? 1.1 : cloth || straw ? 0.04 : 0.30 * smoothstep(0.05, 0.25, lum)) + vec3(0.9, 0.85, 0.8) * pow(max(dot(n, normalize(v + vec3(0.45, 0.75, 0.62))), 0.0), 40.0) * (lack ? 0.5 : cloth || straw ? 0.0 : 0.14) * sky;
	if (steel) { vec3 r = reflect(-v, n); c = alb * (vec3(0.50, 0.52, 0.66) + vec3(1.0) * key * 0.7 + sun * 1.3 * pow(max(dot(r, l), 0.0), 3.0)) + vec3(1.2, 1.2, 1.3) * pow(max(dot(r, normalize(vec3(0.3, 0.9, 0.35))), 0.0), 9.0) * 0.8; if (glint >= 0.0) c += vec3(1.6, 1.5, 1.4) * exp(-pow((lp.z - glint) * 9.0, 2.0)); }
	c += vec3(0.9, 0.05, 0.03) * aura * rim * 0.9;
	c = mix(c, vec3(0.008, 0.004, 0.010) + vec3(1.0, 0.93, 0.88) * smoothstep(0.45, 0.8, rim * (0.4 + max(dot(n, l), 0.0)) + (steel ? 1.0 : 0.0)), stark); float eat = gone; if (ghost > 0.0) eat = max(eat, clamp((t - born - 0.16) * 2.6, 0.0, 1.0));
	if (ghost > 0.0) { if (t < born) discard; c = vec3(0.030, 0.004, 0.010) + alb * vec3(0.62, 0.10, 0.09) * (0.35 + 0.65 * up) + vec3(1.0, 0.11, 0.05) * smoothstep(0.30, 0.85, rim) * (0.5 + 0.8 * exp(-(t - born) * 5.0)) + vec3(1.0, 0.5, 0.3) * exp(-(t - born) * 22.0) * 0.5; }
	if (eat > 0.0) { float q = texture(noise, lp.xy * 0.42 + lp.zx * 0.31).g * 0.75 + 0.25 * texture(noise, lp.yz * 1.2).r; q = smoothstep(0.2, 0.8, q); if (q < eat * 1.08) discard; c += vec3(1.0, 0.16, 0.05) * smoothstep(0.05, 0.0, q - eat * 1.08); }
	ALBEDO = c;
}
