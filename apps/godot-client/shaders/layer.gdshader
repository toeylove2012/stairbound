shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
// One layer of a great effect: a picture painted on black, shown as light. What the scenes do with it: it spins, it lies on the floor, it is torn up by noise, it trembles like something under water, it comes out of a surface, it runs as a film (pictures in rows). (entry.gd)
uniform sampler2D noise : repeat_enable, filter_linear_mipmap; uniform float clock = 0.0;
uniform float spin = 0.0; uniform float gone = 0.0; uniform float wave = 0.0; uniform float gain = 1.0; uniform float grey = 0.0; uniform float body = 0.0; // body: 0 = only light, 1 = it also hides what is behind it, 2 = it is a thing with an edge of its own (the alpha of the picture)
uniform vec4 tint : source_color = vec4(1.0); uniform vec4 edge : source_color = vec4(0.6, 1.0, 0.95, 1.0); uniform float cut = 2.0; // cut: below this height of the picture nothing is seen yet (foam at the line)
uniform vec2 sheet = vec2(1.0); uniform float frame = 0.0; uniform vec2 ratio = vec2(1.0);
varying float seen; void vertex() { seen = COLOR.a; } // not COLOR.a below: there it already holds the alpha of the whole sheet
vec4 pic(sampler2D tex, vec2 uv, float f) { vec2 c = vec2(mod(f, sheet.x), floor(f / sheet.x)); return texture(tex, (c + clamp(uv, 0.002, 0.998)) / sheet); }
void fragment() {
	vec2 q = UV - 0.5; float s = sin(spin), k = cos(spin); q = vec2(q.x * k - q.y * s, q.x * s + q.y * k); vec2 uv = q + 0.5;
	float n1 = texture(noise, UV * ratio * 0.9 + vec2(0.0, clock * 0.22)).r, n2 = texture(noise, UV * ratio * 1.9 + vec2(clock * 0.13, -clock * 0.1)).g; uv += (vec2(n1, n2) - 0.5) * wave;
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0); vec3 c; float own = body > 1.0 ? texture(TEXTURE, clamp(uv, 0.0, 1.0)).a : 0.0; float last = sheet.x * sheet.y - 1.0;
	if (last > 0.5) { float f = clamp(frame, 0.0, last); vec4 z = mix(pic(TEXTURE, uv, floor(f)), pic(TEXTURE, uv, min(floor(f) + 1.0, last)), fract(f)); c = z.rgb; own = z.a; } else c = texture(TEXTURE, uv).rgb;
	c = max(c - 0.035, 0.0) * 1.036 * inside; float lum = max(c.r, max(c.g, c.b));
	float e = n1 * 0.65 + n2 * 0.35 + 0.12; float open = smoothstep(gone * 1.25 - 0.10, gone * 1.25 + 0.06, e); float burn = smoothstep(0.0, 0.05, gone) * smoothstep(gone * 1.25 + 0.16, gone * 1.25, e) * open;
	float line = cut + (n2 - 0.5) * 0.06; float up = smoothstep(line + 0.012, line - 0.012, UV.y); float foam = smoothstep(0.055, 0.0, abs(UV.y - line)) * up * step(cut, 1.2);
	c = mix(c, vec3(dot(c, vec3(0.36, 0.48, 0.16)) * 1.25), grey); // grey: a picture of fire can be dust
	c = c * tint.rgb * gain * open * up; c += edge.rgb * (burn * lum * 2.2 + foam * lum * 1.6); float a = (body > 1.0 ? own * (body - 1.0) : clamp(lum * 2.4, 0.0, 1.0) * body) * open * up;
	COLOR = vec4(c * seen * tint.a, a * seen * tint.a);
}
