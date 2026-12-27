shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
#include "res://view/screen.gdshaderinc"
// A painted fire that always faces the camera: a pale core, orange tongues that tear loose, a red edge, sparks. INSTANCE_CUSTOM: height, a number of its own, strength.
// The sculpted flame it stands in for was a bag of orange film from where a match is seen.
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 walkers[10];          // it thins out where it would lie over a hero
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
varying float own; varying float power; varying float thin; varying float lit; varying float far;
void vertex() {
	own = INSTANCE_CUSTOM.y; power = INSTANCE_CUSTOM.z; vec3 at = MODEL_MATRIX[3].xyz; float size = INSTANCE_CUSTOM.x * length(MODEL_MATRIX[1].xyz);
	lit = mix(0.6, 1.0, textureLod(fog_tex, clamp(at.xz / vec2(160.0, 100.0), vec2(0.0), vec2(1.0)), 0.0).r);
	thin = 1.0; vec2 over = at.xz - vec2(0.0, max(0.0, at.y + size * 0.4 - 0.9) * 0.69); for (int i = 0; i < 10; i++) { thin *= 1.0 - 0.55 * smoothstep(1.9, 0.8, distance(over, walkers[i].xy)) * walkers[i].z; }
	vec4 v = VIEW_MATRIX * vec4(at, 1.0); far = -v.z;
	v.xy += vec2(VERTEX.x * 0.74, VERTEX.y * 1.02) * size * mix(0.3, 1.0, power); POSITION = PROJECTION_MATRIX * v;      // the quad: x from -1 to 1, y from -0.16 to 1
}
void fragment() {
	float y = (1.0 - UV.y) * 1.16 - 0.16; float x = (UV.x - 0.5) * 2.0; float t = TIME * 0.85 + own * 9.0; float up = max(y, 0.0);
	float sway = (texture(noise_tex, vec2(own + t * 0.05, y * 0.12 - t * 0.22)).r - 0.5) * 0.85 * up; x += sway;
	vec2 q = vec2(x * 0.16 + own, y * 0.105 - t * 0.30);
	float n1 = textureLod(noise_tex, q, 1.5).r; float n2 = textureLod(noise_tex, q * vec2(2.1, 1.7) + vec2(0.37, -t * 0.13), 1.0).g; float n = n1 * 0.62 + n2 * 0.38 - 0.5;
	// a drop, widest at a quarter of its height; the higher up, the more the noise eats into it
	float wide = 0.50 * sqrt(clamp((y + 0.16) / 0.30, 0.0, 1.0)) * pow(clamp(1.02 - up, 0.0, 1.0), 0.72) * mix(0.74, 1.0, smoothstep(0.0, 0.22, y));
	float body = 1.0 - abs(x) / max(wide, 0.02); float f = body * 0.62 + 0.18 + n * (0.35 + 2.75 * up) - up * 0.20;
	float px = fwidth(f) + 0.02;
	float edge = smoothstep(0.10, 0.12 + px * 1.5, f) * smoothstep(-0.05, 0.12, body + up * 0.7);
	float mid = smoothstep(0.26, 0.36 + px, f); float core = smoothstep(0.56, 0.66 + px, f - up * 0.30); float white = smoothstep(0.78, 1.0, f - up * 0.75);
	vec3 c = mix(vec3(0.62, 0.060, 0.010), vec3(1.05, 0.27, 0.020), mid); c = mix(c, vec3(1.30, 0.66, 0.085), core); c = mix(c, vec3(1.45, 1.10, 0.42), white);
	float a = edge * mix(0.80, 1.0, mid);
	// sparks: one to a cell, on their way up
	vec2 s = vec2(x * 4.0, y * 3.2 - t * 2.6); vec2 cell = floor(s); float r = texture(noise_tex, (cell + 0.5) * vec2(0.137, 0.219) + own).b; vec2 p = fract(s) - 0.5 - vec2(sin(t * 4.0 + r * 40.0) * 0.18, (r - 0.5) * 0.5);
	float spark = smoothstep(0.10, 0.04, length(p * vec2(1.0, 0.8))) * step(0.60, r) * smoothstep(0.30, 0.55, y) * smoothstep(1.0, 0.75, y) * smoothstep(0.55, 0.3, abs(x)) * smoothstep(34.0, 20.0, far);
	c = mix(c, vec3(1.35, 0.60, 0.08), spark * (1.0 - a)); a = max(a, spark);
	ALBEDO = c * lit; ALPHA = a * thin * smoothstep(0.0, 0.25, power);
	OUT_ALBEDO
}
