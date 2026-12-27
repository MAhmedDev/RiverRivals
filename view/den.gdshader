shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://view/screen.gdshaderinc"
// The floor of an animal's den, a different one for each: the animal's sign in the middle and a border that belongs to it. The cat has paw prints
// walking round on cut stone, the gull waves round the planks of a boat, the crab scallop shells round pebbles.
// The border is lit while the animal is at home. While it is away the light runs round once, and is full when it comes back.
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 hue : source_color = vec4(1.0);
uniform int sign_ = 0;               // 0 a paw, 1 a fish, 2 a crab, 3 a tortoise, 4 a hoof, 5 a pangolin
uniform float size = 4.4;
instance uniform float home = 1.0;   // 1 the animal is in
instance uniform float turn = 0.0;   // how much of the wait is over
global uniform sampler2D ground_tex : filter_linear, repeat_disable;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = textureLod(ground_tex, (wp.xz + vec2(40.0)) / vec2(240.0, 180.0), 0.0).r;
	VERTEX.y += clamp(h, -0.16, 0.6) + 0.035 - wp.y; wp.y = h;
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
vec2 rings(vec2 q, float w, float len) {
	float r = length(q); float i = floor(r / w); float n = max(5.0, floor(6.2832 * (i + 0.5) * w / len)); float a = atan(q.y, q.x) / 6.2832 * n + i * 0.37; float f = fract(a); float g = fract(r / w);
	float gap = min(min(g, 1.0 - g) * w, min(f, 1.0 - f) * 6.2832 * r / n); float aa = fwidth(r) * 0.8; return vec2(smoothstep(0.02 - aa, 0.05 + aa, gap), hash(vec2(floor(a), i)));
}
float oval(vec2 p, vec2 c, vec2 r, float t) { p -= c; p = vec2(cos(t) * p.x + sin(t) * p.y, cos(t) * p.y - sin(t) * p.x); return (length(p / r) - 1.0) * min(r.x, r.y); }
float emblem(vec2 p) {
	vec2 m = vec2(abs(p.x), p.y);
	if (sign_ == 0) return min(min(oval(p, vec2(0.0, 0.42), vec2(0.78, 0.62), 0.0), oval(m, vec2(0.36, -0.68), vec2(0.27, 0.40), 0.12)), oval(m, vec2(0.98, -0.22), vec2(0.25, 0.37), 0.45));
	if (sign_ == 1) {
		float body = max(length(p - vec2(-0.25, 0.95)) - 1.55, length(p - vec2(-0.25, -0.95)) - 1.55);
		float tail = max(max(0.85 - p.x, p.x - 1.55), abs(p.y) - (p.x - 0.72) * 0.85);
		return max(min(body, tail), 0.12 - length(p - vec2(-0.98, -0.12)));
	}
	if (sign_ == 3) {      // seen from above
		float shell = oval(p, vec2(0.0, 0.05), vec2(0.86, 1.00), 0.0); float seams = min(abs(length(p - vec2(0.0, 0.05)) - 0.46), max(abs(sin(atan(p.y - 0.05, p.x) * 3.0)) * length(p), 0.46 - length(p - vec2(0.0, 0.05))));
		float feet = min(oval(m, vec2(0.86, -0.72), vec2(0.22, 0.36), 0.8), oval(m, vec2(0.84, 0.82), vec2(0.20, 0.32), 2.3));
		return min(max(shell, 0.05 - seams), min(feet, min(oval(p, vec2(0.0, -1.24), vec2(0.27, 0.34), 0.0), oval(p, vec2(0.0, 1.18), vec2(0.09, 0.24), 0.0))));
	}
	if (sign_ == 4) { return max(oval(m, vec2(0.40, 0.05), vec2(0.36, 1.10), 0.16), 0.07 - m.x); }
	if (sign_ == 5) {      // rolled up
		float d = length(p); float a = atan(p.y, p.x); float ring = floor(d / 0.34); float scale_ = abs(fract(a / 6.2832 * (6.0 + ring * 5.0) + ring * 0.5) - 0.5);
		return max(max(d - 1.35, 0.045 - abs(d - (ring + 0.55 + scale_ * 0.7) * 0.34)), 0.12 - length(p - vec2(0.28, -0.16)));
	}
	float legs = 9.0; for (int i = 0; i < 3; i++) { float f = float(i); legs = min(legs, oval(m, vec2(1.02, 0.28 + f * 0.30), vec2(0.46, 0.085), 0.35 + f * 0.25)); }
	float claw = max(oval(m, vec2(1.02, -0.72), vec2(0.42, 0.46), 0.3), 0.15 - length(m - vec2(1.0, -1.12)));
	return min(min(oval(p, vec2(0.0, 0.30), vec2(0.88, 0.60), 0.0), claw), min(legs, oval(m, vec2(0.86, -0.22), vec2(0.13, 0.34), -0.5)));
}
vec2 planks(vec2 p) {
	float row = floor(p.y / 0.56); float x = p.x / 2.7 + hash(vec2(row, 3.0)); float g = fract(p.y / 0.56); float f = fract(x); float gap = min(min(g, 1.0 - g) * 0.56, min(f, 1.0 - f) * 2.7); float aa = fwidth(p.y);
	return vec2(smoothstep(0.012 - aa, 0.035 + aa, gap), hash(vec2(floor(x), row)));
}
vec2 pebbles(vec2 p) {
	vec2 g = p / 0.40; vec2 i = floor(g); float near = 9.0; float next = 9.0; float id = 0.0;
	for (int y = -1; y < 2; y++) { for (int x = -1; x < 2; x++) {
		vec2 c = i + vec2(float(x), float(y)); float h = hash(c); float d = length(g - c - 0.5 - 0.36 * (vec2(h, hash(c + 7.0)) * 2.0 - 1.0));
		if (d < near) { next = near; near = d; id = h; } else { next = min(next, d); }
	} }
	float aa = fwidth(g.x); return vec2(smoothstep(0.05 - aa, 0.16 + aa, next - near), id);
}
// The border unrolled: q.x along it and q.y outward from its middle, in metres; i counts its pieces, a full turn has `n`. How much of the light tile shows.
float border(vec2 q, float i, float n, float at) {
	float side = mod(i, 2.0) * 2.0 - 1.0; float d;
	if (sign_ == 0) {      // one paw before the other
		vec2 u = q - vec2(-0.05, side * 0.11); vec2 m = vec2(u.x, abs(u.y));
		d = min(oval(u, vec2(-0.10, 0.0), vec2(0.13, 0.155), 0.0), min(oval(m, vec2(0.17, 0.062), vec2(0.085, 0.052), 0.0), oval(m, vec2(0.06, 0.175), vec2(0.080, 0.050), 0.35)));
	} else if (sign_ == 1) {      // two lines of foam that roll over a little
		float w = fract(at * n) * 6.2832; float y = q.y - 0.105 * sin(w + 0.40 * sin(w)); d = min(abs(y - 0.07) - 0.050, abs(y + 0.12) - 0.024) * 0.8;
	} else if (sign_ == 2) {      // shells, ribbed
		vec2 u = q - vec2(0.0, -0.36); float a = atan(u.x, u.y); d = max(length(u) - 0.70, abs(a) - 1.02); d = max(d, 0.030 * smoothstep(0.10, 0.5, length(u)) - abs(sin(a * 5.4)) * length(u) * 0.17);
	} else if (sign_ == 3) {      // plates of a shell
		vec2 u = abs(q); float hex = max(u.y, u.y * 0.5 + u.x * 0.866) - 0.30; d = max(hex, 0.028 - abs(hex + 0.13));
	} else if (sign_ == 4) {      // hooves
		vec2 u = q - vec2(0.0, side * 0.11); vec2 m = vec2(u.x, abs(u.y)); d = max(oval(m, vec2(0.0, 0.085), vec2(0.21, 0.085), -0.12), 0.018 - m.y);
	} else {      // scales, each over the next
		vec2 u = vec2(q.x, q.y + 0.35); float up = length(vec2(u.x, u.y - 0.08)) - 0.46; d = max(up, 0.030 - abs(up + 0.13));
	}
	return d;
}
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * size; float r = length(p); float aa = fwidth(r) + 0.01;
	vec3 mid = texture(noise_tex, wp.xz / 9.0).rgb;
	vec2 st; vec3 stone = vec3(0.215, 0.180, 0.140);
	if (sign_ == 1) { st = planks(p); stone = vec3(0.225, 0.158, 0.098) * (0.86 + 0.28 * texture(noise_tex, vec2(p.x * 0.10 + st.y * 3.0, p.y * 1.1)).r); }
	else if (sign_ == 2) { st = pebbles(p); stone = mix(vec3(0.250, 0.215, 0.165), vec3(0.150, 0.145, 0.150), step(0.72, st.y)); }
	else { st = rings(p, 0.62, 0.95); }
	vec3 c = mix(vec3(0.090, 0.075, 0.060), stone * (0.72 + 0.42 * st.y), st.x) * (0.75 + 0.5 * mid.g);
	float at = atan(p.y, p.x) / 6.2832; float n = sign_ == 0 || sign_ == 4 ? 28.0 : (sign_ == 1 ? 16.0 : (sign_ == 2 ? 22.0 : 36.0));
	float cell = fract(at * n); vec2 q = vec2((cell - 0.5) * 6.2832 * r / n, r - 3.77);
	float rim = 4.12 + (sign_ == 2 ? 0.10 * cos((cell - 0.5) * 6.2832) - 0.02 : 0.0);      // the crab's edge follows the shells
	float band = smoothstep(3.42 - aa, 3.42 + aa, r) * smoothstep(rim + aa, rim - aa, r);
	float joint = sign_ == 1 ? 1.0 : smoothstep(0.02, 0.05 + aa, min(cell, 1.0 - cell) * 6.2832 * r / n);
	float light = smoothstep(aa * 0.8, -aa * 0.8, border(q, floor(at * n), n, at)); vec3 glaze = mix(IN(hue.rgb) * 0.44, vec3(0.50, 0.46, 0.38), light) * (0.90 + 0.20 * hash(vec2(floor(at * n), 2.0)));
	vec3 worn = texture(noise_tex, wp.xz / 2.7).rgb; glaze *= 0.78 + 0.40 * worn.g; glaze = mix(glaze, stone * 0.80, smoothstep(0.62, 0.68, worn.r * 0.6 + mid.b * 0.4) * 0.75);      // trodden, chipped here and there
	c = mix(c, mix(vec3(0.08, 0.06, 0.05), glaze, mix(joint, 1.0, light)), band);
	float twist = sign_ == 1 ? 0.62 + 0.55 * smoothstep(0.2, 0.8, abs(fract(at * 120.0 + (r - 4.16) * 5.0) - 0.5) * 2.0) : 1.0;      // the gull's edge is a rope
	float thick = sign_ == 1 ? 0.085 : 0.05;
	float thread = smoothstep(0.05 + aa, 0.05, abs(r - 3.34)) + smoothstep(thick + aa, thick, abs(r - rim - 0.04)); c = mix(c, (sign_ == 1 ? vec3(0.42, 0.33, 0.20) * twist : vec3(0.36, 0.23, 0.07)), clamp(thread, 0.0, 1.0));
	float d = emblem(p / 1.28) * 1.28; float ea = fwidth(d); float plate = smoothstep(2.35 + aa, 2.35 - aa, r); c = mix(c, vec3(0.300, 0.262, 0.205) * (0.85 + 0.25 * mid.g), plate * (0.55 + 0.45 * st.x) * (sign_ == 1 ? 0.42 : (sign_ == 2 ? 0.60 : 1.0)));
	float ring2 = smoothstep(0.07 + aa, 0.07, abs(r - 2.35)); c = mix(c, IN(hue.rgb) * 0.45, ring2);
	float in_ = smoothstep(ea, -ea, d); c = mix(c, vec3(0.06, 0.04, 0.03), smoothstep(0.10 + ea, 0.10 - ea, d) * 0.8); c = mix(c, mix(IN(hue.rgb), vec3(0.10, 0.08, 0.07), 0.55) * 0.42 * (0.85 + 0.3 * st.y), in_);
	c = mix(vec3(dot(c, vec3(0.3, 0.55, 0.15))) * 0.62, c, 0.35 + 0.65 * home);
	float fog = mix(0.55, 1.0, texture(fog_tex, wp.xz / vec2(160.0, 100.0)).r);
	float run = step(fract(at + 0.25), turn) * (1.0 - home);
	float lit = max(home * (0.75 + 0.25 * sin(TIME * 2.2)), run * 0.7) * band;
	ALBEDO = c * fog; EMISSION = IN(hue.rgb) * (lit * 0.22); ROUGHNESS = mix(0.85, 0.32, max(band, in_)); SPECULAR = 0.45;
	ALPHA = smoothstep(rim + 0.12 + aa, rim + 0.12 - aa, r) * 0.97;
	OUT_ALBEDO OUT_EMISSION
}
