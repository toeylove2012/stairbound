shader_type canvas_item;
// A picture that lies in a steel plate: its corners are cut like the opening of the plate, so that it never pokes over the rim (pages.gd notch)
uniform vec2 size = vec2(100.0); uniform float cut = 14.0; uniform float foot = 0.0; varying vec2 p;
void vertex() { p = VERTEX; }
void fragment() {
	COLOR.rgb *= 1.0 - 0.94 * smoothstep(size.y - foot * 1.9, size.y - foot * 0.75, p.y) * step(0.5, foot); // the name stands on the dark foot of the picture
	vec2 q = min(p, size - p); COLOR.a *= smoothstep(-0.7, 0.7, (q.x + q.y - cut) * 0.7071) * smoothstep(0.0, 1.0, min(q.x, q.y) + 0.5);
}
