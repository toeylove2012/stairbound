shader_type canvas_item;
// Flurry: two strands of wind go round the minion, one for each blow it has. The near half of a strand is drawn over it (front), the far half behind it.
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform bool front = true; uniform vec2 strands = vec2(1.0); uniform float seed = 0.0; const vec2 SIZE = vec2(250.0, 250.0);
// one strand: an ellipse round the body, brightest at its head, thin at its tail; returns light and body of the wind
vec2 strand(vec2 p, float cy, float tilt, vec2 r, float at, float len, float w, float n) {
	p -= vec2(0.0, cy); float c = cos(tilt), s = sin(tilt); p = vec2(c * p.x + s * p.y, -s * p.x + c * p.y);
	vec2 q = p / r; float l = length(q); float d = (l - 1.0) / max(length(q / r) / max(l, 1e-3), 1e-4); float a = atan(q.y, q.x); // a grows clockwise, below = near
	float back = mod(at - a, TAU) / len; if (back > 1.0) return vec2(0.0);
	float near = smoothstep(-0.10, 0.22, sin(a)); float side = front ? near : 1.0 - near;
	float taper = pow(1.0 - back, 0.75) * smoothstep(0.0, 0.05, back); d += (texture(noise, vec2(a * 0.16 + n, TIME * 0.10 + n)).g - 0.5) * 13.0 * back; // it frays towards the tail
	float width = w * (0.25 + 0.75 * taper); float x = d / width; float hair = texture(noise, vec2(back * 0.55 - TIME * 0.22 + n, d * 0.030 + n * 3.1)).r;
	float body = exp(-x * x * 1.1) * taper; float core = exp(-pow(x + 0.35, 2.0) * 9.0) * taper; float thread = smoothstep(0.52, 0.80, hair) * exp(-x * x * 0.35) * taper;
	return vec2(core + thread * 0.75, body * (0.35 + 0.8 * hair) + thread * 0.5) * side;
}
void fragment() {
	vec2 p = (UV - 0.5) * SIZE; float t = TIME * 3.4 + seed; vec2 c = vec2(0.0); float bob = sin(TIME * 1.3 + seed) * 5.0;
	if (strands.x > 0.0) { c += strand(p, 26.0 + bob, 0.16, vec2(84.0, 25.0), t, 5.2, 13.0, 0.13 + seed) * strands.x; c += strand(p, 36.0 + bob, 0.10, vec2(76.0, 19.0), t - 0.5, 3.8, 5.5, 0.57 + seed) * strands.x * 0.8; }
	if (strands.y > 0.0) { c += strand(p, -26.0 - bob, -0.20, vec2(77.0, 24.0), t * 1.18 + 2.6, 5.0, 12.0, 0.31 + seed) * strands.y; c += strand(p, -39.0 - bob, -0.13, vec2(66.0, 17.0), t * 1.18 + 2.1, 3.6, 5.0, 0.83 + seed) * strands.y * 0.8; }
	float light = clamp(c.x, 0.0, 1.0), a = clamp(c.y * 1.25 + light, 0.0, 1.0) * (front ? 1.0 : 0.8);
	COLOR = vec4(mix(mix(vec3(0.04, 0.30, 0.38), vec3(0.46, 0.90, 0.88), clamp(c.y * 1.3, 0.0, 1.0)), vec3(0.95, 1.0, 0.99), light), a) * vec4(1.0, 1.0, 1.0, COLOR.a);
}
