shader_type canvas_item;
// A Hero stands at the table without a frame: his cut-out portrait, a thin dark edge, running out softly at the foot. gold: the Golden Hero. ring > 0: only the light round him (he may strike: green, he is aimed at: red)
uniform vec4 ring : source_color = vec4(0.0); uniform float gold = 0.0; uniform vec4 rim : source_color = vec4(1.0, 0.81, 0.53, 0.5); uniform bool mirror = false;
varying vec4 tint;
void vertex() { tint = COLOR; }
float al(sampler2D t, vec2 u) { return u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0 ? 0.0 : texture(t, u).a; }
void fragment() {
	vec2 u = mirror ? vec2(1.0 - UV.x, UV.y) : UV; u = (u - 0.5) * 1.16 + 0.5; u.y -= 0.06; float foot = smoothstep(1.0, 0.84, u.y); vec4 c = u.x < 0.0 || u.y < 0.0 || u.x > 1.0 || u.y > 1.0 ? vec4(0.0) : texture(TEXTURE, u);
	float near = 0.0, far = 0.0; for (int i = 0; i < 12; i++) { float a = float(i) * 0.5236; vec2 d = vec2(cos(a), sin(a)); near = max(near, al(TEXTURE, u + d * 0.012)); far += al(TEXTURE, u + d * 0.035) + al(TEXTURE, u + d * 0.065); } far /= 24.0;
	if (ring.a > 0.0) { COLOR = vec4(mix(ring.rgb, vec3(1.0), near * 0.35), max(near, smoothstep(0.0, 0.55, far)) * (1.0 - c.a * 0.9) * ring.a * foot); }
	else {
		float l = dot(c.rgb, vec3(0.3, 0.55, 0.15)); vec3 g = mix(vec3(0.42, 0.22, 0.04), vec3(1.0, 0.90, 0.58), smoothstep(0.05, 0.85, l)) * (0.70 + l * 0.75); c.rgb = mix(c.rgb, g, 0.34 * gold); float s = u.x + u.y * 0.6 - fract(TIME / 4.4) * 4.0 + 0.9; c.rgb += vec3(1.0, 0.82, 0.42) * (exp(-s * s * 90.0) * (0.30 + l * 0.6)) * gold;
		float e = near * (1.0 - c.a); vec4 o = vec4(rim.rgb, smoothstep(0.0, 0.6, far) * rim.a * 0.55 * (1.0 - c.a)); o.rgb = mix(o.rgb, vec3(0.03, 0.035, 0.09), e * 0.9); o.a = max(o.a, e * 0.9); COLOR = vec4(mix(o.rgb, c.rgb, c.a), max(c.a, o.a)) * vec4(tint.rgb, tint.a * foot);
	}
}
