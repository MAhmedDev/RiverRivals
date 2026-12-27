shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;
#include "res://view/screen.gdshaderinc"
// A way down into the city under the city: a kerb of cut stone, a ring of blue and white tiles, and an iron lid that slides aside.
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float size = 2.4;             // wide enough for the lid when it lies beside the hole
instance uniform float open_ = 0.0;      // 1: the lid is off
instance uniform float ready_ = 1.0;     // 0: locked, grows to 1 while one waits
instance uniform float echo_ = 0.0;      // 1: somebody is about to come up here
global uniform sampler2D ground_tex : filter_linear, repeat_disable;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = textureLod(ground_tex, (wp.xz + vec2(40.0)) / vec2(240.0, 180.0), 0.0).r;
	VERTEX.y += clamp(h, -0.16, 0.6) + 0.045 - wp.y; wp.y = h;
}
float hash(float n) { return fract(sin(n * 78.233) * 43758.5453); }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * size; float r = length(p); float a = atan(p.y, p.x) / 6.2832; float aa = fwidth(r) + 0.004;
	vec3 mid = texture(noise_tex, wp.xz / 5.0).rgb;
	// the kerb: twelve worn blocks
	float n = a * 12.0; float cell = fract(n); float joint = smoothstep(0.02, 0.06, min(cell, 1.0 - cell) * 6.2832 * r / 12.0);
	vec3 c = mix(vec3(0.075, 0.062, 0.052), vec3(0.330, 0.290, 0.235) * (0.80 + 0.34 * hash(floor(n) + 3.0)) * (0.75 + 0.5 * mid.g), joint);
	// the tiles
	float t = a * 28.0; float tc = fract(t); float even = step(0.5, fract(a * 14.0)); float tiles = smoothstep(1.02 - aa, 1.02 + aa, r) * smoothstep(1.27 + aa, 1.27 - aa, r);
	vec3 blue = vec3(0.030, 0.110, 0.330); vec3 white = vec3(0.560, 0.540, 0.470); float leaf = smoothstep(0.04, -0.04, abs(tc - 0.5) + abs(r - 1.145) * 2.6 - 0.32);
	c = mix(c, mix(vec3(0.07), mix(mix(white, blue, even), mix(blue, white, even), leaf), smoothstep(0.03, 0.10, min(tc, 1.0 - tc))), tiles);
	c = mix(c, vec3(0.05, 0.04, 0.035), smoothstep(0.035 + aa, 0.035, abs(r - 1.0)) + smoothstep(0.03 + aa, 0.03, abs(r - 1.29)));
	// down below: steps going round, and the light of somebody's lamp
	float in_ = smoothstep(0.97 + aa, 0.97 - aa, r); float turn = fract(a * 9.0 + r * 0.4); float deep = smoothstep(0.95, 0.15, r);
	vec3 pit = mix(vec3(0.115, 0.080, 0.050) * (0.45 + 0.55 * turn), vec3(0.008, 0.007, 0.010), deep);
	float lamp = (0.75 + 0.25 * sin(TIME * 9.0) * sin(TIME * 5.3)) * max(open_, echo_); vec3 warm = vec3(0.24, 0.060, 0.006) * lamp * exp(-r * r * 3.0);      // dark and red: the tone curve bleaches the rest
	// the lid: spokes and rings of cast iron, slid towards the top right
	vec2 q = p - vec2(1.25, -0.75) * open_ + vec2(sin(TIME * 47.0), cos(TIME * 39.0)) * 0.018 * echo_; float lr = length(q); float la = atan(q.y, q.x) / 6.2832; float lid = smoothstep(0.95 + aa, 0.95 - aa, lr);
	float bars = max(smoothstep(0.05 + aa, 0.05, abs(lr - 0.86)), max(smoothstep(0.045 + aa, 0.045, abs(lr - 0.45)), smoothstep(0.05 + aa, 0.05, abs(fract(la * 8.0) - 0.5) * 6.2832 * lr / 8.0) * step(0.2, lr)));
	bars = max(bars, smoothstep(0.17 + aa, 0.17, lr)); vec3 iron = mix(vec3(0.050, 0.050, 0.058), vec3(0.200, 0.190, 0.185), bars) * (0.7 + 0.6 * mid.r);
	vec3 e = warm * (1.0 - lid) * in_ + vec3(0.26, 0.060, 0.004) * echo_ * lamp * lid * in_ * (1.0 - bars);
	c = mix(c, pit, in_); c = mix(c, iron * (1.0 - 0.8 * echo_ * (1.0 - bars)), lid);
	float show = max(smoothstep(1.50 + aa, 1.50 - aa, r + (mid.b - 0.5) * 0.05), lid);
	float gone = 1.0 - ready_; float clock = smoothstep(1.02 - aa, 1.02 + aa, r) * smoothstep(1.27 + aa, 1.27 - aa, r) * step(ready_, fract(a + 0.25)) * step(0.001, gone); c = mix(c, vec3(dot(c, vec3(0.3, 0.55, 0.15))) * 0.32, clock);      // the tiles come back one by one
	float fog = mix(0.55, 1.0, texture(fog_tex, wp.xz / vec2(160.0, 100.0)).r);
	ALBEDO = c * fog; EMISSION = e; ROUGHNESS = mix(0.85, 0.38, max(tiles, lid * bars)); SPECULAR = 0.45; ALPHA = show * 0.98;
	OUT_ALBEDO OUT_EMISSION
}
