shader_type spatial;
// Pampas grass round the water. INSTANCE_CUSTOM: phase, height, lean, random. `cut` : their heads slide off a moment after the click.
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform float t = 0.0; uniform float grow = 1.0; uniform float wind = 0.3; uniform float cut = -1.0; uniform float light = 1.0; varying float h; varying float pl; varying float rr;
void vertex() { vec4 c = INSTANCE_CUSTOM; vec3 o = MODEL_MATRIX[3].xyz; h = VERTEX.y; pl = COLOR.r; rr = c.w; float H = (0.7 + 1.0 * c.y) * grow, b = h * h * (c.z - 0.5) * 0.9 + h * h * (sin(t * 1.7 + o.x * 0.8 + c.x * 5.0) * 0.16 + 0.35) * wind; vec3 p = o + INV_VIEW_MATRIX[0].xyz * VERTEX.x * (1.1 - pl * 0.35) + vec3(b, h * H, b * 0.2);
	if (cut >= 0.0 && h > 0.52) { float k = max(0.0, cut - 0.08 * c.x); p += vec3(0.55 * k, -2.2 * k * k, 0.0); p.y = max(p.y, 0.02); } POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0); }
void fragment() { float e = 1.0 - abs(UV.x - 0.5) * 1.6; ALBEDO = mix(vec3(0.10, 0.045, 0.045), mix(vec3(0.30, 0.13, 0.11), vec3(0.80, 0.47, 0.32), rr) * e, pl * (0.35 + 0.65 * light)) * (0.6 + 0.6 * h); }
