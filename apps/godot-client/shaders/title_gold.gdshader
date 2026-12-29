shader_type canvas_item;
// The painted name in gold: heat makes it white and molten, a light runs over it. alive: the light comes by itself every few seconds (the menu).
uniform float heat = 0.0; uniform float dim = 1.0; uniform float glint = -400.0; uniform vec2 at = vec2(0.0); uniform vec2 size = vec2(1240.0, 269.0); uniform bool alive = false;
void fragment() {
	vec4 c = texture(TEXTURE, UV); vec2 q = at + UV * size; float l = dot(c.rgb, vec3(0.3, 0.55, 0.15)); float g = alive ? mix(-300.0, 1700.0, fract(TIME / 5.6) * 2.6) : glint;
	float band = exp(-pow((q.x + (q.y - 135.0) * 0.55 - g) / 46.0, 2.0)), thin = exp(-pow((q.x + (q.y - 135.0) * 0.55 - g + 96.0) / 12.0, 2.0)) * 0.5; float warm = alive ? 0.06 * sin(TIME * 1.7 + q.x * 0.006) + 0.03 * sin(TIME * 7.3) : 0.0;
	vec3 o = mix(vec3(l), c.rgb, 1.18) * vec3(1.26, 1.12, 0.92) * dim * (1.0 + warm); vec3 melt = mix(vec3(0.95, 0.22, 0.03), vec3(1.0, 0.86, 0.42), smoothstep(0.10, 0.75, l + heat * 0.45)); melt = mix(melt, vec3(1.0, 0.99, 0.94), smoothstep(0.72, 1.0, heat)); o = mix(o, melt, smoothstep(0.0, 0.55, heat));
	o += (c.rgb * 1.5 + vec3(1.0, 0.86, 0.55) * pow(l, 1.5) * 1.2) * (band + thin); COLOR = vec4(o, c.a);
}
