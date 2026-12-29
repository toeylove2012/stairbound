shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// What the effects of all cards are made of (vfx.gd builds the shapes, this gives them their matter). The measure is the Nameless Ronin: a white core, light round it, black that is really black.
// UV: x = which stroke + how far along it, y = across, -1..1 is the stroke itself, beyond it only light. COLOR: r = half width / 128 px, g = how fresh, b = 1 for a round shape (y from its middle), a = how much of it
uniform int mat = 0; uniform float t = 0.0; uniform float seed = 0.0; uniform float reach = 22.0; uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 c0 : source_color; uniform vec4 c1 : source_color; uniform vec4 c2 : source_color; uniform vec4 c3 : source_color; uniform vec4 c4 : source_color;
varying vec2 p;
void vertex() { p = VERTEX; }
vec3 n(vec2 q) { return texture(noise, q + seed).rgb; }
float big(vec2 q) { return n(q).r * 0.62 + n(q * 2.3 + 0.37).g * 0.38; }
void fragment() {
	float u = fract(UV.x), id = floor(UV.x), w = max(COLOR.r * 128.0, 0.5), hot = COLOR.g, op = COLOR.a, y = abs(UV.y), sy = UV.y, out_ = max(0.0, w * (y - 1.0)), in_ = w * (1.0 - y);
	float far = clamp(1.0 - out_ / reach, 0.0, 1.0), halo = far * far * far, body = smoothstep(-0.8, 0.8, in_), k = clamp(1.0 - y, 0.0, 1.0); vec3 c = vec3(0.0); float a = 0.0;
	if (mat == 0) { // light: a white core that cools to its colour, and the glow round it
		float core = smoothstep(0.30, 0.95, k + hot * 0.45) ; float run = 0.75 + 0.5 * n(vec2(u * 1.3 - t * 1.6, id * 0.37)).r;
		c = mix(c2.rgb, c3.rgb, smoothstep(0.0, 0.5, k)); c = mix(c, vec3(1.0), core * (0.55 + 0.45 * hot)); a = body * (0.80 + 0.2 * core); c = c * a * run + mix(c2.rgb, c3.rgb, 0.35) * halo * (1.0 - body) * (0.60 + 0.75 * hot); a = max(a, halo * 0.42);
	} else if (mat == 1) { // steel: a bright edge, a dark back, a thin light
		float side = sy * 0.5 + 0.5, grain = n(vec2(u * 0.5, side * 0.06 + id * 0.2)).g; c = mix(c1.rgb * 0.7, c3.rgb, smoothstep(0.25, 0.75, side + (grain - 0.5) * 0.5)); c = mix(c, vec3(1.0), smoothstep(0.80, 0.97, side)); float gl = exp(-pow((u - 0.15 - t * 3.2) * 6.0, 2.0)); c += vec3(1.0) * gl * 0.8; c = mix(c, vec3(1.0), hot * 0.75);
		a = body; c = c * a + mix(c2.rgb, vec3(1.0), 0.4) * halo * (1.0 - body) * (0.25 + 0.75 * hot); a = max(a, halo * 0.30);
	} else if (mat == 2) { // fire: eaten by the wind at its edges, white where it is thick, black smoke where it dies
		float f = big(vec2(p.x * 0.0052, p.y * 0.0040 + t * 0.95)) - 0.5; float e = 1.0 - y + f * 1.5 + 0.10; if (w < 5.0) e = mix(e, 1.0 - y, 0.5); e *= mix(0.6, 1.0, op);
		c = mix(c0.rgb * 0.8, c1.rgb, smoothstep(0.0, 0.18, e)); c = mix(c, c2.rgb, smoothstep(0.12, 0.34, e)); c = mix(c, c3.rgb, smoothstep(0.34, 0.62, e)); c = mix(c, c4.rgb, smoothstep(0.62, 0.95, e + hot * 0.25)); a = smoothstep(-0.02, 0.14, e);
		c = c * a + c2.rgb * halo * (1.0 - a) * 0.75; a = max(a, halo * 0.40);
	} else if (mat == 3) { // ice and glass: flat faces, a bright ridge, one can see through it
		float face = sy > 0.12 ? 0.36 : 0.78; float cr = n(vec2(u * 0.35 + id * 0.17, sy * 0.10)).b; face += (step(0.5, fract(u * 2.6 + sy * 0.7 + id * 0.31)) - 0.5) * 0.26; c = mix(c1.rgb, c3.rgb, clamp(face, 0.0, 1.0)); c = mix(c, vec3(1.0), smoothstep(0.10, 0.0, abs(sy - 0.12)) * 0.9 + smoothstep(0.62, 0.85, cr) * 0.35); float edge = smoothstep(3.2, 0.6, in_) * body; c = mix(c, c4.rgb, edge * 0.9);
		c = mix(c, vec3(1.0), hot * 0.6); a = body * 0.90; c = c * a + c3.rgb * halo * (1.0 - body) * (0.40 + 0.6 * hot); a = max(a, halo * 0.36);
	} else if (mat == 4) { // water: it runs, and it breaks into foam at the edge
		vec2 q = vec2(u * 0.9 - t * 1.1 + id * 0.3, sy * 0.16); float s = big(q); float e = 1.0 - y + (big(vec2(p.x, p.y) * 0.011 + vec2(0.0, t * 0.5)) - 0.5) * 0.9; a = smoothstep(0.02, 0.10, e); c = mix(c1.rgb, c2.rgb, smoothstep(0.30, 0.62, s + sy * 0.15)); c = mix(c, c3.rgb, smoothstep(0.56, 0.64, s)); float foam = smoothstep(0.30, 0.10, e) + smoothstep(0.68, 0.72, s) + hot * 0.7; c = mix(c, c4.rgb, clamp(foam, 0.0, 1.0));
		c = c * a * 0.98 + c3.rgb * halo * (1.0 - a) * 0.35; a = max(a, halo * 0.26);
	} else if (mat == 5) { // shadow: a hole in the light, violet where it ends, torn like smoke
		float f = big(p * 0.0062 + vec2(t * 0.24, t * 0.55)) - 0.5; float e = 1.0 - y + f * 1.25 + 0.06; a = smoothstep(0.0, 0.16, e); float rim = smoothstep(0.0, 0.10, e) * smoothstep(0.46, 0.12, e); c = mix(c0.rgb * 0.25, c2.rgb * 1.25, rim); c = mix(c, c4.rgb, hot * rim * 0.9 + hot * 0.25 * a);
		c = c * a + c2.rgb * halo * (1.0 - a) * (0.55 + 0.6 * hot); a = max(a, halo * 0.55);
	} else if (mat == 6) { // poison: thick, it bubbles, it shines like slime
		vec2 q = p * 0.013 + vec2(0.0, t * 0.45); float s = n(q).b; float e = 1.0 - y + (big(p * 0.008 + vec2(0.0, t * 0.4)) - 0.5) * 1.0; a = smoothstep(0.0, 0.10, e); c = mix(c0.rgb, c2.rgb, smoothstep(0.02, 0.55, e)); c = mix(c, c1.rgb, smoothstep(0.55, 0.75, s) * 0.8); c = mix(c, c4.rgb, smoothstep(0.80, 0.90, s) * 0.9 + smoothstep(0.55, 0.75, -sy * (1.0 - COLOR.b)) * smoothstep(0.2, 0.4, e) * 0.5); c = mix(c, c3.rgb, smoothstep(0.24, 0.06, e) + hot * 0.4);
		c = c * a + c2.rgb * halo * (1.0 - a) * 0.60; a = max(a, halo * 0.38);
	} else if (mat == 7) { // stone, dust, wood, dough: lit from above, rough, no light of its own
		float g1 = big(p * 0.010 + id * 0.13), e = 1.0 - y + (g1 - 0.5) * 0.85; a = smoothstep(0.02, 0.16, e); float lit = clamp(0.55 - sy * 0.42 * (1.0 - COLOR.b) + (n(p * 0.022).g - 0.5) * 1.1 - (n(p * 0.022 + vec2(0.0, 0.016)).g - 0.5) * 1.1 + 0.25 * k, 0.0, 1.0); c = mix(c1.rgb * 0.75, c2.rgb, smoothstep(0.1, 0.5, lit)); c = mix(c, c3.rgb, smoothstep(0.5, 0.95, lit)); c = mix(c, c4.rgb, hot * 0.7);
		c = c * a + c3.rgb * halo * (1.0 - a) * 0.22 * (0.4 + hot); a = max(a, halo * 0.30 * (1.0 - hot * 0.5));
	} else if (mat == 8) { // wind: many thin lines that run along it
		float s = n(vec2(u * 0.55 - t * 1.5 + id * 0.21, sy * 0.33 + id * 0.4)).g, fine = n(vec2(u * 0.3 - t * 1.2, sy * 0.9 + id * 0.7)).r; float l = smoothstep(0.42, 0.72, s) * 0.8 + smoothstep(0.52, 0.70, fine) * 0.7; float soft = smoothstep(0.0, 0.5, k); c = mix(c2.rgb, c4.rgb, clamp(l * 0.8 + hot * 0.6, 0.0, 1.0)); a = soft * clamp(0.26 + l * 0.75 + hot * 0.5, 0.0, 1.0);
		c = c * a + c3.rgb * halo * (1.0 - soft) * 0.28; a = max(a, halo * 0.22);
	} else if (mat == 9) { // raw magic, lightning: a white wire that trembles in coloured air
		float z = n(vec2(u * 2.2 + id * 0.3, t * 2.2)).r - 0.5, core = smoothstep(0.42, 0.06, abs(sy * (1.0 - COLOR.b) + z * 0.8 * (1.0 - COLOR.b) + COLOR.b * y * 0.9)); float cloud = big(p * 0.009 + vec2(t * 0.6, -t * 0.5)); c = mix(c1.rgb, c3.rgb, smoothstep(0.35, 0.72, cloud)); c = mix(c, vec3(1.0), clamp(core + hot * 0.5, 0.0, 1.0)); a = smoothstep(0.0, 0.35, k) * (0.62 + 0.38 * core);
		c = c * a + mix(c2.rgb, c3.rgb, 0.3) * halo * (0.75 + 0.8 * hot) * (1.0 - a * 0.7); a = max(a, halo * 0.45);
	}
	COLOR = vec4(c, clamp(a, 0.0, 1.0)) * clamp(op, 0.0, 1.0);
}
