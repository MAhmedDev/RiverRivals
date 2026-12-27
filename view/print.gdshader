shader_type spatial;
render_mode blend_mix, depth_draw_never, diffuse_burley, specular_schlick_ggx, shadows_disabled;
#include "res://view/screen.gdshaderinc"
// Wet shoe prints. INSTANCE_CUSTOM: how wet it was, how far it has dried, which foot, a number of its own.
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
varying flat vec4 k; varying vec3 wp;
void vertex() { k = INSTANCE_CUSTOM; k.x = 0.55 + 0.45 * k.x; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; p.y *= mix(-1.0, 1.0, k.z); float n = texture(noise_tex, UV * 0.55 + k.w * 7.0).r;      // +x is where they were going
	float sole = length((p - vec2(0.34, -0.06 - 0.08 * p.x)) / vec2(0.56, 0.62)); float heel = length((p - vec2(-0.62, 0.04)) / vec2(0.30, 0.44)); float d = min(sole, heel) + (n - 0.5) * 0.34;
	float drops = smoothstep(0.10, 0.05, length(p - vec2(0.05 + 0.5 * k.w, 0.86 - 0.3 * k.w))); float dry = smoothstep(0.0, 1.0, k.y); float aa = fwidth(d) + 0.04; float edge = 1.0 - 0.72 * dry;      // it dries from the edge inwards
	float wet = max(smoothstep(edge + aa, edge - aa, d), drops * (1.0 - dry)); float fog = texture(fog_tex, wp.xz / vec2(160.0, 100.0)).r;
	vec2 g = vec2(dFdx(d), dFdy(d)); float lit = smoothstep(0.1, 0.9, dot(g / max(length(g), 0.0001), vec2(0.45, -0.89)));      // the sky shines in the far lip only
	float lip = smoothstep(edge - 0.42, edge - 0.08, d) * wet * lit;
	ALBEDO = mix(vec3(0.006, 0.012, 0.024), vec3(0.34, 0.50, 0.58), lip * 0.50); ROUGHNESS = 0.12; SPECULAR = 0.6;
	ALPHA = wet * k.x * (1.0 - 0.55 * dry * dry) * 0.92 * smoothstep(0.35, 0.75, fog);
	OUT_ALBEDO
}
