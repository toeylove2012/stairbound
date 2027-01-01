shader_type canvas_item;
// The sea that comes with the Captain: it lies on the board, under every minion, and the board is seen through it. (entry.gd)
// First a dark hole under his seat; when he breaks out of it one wave runs over the whole table and leaves a film of water that draws back to him.
uniform sampler2D screen : hint_screen_texture, filter_linear; uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec2 from = vec2(-400.0, -100.0); uniform vec2 size = vec2(2400.0, 1100.0); uniform vec2 at = vec2(800.0, 560.0);
uniform float clock = 0.0; uniform float open = 0.0; uniform float t = -1.0; uniform float swirl = 0.0; uniform float flat_ = 1.65;
varying vec2 w;
void vertex() { w = from + UV * size; }
float n(vec2 q) { return texture(noise, q).r * 0.62 + texture(noise, q * 2.3 + 0.37).g * 0.38; }
float lace(vec2 q, float wide) { float a = texture(noise, q + vec2(clock * 0.012, clock * 0.02)).r, b = texture(noise, q * 1.35 - vec2(clock * 0.016, 0.0) + 0.5).g; return smoothstep(wide, 0.0, abs(a - b)); } // foam lies in threads
void fragment() {
	vec2 q = (w - at) * vec2(1.0, flat_); float r = length(q), an = atan(q.y, q.x); vec2 dir = q / max(r, 1.0);
	float wob = n(vec2(an * 0.32, clock * 0.10)) - 0.5; float fine = n(w / 420.0 + vec2(0.0, clock * 0.05)) - 0.5;
	vec2 tw = vec2(cos(swirl * 260.0 / (r + 60.0)), sin(swirl * 260.0 / (r + 60.0))); vec2 z = vec2(q.x * tw.x - q.y * tw.y, q.x * tw.y + q.y * tw.x) / 520.0;
	float hole = smoothstep(7.0, -5.0, r - 150.0 * open * (1.0 + wob * 0.55)); // the hole
	float front = t < 0.0 ? 0.0 : 1750.0 * (1.0 - exp(-1.05 * t)); float edge = r + wob * 150.0 * min(1.0, front / 500.0) + fine * 46.0; float run = t < 0.0 ? 0.0 : clamp(1.0 - t / 1.25, 0.0, 1.0); // how strong the wave still is
	float behind = front - edge; float crest = t < 0.0 ? 0.0 : smoothstep(0.0, 10.0, behind) * smoothstep(150.0 + 120.0 * min(t, 1.0), 12.0, behind) * run; float lip = t < 0.0 ? 0.0 : smoothstep(-5.0, 2.0, behind) * smoothstep(34.0, 10.0, behind + fine * 50.0) * smoothstep(0.0, 0.35, run);
	float back_ = t < 0.0 ? 0.0 : mix(2100.0, 0.0, smoothstep(0.75, 2.5, t)); float film = t < 0.0 ? 0.0 : smoothstep(0.0, 30.0, behind) * smoothstep(26.0, -26.0, r - back_ * (1.0 + wob * 0.5) + fine * 260.0) * smoothstep(2.6, 1.7, t); // it draws back to where he stands
	float wet = clamp(max(film * 0.62, crest), 0.0, 1.0);
	float h1 = n(z * 1.3 + vec2(clock * 0.03, 0.0)), h2 = n(z * 1.3 + vec2(clock * 0.03, 0.02)); vec2 bend = vec2(h1 - 0.5, h1 - h2) * 0.030 * max(wet, hole) + dir * crest * 0.022; vec3 c = texture(screen, SCREEN_UV + bend).rgb; float a = clamp(max(max(wet, hole), lip), 0.0, 1.0);
	vec3 deep = vec3(0.010, 0.075, 0.125), mid = vec3(0.030, 0.30, 0.38), light = vec3(0.30, 0.82, 0.80), foam = vec3(0.90, 1.0, 0.97);
	c = mix(c, c * vec3(0.42, 0.78, 0.86) + mid * 0.16, wet); // thin water
	c = mix(c, mix(mid, light, smoothstep(0.40, 0.66, n(q / 300.0 - dir * t * 1.4))), crest * 0.80); // the body of the wave
	float ring = lace(z * 1.9, 0.030); c += light * lace(w / 560.0, 0.022) * film * 0.55 * smoothstep(2.3, 1.2, t); // light on the film
	vec3 well = mix(deep, mid, smoothstep(40.0, 150.0, r) * 0.75 + ring * 0.35); well = mix(well, light, ring * smoothstep(60.0, 140.0, r) * 0.55); float rim = smoothstep(26.0, 3.0, abs(r - 150.0 * open * (1.0 + wob * 0.55)) + fine * 20.0); c = mix(c, well, hole * 0.94); c = mix(c, foam, rim * smoothstep(0.02, 0.25, open) * 0.85); a = max(a, rim * smoothstep(0.02, 0.25, open));
	float ripple = smoothstep(0.80, 1.0, sin(r * 0.11 - clock * 9.0)) * smoothstep(340.0, 150.0, r) * smoothstep(120.0, 170.0, r) * open * (t < 0.0 ? 1.0 : 0.0); c = mix(c, light, ripple * 0.35); a = max(a, ripple * 0.35);
	c = mix(c, foam, clamp(lip * (0.72 + 0.28 * step(0.0, fine + 0.1)) + crest * lace(q / 330.0 - dir * t * 1.2, 0.045) * 0.9, 0.0, 1.0));
	COLOR = vec4(c, a);
}
