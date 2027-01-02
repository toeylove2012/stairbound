// Every card is lit by the lantern that carries its price (the owner's "make the art our own", 2 Jan 2027): it is night, the light is warm and comes from the upper left corner, the far corner lies in the dark.
// `day`: how much daylight was painted (0 = a night picture, left nearly as it is; data.day, measured by build_client.py). `lit`: 1 = the lantern burns, 0 = it is out (the card cannot be paid). q: place in the frame, 0..1, y down.
uniform float day = 0.0; uniform float lit = 1.0; uniform float lamp = 1.0; uniform float seed_ = 0.0;
vec3 night(vec3 a, vec2 q, float asp) {
	vec3 w = vec3(0.3, 0.59, 0.11); float l = dot(a, w); vec3 c = pow(max(a, vec3(0.0)), vec3(1.0 + 0.55 * day)) * (1.0 - 0.30 * day); float n = dot(c, w);
	c = mix(c, vec3(n), 0.34 * day); c *= mix(vec3(1.0), vec3(0.64, 0.78, 1.32), (0.10 + 0.66 * day) * (1.0 - 0.5 * smoothstep(0.55, 1.0, n))); c += vec3(0.010, 0.014, 0.040) * day * (1.0 - n);
	c *= 1.0 - 0.34 * day * smoothstep(0.75, 0.0, q.y) * smoothstep(0.35, 0.8, l);
	float d = length(vec2((q.x + 0.02) * asp, q.y)); float flick = 1.0 + 0.05 * sin(TIME * 2.3 + seed_) * sin(TIME * 5.1 + seed_ * 1.7); float g = exp(-pow(d * 1.75, 2.0)) * lit * lamp * flick;
	c = c * (1.0 + g * vec3(1.55, 0.95, 0.40) * (0.55 + 0.75 * day)) + g * vec3(0.16, 0.085, 0.02) * (0.35 + 0.9 * l);
	float f = length(vec2((q.x - 1.0) * asp, q.y - 1.0)); c *= 1.0 - 0.30 * exp(-pow(f * 1.9, 2.0)); return clamp(c * (1.0 - (1.0 - lit) * 0.30), 0.0, 1.0);
}
