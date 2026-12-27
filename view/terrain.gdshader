shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://view/screen.gdshaderinc"
// Sculpted ground: volcanic paving, steps, promenade and rock blended by painted mask, slope and stone height.
uniform sampler2D height_tex : filter_linear, repeat_disable;      // height, and how much of what is around is water
uniform sampler2D mask : filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform sampler2D cobble_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D cobble_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slab_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slab_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D plan : filter_linear, repeat_disable;      // distance along the lane, distance from its middle, distance into blocked ground, lane heading
uniform sampler2D lamp_tex : filter_linear, repeat_disable, hint_default_black;
uniform float dusk = 0.0;
uniform vec2 hearth = vec2(1.0);                                // each side's Great Oven: 0 once it is out
uniform vec2 area = vec2(240.0, 180.0);
uniform vec2 margin = vec2(40.0, 40.0);
uniform vec2 core_at = vec2(16.0, 50.0);                        // the western Great Oven and the well where its heroes come back
uniform vec2 well_at = vec2(6.0, 50.0);
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
// Many browsers let a shader read only 16 textures, and Godot needs some of those itself: 12 is the most a shader here may have. So the ground
// does without its maps of hollows, roughness and height, and takes their averages.
#define COBBLE_O(at_, dx_, dy_) vec3(0.845, 0.765, 0.562)
#define SLAB_O(at_, dx_, dy_) vec3(0.912, 0.658, 0.652)
#define ROCK_O(qa_, qb_, qc_, part_) vec3(0.927, 0.846, 0.490)
#else
uniform sampler2D cobble_o : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_o : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D slab_o : filter_linear_mipmap_anisotropic, repeat_enable;
#define COBBLE_O(at_, dx_, dy_) textureGrad(cobble_o, at_, dx_, dy_).rgb
#define SLAB_O(at_, dx_, dy_) textureGrad(slab_o, at_, dx_, dy_).rgb
#define ROCK_O(qa_, qb_, qc_, part_) (texture(rock_o, qa_).rgb * part_.x + texture(rock_o, qb_).rgb * part_.y + texture(rock_o, qc_).rgb * part_.z)
#endif
#if defined(TOWN_IQUITOS) || defined(TOWN_KINSHASA)
#define NEAR_LANE smoothstep(0.04, 0.12, m.g)
#define LANE_HERE m.g > 0.01
#else
#define NEAR_LANE inside * step(ea, 3.0 * (fwidth(p.x) + fwidth(p.y)))      // cut stone ends in a straight line, it does not fray; and where t jumps to "far away" there is no lane
#define LANE_HERE abs(t) < 3.7 && edge > 0.0
#endif
global uniform sampler2D fog_tex : filter_linear, repeat_disable;
varying vec3 wp; varying float hollow;

float h_at(vec2 xz) { return textureLod(height_tex, (xz + margin) / area, 0.0).r; }
global uniform float rained;          // rain on the streets, 0 to 1
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += h_at(wp.xz);
	wp.y = VERTEX.y;
	float e = 0.35;
	float hi = 0.0; for (int i = 0; i < 6; i++) { float a = float(i) * 1.0472; vec2 o = vec2(cos(a), sin(a)); hi += clamp((h_at(wp.xz + o * 0.9) - wp.y) / 0.9, 0.0, 1.4) + clamp((h_at(wp.xz + o * 2.2) - wp.y) / 2.2, 0.0, 1.2); }
	hollow = 1.0 - clamp(hi / 12.0 * 1.35, 0.0, 0.72);
	NORMAL = normalize(vec3(h_at(wp.xz - vec2(e, 0.0)) - h_at(wp.xz + vec2(e, 0.0)), 2.0 * e, h_at(wp.xz - vec2(0.0, e)) - h_at(wp.xz + vec2(0.0, e))));
}
vec3 bend(vec3 n, vec3 t, float k) { vec2 d = (t.xy * 2.0 - 1.0) * k; return normalize(n + vec3(d.x, 0.0, -d.y)); }
float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
// Rings of cut stone round a centre. Returns joint (0 in the gap, 1 on the stone) and a random number per stone.
vec2 rings(vec2 q, float w, float len) {
	float r = length(q); float i = floor(r / w); float n = max(5.0, floor(6.2832 * (i + 0.5) * w / len)); float a = atan(q.y, q.x) / 6.2832 * n + i * 0.37; float f = fract(a); float g = fract(r / w);
	float gap = min(min(g, 1.0 - g) * w, min(f, 1.0 - f) * 6.2832 * r / n); float aa = fwidth(r) * 0.8; return vec2(smoothstep(0.025 - aa, 0.055 + aa, gap), hash(vec2(floor(a), i)));
}
void fragment() {
	vec2 p = wp.xz;
	float e = 0.2;
	vec3 n0 = normalize(vec3(h_at(p - vec2(e, 0.0)) - h_at(p + vec2(e, 0.0)), 2.0 * e, h_at(p - vec2(0.0, e)) - h_at(p + vec2(0.0, e))));
	vec3 big = texture(noise_tex, p / 61.0).rgb;
	vec3 mid = texture(noise_tex, p / 17.0).rgb;
	vec2 jit = (mid.rg - 0.5) * 1.1;
	vec4 m = texture(mask, (p + jit) / vec2(160.0, 100.0));
	float inside = step(0.0, p.x) * step(p.x, 160.0) * step(0.0, p.y) * step(p.y, 100.0);
	m *= inside;
	float south = smoothstep(42.0, 58.0, p.y + (big.r - 0.5) * 14.0);
	// Natural ground
	vec2 g = p / 5.2;
	vec2 gx = dFdx(g); vec2 gy = dFdy(g); vec3 ca = vec3(0.0); vec3 cn = vec3(0.0); vec3 co = vec3(0.0);
	// Everywhere: dark volcanic paving, worn smooth, in slabs laid at a slant; warmer in the old town, cooler by the water
	{ vec2 q = mat2(vec2(0.78, 0.62), vec2(-0.62, 0.78)) * p / 4.6; vec2 qx = dFdx(q); vec2 qy = dFdy(q); ca = IN(textureGrad(slab_a, q, qx, qy).rgb); cn = textureGrad(slab_n, q, qx, qy).rgb; co = SLAB_O(q, qx, qy); ca = vec3(dot(ca, vec3(0.3, 0.55, 0.15))) * mix(vec3(1.12, 0.98, 0.84), vec3(0.92, 0.96, 1.00), south) * (0.78 + 0.35 * mid.g); }
#if !defined(TOWN_IQUITOS) && !defined(TOWN_KINSHASA)
	{	// The alleys: small dark stones laid in fans, one bow beside the other, as far as the men who did it could reach from where they knelt
		vec2 q = mat2(vec2(0.78, 0.62), vec2(-0.62, 0.78)) * p; const float W = 2.7; const float R = 1.95;
		float col = floor(q.x / W); float x_ = q.x - (col + 0.5) * W; float v = q.y + R - sqrt(R * R - x_ * x_); float u = asin(x_ / R) * R;
		float k_ = v / 0.33; float row = floor(k_); float l_ = u / 0.37 + 0.5 * mod(row, 2.0) + 0.3 * hash(vec2(row, col)); float px = max(fwidth(q.y) / 0.33, fwidth(q.x) / 0.37); float soft = smoothstep(0.75, 0.25, px);
		vec2 id = vec2(floor(l_) + col * 19.0, row); float one = mix(0.5, hash(id), soft); vec2 f_ = abs(vec2(fract(l_), fract(k_)) - 0.5);
		float side_ = max(f_.x, f_.y) * 0.72 + length(f_) * 0.34; float joint = smoothstep(0.41 - px * 0.5, 0.52, side_) * soft; float seam = smoothstep(0.10, 0.03, W * 0.5 - abs(x_)) * soft;
		vec3 tone = mix(vec3(1.12, 0.98, 0.84), vec3(0.92, 0.96, 1.00), south); float base = dot(IN(textureLod(slab_a, vec2(0.5), 12.0).rgb), vec3(0.3, 0.55, 0.15));
		vec3 stone = base * tone * (0.80 + 0.34 * one) * (0.80 + 0.35 * mid.g) * (1.0 + 0.10 * soft * (0.5 - side_)); stone = mix(stone, stone * vec3(1.16, 0.96, 0.80), step(0.86, one));
		float wet = smoothstep(0.54, 0.70, mid.b); vec3 dirt = mix(vec3(0.052, 0.046, 0.038), vec3(0.050, 0.066, 0.026), wet);      // earth between them, and moss where it stays damp
		ca = mix(stone, dirt, max(joint, seam * 0.6) * 0.72); cn = vec3(0.5, 0.5, 1.0); co = vec3(1.0 - 0.25 * joint, 0.70, 0.55);
	}
#endif
#ifdef TOWN_IQUITOS
	// Red clay, trodden hard, with the marks of the last rain; grass comes back wherever nobody walks
	vec3 fine = texture(noise_tex, p / 3.1).rgb; vec3 grit = texture(noise_tex, p / 0.83).rgb;
	ca = mix(vec3(0.225, 0.128, 0.070), vec3(0.150, 0.098, 0.062), smoothstep(0.38, 0.66, mid.g * 0.6 + fine.r * 0.4)) * (0.74 + 0.34 * fine.g + 0.22 * grit.r); cn = vec3(0.5 + (fine.r - 0.5) * 0.35, 0.5 + (fine.b - 0.5) * 0.35, 1.0); co = vec3(1.0, 0.86 - 0.25 * smoothstep(0.55, 0.7, mid.b), 0.55);
	float weeds = smoothstep(0.50, 0.66, fine.b * 0.55 + grit.g * 0.25 + mid.r * 0.30); ca = mix(ca, vec3(0.070, 0.110, 0.030) * (0.6 + 0.9 * grit.g), weeds * 0.75);
#endif
#ifdef TOWN_KINSHASA
	// Laterite: red earth swept every morning, with the marks of the broom still in it
	vec3 fine = texture(noise_tex, p / 3.1).rgb; vec3 grit = texture(noise_tex, p / 0.83).rgb;
	ca = mix(vec3(0.250, 0.128, 0.068), vec3(0.176, 0.100, 0.060), smoothstep(0.36, 0.66, mid.g * 0.6 + fine.r * 0.4)) * (0.76 + 0.32 * fine.g + 0.18 * grit.r);
	float br = length(fract(p / 3.4 + mid.rg * 0.5) - vec2(0.5, 1.1)); float px_ = fwidth(br * 30.0); ca *= 1.0 - 0.13 * smoothstep(0.35, 0.9, sin(br * 30.0 * 6.2832 * 0.5)) * smoothstep(1.2, 0.3, px_) * smoothstep(0.42, 0.56, fine.b);
	cn = vec3(0.5 + (fine.r - 0.5) * 0.30, 0.5 + (fine.b - 0.5) * 0.30, 1.0); co = vec3(1.0, 0.92, 0.55);
	ca = mix(ca, vec3(0.105, 0.108, 0.036) * (0.6 + 0.9 * grit.g), smoothstep(0.56, 0.70, fine.b * 0.55 + grit.g * 0.25 + mid.r * 0.30) * 0.55);
#endif

	// Where people walk, the litter is trodden flat: quieter colour, so characters stand out from the ground
	float trod = clamp(m.r * 1.6 - 0.3, 0.0, 1.0);
	vec3 plain = vec3(dot(ca, vec3(0.333)));

	cn = mix(cn, vec3(0.5, 0.5, 1.0), trod * 0.35);
	float bald = smoothstep(0.62, 0.80, mid.b) * 0.22;
	ca = mix(ca, vec3(0.20, 0.17, 0.13) * (0.7 + mid.r * 0.6), bald);
	// Three roads, laid along their lanes: worn cobbles on the ridge, dressed flagstones on the causeway, boards over the marsh
	vec4 pl = texture(plan, (p + margin) / area); float s = pl.r; float t = pl.g; float land = pl.b; vec2 go = vec2(cos(pl.a), sin(pl.a)); vec2 across = vec2(-go.y, go.x);
	vec3 ra = vec3(0.0); vec3 rn = vec3(0.5, 0.5, 1.0); vec3 ro = vec3(1.0, 0.9, 0.0); float road = 0.0; float firm = 1.15;
	float ea = fwidth(t); float edge = smoothstep(3.42 + ea, 3.42 - ea, abs(t)) * NEAR_LANE; float gutter = smoothstep(0.10 + ea, 0.04, abs(abs(t) - 3.34));
	if (LANE_HERE) {
		float zone = p.y + (mid.r - 0.5) * 3.0;
		vec2 r = vec2(t + 0.35 * sin(s * 0.37), s) / 4.8; vec2 rx = dFdx(r); vec2 ry = dFdy(r);
#ifdef TOWN_IQUITOS
		vec3 pit_ = texture(noise_tex, vec2(t, s) / 2.7).rgb; road = edge; rn = vec3(0.5, 0.5, 1.0); ro = vec3(1.0, 0.8, 0.5);
		if (zone < 33.0) {         // the Malecon: cement tiles in two worn colours, a quarter circle in each corner
			vec2 g_ = vec2(t, s) / 0.86; vec2 f_ = fract(g_) - 0.5; vec2 i_ = floor(g_); float flip = step(0.5, fract((i_.x + i_.y) * 0.5)); float px = max(fwidth(g_.x), fwidth(g_.y)); float soft = smoothstep(0.7, 0.2, px); f_.x *= mix(1.0, -1.0, flip);
			float arc = min(abs(length(f_ - 0.5) - 0.5), abs(length(f_ + 0.5) - 0.5)); float band = smoothstep(0.15 + px, 0.15 - px, arc) * soft + 0.42 * (1.0 - soft);
			ra = mix(vec3(0.262, 0.230, 0.182), vec3(0.196, 0.136, 0.104), band) * (0.72 + 0.32 * pit_.g + 0.20 * hash(i_)); float joint = smoothstep(0.47 - px, 0.5, max(abs(f_.x), abs(f_.y))) * soft; ra = mix(ra, vec3(0.085, 0.070, 0.052), joint * 0.65); ra = mix(ra, vec3(0.180, 0.112, 0.066), smoothstep(0.56, 0.72, pit_.b * 0.6 + mid.b * 0.4) * 0.65); ro = vec3(1.0, 0.62, 0.5);
			float curb = smoothstep(2.86, 2.90, abs(t)); ra = mix(ra, vec3(0.250, 0.225, 0.180) * (0.8 + 0.3 * hash(vec2(floor(s / 1.1), 3.0))), curb); firm = 0.7;
		} else if (zone < 64.0) {  // the Island: river stones set in clay, a run of boards down the middle for the days it floods
			vec2 r_ = vec2(t, s) / 4.8; ra = IN(textureGrad(cobble_a, r_, dFdx(r_), dFdy(r_)).rgb); rn = textureGrad(cobble_n, r_, dFdx(r_), dFdy(r_)).rgb; ro = COBBLE_O(r_, dFdx(r_), dFdy(r_)); ra = vec3(dot(ra, vec3(0.3, 0.55, 0.15))) * vec3(1.14, 0.95, 0.76); ra = mix(vec3(0.165, 0.118, 0.080), ra, 0.55); ra = mix(ra, vec3(0.200, 0.118, 0.066) * (0.7 + 0.6 * pit_.g), smoothstep(0.40, 0.60, pit_.r * 0.5 + mid.b * 0.5) * 0.80); ro.r = mix(ro.r, 1.0, 0.5); rn = mix(rn, vec3(0.5, 0.5, 1.0), 0.4);
			float k_ = s / 0.38; float id = floor(k_); float px = fwidth(k_); float soft = smoothstep(0.7, 0.2, px); float run = smoothstep(0.78, 0.74, abs(t + 0.05 * sin(id * 2.3))); vec3 wood_ = vec3(0.225, 0.155, 0.095) * (0.66 + 0.55 * mix(0.5, hash(vec2(id, 1.0)), soft)) * (0.75 + 0.5 * texture(noise_tex, vec2(t * 0.35, k_ * 0.35)).g); wood_ *= 1.0 - 0.6 * smoothstep(0.10, 0.0, min(fract(k_), 1.0 - fract(k_))) * soft; ra = mix(ra, wood_, run); rn = mix(rn, vec3(0.5, 0.5, 1.0), run); ro = mix(ro, vec3(1.0, 0.78, 0.5), run); firm = 0.8;
		} else {                   // the Long Pier: boards across, no two sawn alike
			float k_ = s / 0.46; float id = floor(k_); float px = fwidth(k_); float soft = smoothstep(0.7, 0.2, px); float cut_ = (hash(vec2(id, 7.0)) - 0.5) * 3.6; float half_ = step(cut_, t); float h_ = hash(vec2(id, 2.0 + half_));
			vec3 grain = texture(noise_tex, vec2(t * 0.16 + h_ * 3.0, k_ * 0.55)).rgb; ra = mix(vec3(0.245, 0.170, 0.105), vec3(0.205, 0.178, 0.145), h_) * (0.66 + 0.42 * mix(0.5, hash(vec2(id, 4.0 + half_)), soft)) * (0.66 + 0.62 * grain.g);
			float seam_ = smoothstep(0.085, 0.0, min(fract(k_), 1.0 - fract(k_))) * soft + smoothstep(0.03, 0.01, abs(t - cut_)) * soft; ra = mix(ra, vec3(0.030, 0.022, 0.016), clamp(seam_, 0.0, 1.0) * 0.85); float beam = smoothstep(2.98, 3.02, abs(t)); ra = mix(ra, vec3(0.190, 0.125, 0.075) * (0.7 + 0.6 * texture(noise_tex, vec2(t, s * 0.12)).g), beam);
			float nail = smoothstep(0.055, 0.035, length(vec2(abs(abs(t) - 2.72), (fract(k_) - 0.5) * 0.46))); ra = mix(ra, vec3(0.05), nail * 0.8 * soft); ro = vec3(1.0, 0.78, 0.5); firm = 0.6;
		}
#elif defined(TOWN_KINSHASA)
		vec3 pit_ = texture(noise_tex, vec2(t, s) / 2.7).rgb; road = edge; rn = vec3(0.5, 0.5, 1.0); ro = vec3(1.0, 0.85, 0.5); vec3 dust = vec3(0.215, 0.118, 0.068) * (0.75 + 0.5 * pit_.g);
		if (zone < 30.0) {         // the Far Bank: six-sided concrete pavers, half of them back under the earth
			vec2 g_ = vec2(t, s) / 0.50; vec2 r_ = vec2(1.0, 1.7320508); vec2 h_ = r_ * 0.5; vec2 a_ = mod(g_, r_) - h_; vec2 b_ = mod(g_ - h_, r_) - h_; vec2 k_ = dot(a_, a_) < dot(b_, b_) ? a_ : b_; vec2 id = g_ - k_; vec2 ab = abs(k_); float rim_ = max(ab.x, dot(ab, vec2(0.5, 0.8660254))); float px = max(fwidth(g_.x), fwidth(g_.y)); float soft = smoothstep(0.8, 0.2, px);
			ra = vec3(0.190, 0.160, 0.128) * (0.72 + 0.34 * pit_.g + 0.24 * mix(0.5, hash(floor(id * 4.0 + 0.5)), soft)); ra = mix(ra, vec3(0.070, 0.045, 0.030), smoothstep(0.40, 0.49, rim_) * soft * 0.75); ra = mix(ra, dust, smoothstep(0.44, 0.62, pit_.b * 0.45 + mid.b * 0.55) * 0.88);
			float curb = smoothstep(2.94, 2.98, abs(t)); ra = mix(ra, vec3(0.215, 0.195, 0.160) * (0.75 + 0.35 * hash(vec2(floor(s / 0.9), 3.0))), curb * 0.8); firm = 0.7;
		} else if (zone < 71.0) {  // the Boulevard: asphalt mended with asphalt, a worn dashed line, kerbstones painted for a visit years ago
			float tar = smoothstep(0.52, 0.56, texture(noise_tex, vec2(floor(s / 3.1) * 0.37, floor(t / 1.7) * 0.61 + 0.2)).g); ra = mix(vec3(0.104, 0.103, 0.104), vec3(0.060, 0.062, 0.068), tar * 0.75) * (0.74 + 0.38 * pit_.g + 0.20 * texture(noise_tex, vec2(t, s) / 0.5).r);
			float crack = smoothstep(0.022, 0.004, abs(pit_.r - 0.5)) * smoothstep(0.45, 0.6, mid.g); ra = mix(ra, vec3(0.030, 0.026, 0.024), crack * 0.6); ra = mix(ra, dust * 0.85, smoothstep(0.54, 0.74, pit_.b * 0.5 + mid.b * 0.5) * 0.45); ra = mix(ra, dust, smoothstep(2.3, 3.2, abs(t) + (pit_.r - 0.5) * 1.6) * 0.55);
			float worn = smoothstep(0.62, 0.42, texture(noise_tex, vec2(t, s) / 1.3).b); float aa = fwidth(t); float line = smoothstep(0.075 + aa, 0.075 - aa, abs(t)) * smoothstep(0.42, 0.40, abs(fract(s / 2.6) - 0.5)); ra = mix(ra, vec3(0.330, 0.310, 0.260), line * worn * 0.60);
			float curb = smoothstep(3.02 - aa, 3.02 + aa, abs(t)); vec3 stone_ = mix(vec3(0.300, 0.280, 0.230), vec3(0.330, 0.215, 0.060), step(0.5, fract(s / 2.4))) * (0.62 + 0.5 * pit_.g); ra = mix(ra, stone_, curb * 0.85); firm = 0.7;
		} else {                   // the Old Railway: sleepers and rails sunk level with the ground, so feet and wheels can use it too
			ra = mix(vec3(0.150, 0.112, 0.082), dust, 0.45 + 0.4 * smoothstep(0.4, 0.6, mid.b)) * (0.66 + 0.50 * texture(noise_tex, vec2(t, s) / 0.42).r + 0.18 * pit_.g); float aa = fwidth(t);
			float k_ = s / 0.74; float id = floor(k_); float px = fwidth(k_); float soft = smoothstep(0.7, 0.2, px); float lng = 1.18 + 0.14 * hash(vec2(id, 5.0)); float tie = smoothstep(0.21 + px, 0.21 - px, abs(fract(k_) - 0.5)) * smoothstep(lng + aa, lng - aa, abs(t)); vec3 beam = vec3(0.118, 0.080, 0.054) * (0.66 + 0.6 * mix(0.5, hash(vec2(id, 1.0)), soft)) * (0.7 + 0.6 * texture(noise_tex, vec2(t * 0.3, k_ * 1.5)).g);
			ra = mix(ra, beam, tie * (1.0 - 0.75 * smoothstep(0.50, 0.66, pit_.b * 0.6 + mid.r * 0.4))); float at = abs(abs(t) - 0.74); ra = mix(ra, vec3(0.050, 0.036, 0.028), smoothstep(0.115 + aa, 0.115 - aa, at) * 0.8); float rail = smoothstep(0.050 + aa, 0.050 - aa, at); ra = mix(ra, vec3(0.270, 0.235, 0.200), rail); ro = mix(ro, vec3(1.0, 0.38, 0.5), rail);
			float curb = smoothstep(3.02 - aa, 3.02 + aa, abs(t)); ra = mix(ra, vec3(0.170, 0.128, 0.090) * (0.7 + 0.5 * hash(vec2(floor(s / 1.9), 2.0))), curb * 0.8); firm = 0.7;
		}
#else
		if (p.y < 43.0) {      // the three streets part below the round square at home
			ra = IN(textureGrad(cobble_a, r, rx, ry).rgb); rn = textureGrad(cobble_n, r, rx, ry).rgb; ro = COBBLE_O(r, rx, ry);
			// Joints packed with earth instead of black gaps; some stretches have sunk almost out of sight; two wheel ruts run through it
			vec3 fill = vec3(0.135, 0.112, 0.086) * (0.75 + 0.5 * mid.g); float rut = exp(-squared((abs(t) - 1.05) * 3.2)) * smoothstep(0.35, 0.6, big.g);
			float sunk = smoothstep(0.50, 0.74, big.b * 0.55 + mid.b * 0.45 + rut * 0.22); float joint = smoothstep(0.52 + sunk * 0.22, 0.20 + sunk * 0.22, ro.b);
			ra = mix(ra, vec3(dot(ra, vec3(0.3, 0.55, 0.15))) * vec3(1.05, 0.97, 0.88), 0.35); ra = mix(ra, fill, joint * 0.45) * 0.95; 
			{	// A stairway: broad low steps, after every six a landing of brick with a band of painted tiles, stone along both sides
				float w = s / 1.35; float k = fract(w); float px = fwidth(w); float far_ = smoothstep(0.6, 0.15, px); float at = abs(t); float aa = fwidth(t); float id = floor(w); float nth = mod(id, 8.0); float landing = step(2.5, nth) * step(nth, 4.5); float first = landing * step(nth, 3.5); float second = landing - first;
				vec2 b_ = vec2(t / 0.34, k * 1.35 / 0.17); float bp = max(aa / 0.34, px * 1.35 / 0.17); b_.x += 0.5 * mod(floor(b_.y), 2.0); float soft = smoothstep(0.9, 0.3, bp); vec2 bq = abs(fract(b_) - 0.5); float bj = smoothstep(0.40 - bp * 0.5, 0.49, max(bq.x, bq.y)) * soft;
				vec3 brick = mix(vec3(0.215, 0.118, 0.078), vec3(0.262, 0.172, 0.112), mix(0.5, hash(floor(b_) + id), soft)) * (0.72 + 0.5 * mid.g); brick = mix(brick, vec3(0.085, 0.070, 0.054), bj * 0.7); ra = mix(ra, brick, landing * 0.90 * step(at, 2.72)); rn = mix(rn, vec3(0.5, 0.5, 1.0), landing * 0.7);
				// trodden hollow and pale in the middle, where everybody walks
				float trod = exp(-squared(at * 0.72)) * smoothstep(0.25, 0.60, mid.g * 0.6 + big.b * 0.4); ra *= mix(1.0, (0.74 + 0.44 * mix(k, 0.5 * (k + second), landing)) * (0.90 + 0.42 * trod), far_);
				float side = smoothstep(2.72 - aa, 2.72 + aa, at); vec3 block = vec3(0.330, 0.298, 0.245) * (0.66 + 0.50 * mix(0.5, hash(vec2(id, sign(t))), far_)) * (0.80 + 0.4 * mid.g); ra = mix(ra, block, side * 0.90); ra *= 1.0 - 0.45 * smoothstep(0.35, 0.0, abs(at - 2.60)) * (1.0 - side); ra = mix(ra, vec3(0.055, 0.047, 0.036), smoothstep(0.05, 0.02, abs(at - 2.72)) * 0.7);
				// the band of tiles: blue on cream, a yellow heart
				vec2 q = vec2(t / 0.27, (k - 0.66) * 1.35 / 0.27); vec2 qc = abs(fract(q) - 0.5); float qp = aa / 0.27; float band = second * smoothstep(0.66 - px, 0.66 + px, k) * (1.0 - side); float ring = abs(qc.x + qc.y - 0.36); float tone = smoothstep(0.9, 0.35, qp);
				vec3 tile = mix(vec3(0.400, 0.385, 0.330), vec3(0.036, 0.090, 0.225), mix(0.42, max(smoothstep(0.10 + qp, 0.10 - qp, ring), smoothstep(0.60 - qp, 0.60 + qp, qc.x + qc.y)), tone)); tile = mix(tile, vec3(0.480, 0.310, 0.050), smoothstep(0.16 + qp, 0.16 - qp, qc.x + qc.y) * tone); tile = mix(tile, vec3(0.150, 0.120, 0.090), smoothstep(0.60, 0.72, mid.b * 0.6 + big.g * 0.4) * 0.8);
				ra = mix(ra, tile * (0.8 + 0.3 * mid.g), band * 0.95 * far_); ro.g = mix(ro.g, 0.42, band * 0.7);
				// the edge of the step in blocks of pale stone, and its shadow on the one below
				float nose = smoothstep(0.86 - px, 0.86 + px, k) * (1.0 - side) * (1.0 - first); float cut = smoothstep(0.045, 0.015, abs(fract(t / 0.92 + 0.37 * id) - 0.5) * 0.92); vec3 stone_ = vec3(0.385, 0.348, 0.285) * (0.66 + 0.46 * mix(0.5, hash(vec2(floor(t / 0.92 + 0.37 * id + 0.5), id)), far_)) * (0.72 + 0.46 * mid.g) * (1.0 + 0.22 * trod); stone_ = mix(stone_, vec3(0.075, 0.062, 0.048), cut * 0.75);
				ra = mix(ra, stone_, nose * 0.92 * far_); rn = mix(rn, vec3(0.5, 0.5, 1.0), nose * 0.8); ra *= 1.0 - 0.74 * smoothstep(0.17 + px, 0.0, k) * far_ * mix(1.0, 0.55, side) * (1.0 - second);
			}
			ro.r = mix(ro.r, 1.0, joint * 0.55); rn = mix(rn, vec3(0.5, 0.5, 1.0), 0.12 + 0.35 * sunk);
			road = edge;
		} else if (p.y < 57.0) {
			r = vec2(t, s) / 6.4; rx = dFdx(r); ry = dFdy(r); ra = IN(textureGrad(slab_a, r, rx, ry).rgb); rn = textureGrad(slab_n, r, rx, ry).rgb; ro = SLAB_O(r, rx, ry);
			ra = mix(ra, vec3(dot(ra, vec3(0.3, 0.55, 0.15))) * vec3(1.02, 0.98, 0.93), 0.45); ra = mix(vec3(0.115, 0.100, 0.082), ra * 0.74, 0.78); float at = abs(t); float aa = fwidth(t);
			float spine = smoothstep(0.62 + aa, 0.62 - aa, at); float kerb = smoothstep(2.72 - aa, 2.72 + aa, at); float cut = kerb * smoothstep(0.05, 0.02, abs(fract(s / 1.7) - 0.5) * 1.7) + smoothstep(0.045, 0.015, abs(at - 0.46)) + smoothstep(0.05, 0.02, abs(at - 2.70)) + spine * smoothstep(0.04, 0.015, abs(fract(s / 1.25) - 0.5) * 1.25);
			vec2 set_ = vec2(t / 0.30, s / 0.24); float px = max(fwidth(set_.x), fwidth(set_.y)); set_.x += 0.5 * mod(floor(set_.y), 2.0);      /* in this order: the shift jumps, and measured after it the edge of every row flickered */ float soft = smoothstep(0.8, 0.25, px); vec2 sq = abs(fract(set_) - 0.5); float sj = smoothstep(0.38 - px * 0.5, 0.48, max(sq.x, sq.y)) * soft; float sid = mix(0.5, hash(floor(set_)), soft);
			// Mended here and there: where a slab broke, somebody put small stones in
			vec2 hole_ = vec2((t + 1.60) / 1.05, s / 1.45 + 0.35); float who_ = hash(floor(hole_) + 3.7); vec2 hq = abs(fract(hole_) - 0.5); float mend = step(who_, 0.17) * smoothstep(0.47 + 0.01, 0.47 - 0.02, max(hq.x, hq.y) + (mid.b - 0.5) * 0.10) * step(at, 2.62) * step(0.68, at);
			vec3 small_ = mix(vec3(0.205, 0.150, 0.105), vec3(0.092, 0.092, 0.100), step(0.075, who_)) * (0.55 + 0.72 * sid); small_ = mix(small_, vec3(0.060, 0.052, 0.040), sj * 0.75); ra = mix(ra, small_, mend * 0.92); rn = mix(rn, vec3(0.5, 0.5, 1.0), mend * 0.8);
			// Polished by a few hundred years of wheels: two tracks that shine a little
			float worn = (exp(-squared((at - 1.30) * 2.4)) * 0.85 + 0.15) * smoothstep(0.30, 0.62, big.b * 0.4 + mid.g * 0.6) * (1.0 - mend); ra *= 0.90 + 0.62 * worn; ro.g = mix(ro.g, 0.46, worn * 0.65);
			vec3 strip = vec3(0.290, 0.250, 0.190) * (0.64 + 0.50 * sid) * (0.85 + 0.3 * mid.g); strip = mix(strip, vec3(0.085, 0.072, 0.054), sj * 0.8); vec3 stone_ = vec3(0.300, 0.272, 0.226) * (0.70 + 0.46 * hash(vec2(floor(s / 1.7 + 0.5), 1.0))) * (0.85 + 0.3 * mid.g);
			ra = mix(ra, mix(strip, stone_, kerb), max(spine, kerb) * 0.92); rn = mix(rn, vec3(0.5, 0.5, 1.0), max(spine, kerb) * 0.8); ra *= 1.0 - 0.50 * smoothstep(0.45, 0.0, abs(at - 2.56)) * (1.0 - kerb);      // dirt collects along the kerb
			cut = clamp(kerb * smoothstep(0.05, 0.02, abs(fract(s / 1.7) - 0.5) * 1.7) + smoothstep(0.045, 0.015, abs(at - 0.64)) + smoothstep(0.05, 0.02, abs(at - 2.70)), 0.0, 1.0); ra = mix(ra, vec3(0.055, 0.047, 0.036), cut * 0.75); road = edge; firm = 0.85;
			vec2 bq_ = p - vec2(80.0, 50.0);
			if (abs(bq_.x) < 5.7 && at < 2.9) {      // the bridge in the middle of the city: a deck of pale stone between two bands of tiles, and a slice of lemon let into it
				float ba = fwidth(p.x) + fwidth(p.y) + 0.004; float bx = abs(bq_.x); float rowx = floor(bq_.x / 0.92); vec2 bs = vec2(fract(bq_.x / 0.92) * 0.92, fract(bq_.y / 1.45 + 0.5 * mod(rowx, 2.0)) * 1.45); float bone = hash(vec2(rowx, floor(bq_.y / 1.45 + 0.5 * mod(rowx, 2.0))) + 9.0);
				float bj = smoothstep(0.045 + ba * 0.5, 0.015, min(min(bs.x, 0.92 - bs.x), min(bs.y, 1.45 - bs.y))); float dirt_ = 0.78 + 0.44 * mid.g;
				vec3 deck = vec3(0.215, 0.192, 0.152) * (0.72 + 0.44 * bone) * dirt_; deck = mix(deck, vec3(0.085, 0.074, 0.058), bj * 0.75);
				vec2 bt = vec2(bx - 5.0, bq_.y) / 0.30; vec2 btf = abs(fract(bt) - 0.5); float bchk = mod(floor(bt.x) + floor(bt.y), 2.0); vec3 btile = mix(vec3(0.270, 0.245, 0.190), vec3(0.006, 0.050, 0.125), bchk) * (0.85 + 0.3 * hash(floor(bt))) * dirt_; btile = mix(btile, vec3(0.110, 0.096, 0.076), smoothstep(0.40, 0.48, max(btf.x, btf.y)) * 0.6);
				deck = mix(deck, btile, smoothstep(5.0 - ba, 5.0 + ba, bx));
				float lr = length(bq_); float la = atan(bq_.y, bq_.x) / 6.2832 * 9.0 + 0.25; float lf = (abs(fract(la) - 0.5) - 0.5) * -6.2832 / 9.0 * lr; float chip = hash(floor(bq_ / 0.23));
				vec3 rind = vec3(0.330, 0.175, 0.008) * (0.86 + 0.24 * chip) * dirt_; vec3 pith = vec3(0.330, 0.295, 0.205) * (0.88 + 0.2 * chip) * dirt_; vec3 pulp = mix(vec3(0.345, 0.225, 0.012), vec3(0.300, 0.175, 0.008), smoothstep(1.7, 0.4, lr)) * (0.80 + 0.36 * chip) * dirt_;
				float seg = smoothstep(0.075 - ba, 0.075 + ba, lf) * smoothstep(1.88 + ba, 1.88 - ba, lr) * smoothstep(0.30 - ba, 0.30 + ba, lr); vec3 lemon = mix(pith, pulp, seg); lemon = mix(lemon, rind, smoothstep(2.06 - ba, 2.06 + ba, lr));
				float pip = length(vec2((lr - 0.78) / 1.7, (abs(fract(la) - 0.5)) * 6.2832 / 9.0 * lr)); lemon = mix(lemon, pith * 0.75, smoothstep(0.075 + ba, 0.075, pip) * step(0.5, fract(floor(la) * 0.5)));
				vec2 lg = abs(fract(bq_ / 0.23) - 0.5); lemon = mix(lemon, vec3(0.110, 0.090, 0.055), smoothstep(0.40, 0.49, max(lg.x, lg.y)) * smoothstep(0.75, 0.25, ba / 0.23) * 0.35);
				deck = mix(deck, vec3(0.095, 0.082, 0.064), smoothstep(2.34 + ba, 2.34 - ba, lr)); deck = mix(deck, lemon, smoothstep(2.27 + ba, 2.27 - ba, lr));
				float on_ = smoothstep(5.62 + ba, 5.62 - ba, bx) * smoothstep(2.72 + aa, 2.72 - aa, at); ra = mix(ra, deck, on_); rn = mix(rn, vec3(0.5, 0.5, 1.0), on_ * 0.9); ro.g = mix(ro.g, 0.55, on_ * 0.6);
			}
		} else {
			r = vec2(t, s) / 5.4; rx = dFdx(r); ry = dFdy(r); ra = IN(textureGrad(slab_a, r, rx, ry).rgb); rn = textureGrad(slab_n, r, rx, ry).rgb; ro = SLAB_O(r, rx, ry);
			// The seafront: pale slabs, and through them a wave of glazed tiles, sea blue, with a thin one on either side; every few steps a creature of the sea or an anchor
			ra = vec3(dot(ra, vec3(0.3, 0.55, 0.15))) * vec3(1.62, 1.50, 1.30) + 0.045; float aa = fwidth(t) + 0.004; float at = abs(t); float worn = 0.78 + 0.44 * mid.g;
			float wave = (t - 0.62 * sin(s * 0.85)) / sqrt(1.0 + 0.278 * squared(cos(s * 0.85))); float aw = abs(wave);
			vec2 ts = vec2(s, t) / 0.21; vec2 tf = abs(fract(ts) - 0.5); float tp = max(fwidth(ts.x), fwidth(ts.y)); float soft = smoothstep(0.75, 0.25, tp); float one = mix(0.5, hash(floor(ts)), soft); float grout = smoothstep(0.38, 0.47, max(tf.x, tf.y)) * soft;
			vec3 sea = mix(vec3(0.006, 0.052, 0.140), vec3(0.010, 0.120, 0.165), smoothstep(0.35, 0.95, one)) * worn; vec3 cream = vec3(0.420, 0.385, 0.310) * (0.80 + 0.30 * one) * worn;
			vec3 lay_ = mix(sea, vec3(0.120, 0.105, 0.085), grout * 0.55); vec3 pale = mix(cream, vec3(0.120, 0.105, 0.085), grout * 0.40);
			float band = smoothstep(0.46 + aa, 0.46 - aa, aw); float hem_ = smoothstep(0.62 + aa, 0.62 - aa, aw) * (1.0 - band); float thin = smoothstep(0.11 + aa, 0.11 - aa, abs(aw - 1.02));
			// medallions
			float ms = 15.0; float mi_ = floor(s / ms); vec2 mq = vec2(s - (mi_ + 0.5) * ms, t); float md = length(mq); float disc = smoothstep(1.62 + aa, 1.62 - aa, md);
			float kind = mod(mi_, 3.0); float f_ = 9.0; float ma = atan(mq.x, -mq.y);
			if (kind < 0.5) { float k_ = 6.2832 / 5.0; float w_ = abs(mod(ma + k_ * 0.5, k_) - k_ * 0.5) / (k_ * 0.5); f_ = md - mix(1.18, 0.42, sqrt(w_)); }      // a starfish
			else if (kind < 1.5) {      // an octopus: a round head, and eight arms that curl
				f_ = length((mq - vec2(0.0, -0.42)) * vec2(1.0, 0.86)) - 0.46; float ax = abs(mq.x);
				for (int j_ = 0; j_ < 4; j_++) { float fj = float(j_); float y_ = clamp((mq.y + 0.12) / (1.12 - 0.16 * fj), 0.0, 1.0); float x_ = (0.10 + 0.25 * fj) * (0.7 + 0.9 * y_) + 0.09 * sin(y_ * 6.5 + fj); f_ = min(f_, max(abs(ax - x_) - mix(0.115, 0.045, y_), max(-mq.y - 0.12, mq.y - 1.00 + 0.16 * fj))); }
				f_ = max(f_, 0.075 - length(vec2(ax - 0.16, mq.y + 0.30)));
			} else {                    // an anchor
				float ax = abs(mq.x); f_ = max(ax - 0.095, abs(mq.y - 0.05) - 0.85); f_ = min(f_, abs(length(mq - vec2(0.0, -0.98)) - 0.17) - 0.07); f_ = min(f_, max(ax - 0.46, abs(mq.y + 0.58) - 0.085));
				f_ = min(f_, max(abs(length(mq - vec2(0.0, 0.05)) - 0.88) - 0.10, 0.22 - mq.y)); f_ = min(f_, max(abs(ax - 0.86) - 0.26 * clamp((mq.y - 0.02) / 0.40, 0.0, 1.0), abs(mq.y - 0.22) - 0.20));
			}
			float inside_ = smoothstep(aa, -aa, f_); float hoop = smoothstep(0.12 + aa, 0.12 - aa, abs(md - 1.50)); vec3 yolk = mix(vec3(0.420, 0.235, 0.050) * (0.82 + 0.30 * one) * worn, vec3(0.120, 0.090, 0.050), grout * 0.45);
			ra = mix(ra, pale, hem_ * 0.85); ra = mix(ra, lay_, max(band, thin * 0.85) * 0.94); vec3 coin = mix(pale, kind < 0.5 ? yolk : lay_, inside_); coin = mix(coin, lay_, hoop); ra = mix(ra, coin, disc * 0.95);
			// along both sides a row of blue and cream tiles, then blocks of white stone
			float row_ = smoothstep(0.105 + aa, 0.105 - aa, abs(at - 2.73)); float alt = step(0.5, fract(floor(s / 0.42) * 0.5)); ra = mix(ra, mix(lay_, pale, alt), row_ * 0.92);
			float curb = smoothstep(2.84 - aa, 2.84 + aa, at); float cut = smoothstep(0.045, 0.015, (0.5 - abs(fract(s / 1.6) - 0.5)) * 1.6); vec3 block = vec3(0.400, 0.365, 0.300) * (0.72 + 0.42 * hash(vec2(floor(s / 1.6), sign(t)))) * worn;
			ra = mix(ra, mix(block, vec3(0.080, 0.070, 0.056), cut * 0.8), curb * 0.94); float flat_ = max(max(band, disc), max(curb, row_)); rn = mix(rn, vec3(0.5, 0.5, 1.0), flat_ * 0.85); ro.g = mix(ro.g, 0.40, max(max(band, thin), disc) * 0.7);
			road = edge; firm = 0.7;
		}
#endif
	}
	vec3 lay = rn * 2.0 - 1.0; vec2 tilt = across * lay.x - go * lay.y; rn = vec3(tilt.x * 0.5 + 0.5, 0.5 - tilt.y * 0.5, 1.0);      // from the road's own axes to the world's
	vec3 glow = vec3(0.0);
	// Round each Great Oven the ground is paved in rings, with that side's emblem set into it
	float team = step(80.0, p.x); vec2 core = vec2(mix(core_at.x, 160.0 - core_at.x, team), core_at.y); vec2 q = p - core; float far = length(q);
	if (far < 16.0) {
		vec2 st = rings(q, 1.30, 1.75); float kept = smoothstep(13.06, 12.96, far) * smoothstep(0.55, 0.05, land); float an = atan(q.y, q.x); float aa = fwidth(far) + 0.02;
		float ring = floor(far / 1.30); float dark = step(7.5, ring) * step(ring, 8.5);      // a course of basalt before the border
		vec3 pv = mix(vec3(0.245, 0.208, 0.150), vec3(0.176, 0.138, 0.118), team) * (0.76 + 0.38 * st.y) * (0.72 + 0.50 * mid.g) * (0.90 + 0.18 * mod(ring, 2.0)); pv = mix(pv, vec3(0.088, 0.084, 0.086) * (0.75 + 0.45 * st.y) * (0.75 + 0.5 * mid.g), dark);
		// The emblem is cut marble: a pale strip round it, a dark seam round that, and every ray is a light half and a dark half
		float edge = min(abs(far - 4.1) - 0.16, abs(far - 10.25) - 0.13); float half_ = 0.0;
		if (team < 0.5) { float k = 6.2832 / 16.0; float s_ = (mod(an + k * 0.5, k) - k * 0.5) * far; float end = mix(9.6, 7.8, mod(floor((an + k * 0.5) / k), 2.0)); float ray = max(abs(s_) - 0.74 * (end - far) / (end - 4.4), 4.3 - far); half_ = smoothstep(-aa, aa, s_) * step(ray, edge); edge = min(edge, ray); }
		else { float k = 6.2832 / 8.0; float w = floor(an / k) * k + k * 0.5; vec2 out_ = vec2(cos(w), sin(w)); vec2 c = q - out_ * 7.1; edge = min(edge, max(length(c) - 1.15, 1.02 - length(c - out_ * 0.72))); float s_ = (mod(an + k * 0.5, k) - k * 0.5) * far; float ray = max(abs(s_) - 0.46 * (9.6 - far) / 5.0, 4.3 - far); half_ = smoothstep(-aa, aa, s_) * step(ray, edge); edge = min(edge, ray); }
		float inlay = smoothstep(aa, -aa, edge); float strip = smoothstep(aa, -aa, edge - 0.13) * (1.0 - inlay); float seam = smoothstep(0.035 + aa, 0.0, abs(edge - 0.15)) * (1.0 - inlay);
		vec3 metal = mix(vec3(0.070, 0.280, 0.150), vec3(0.420, 0.110, 0.040), team); vec3 vein = vec3(0.80 + 0.45 * mid.r - 0.35 * smoothstep(0.06, 0.0, abs(big.g + mid.g * 0.5 - 0.75)));
		pv = mix(vec3(0.060, 0.052, 0.040), pv, mix(st.x, 1.0, inlay * 0.7)); pv = mix(pv, pv * 0.45, seam); pv = mix(pv, vec3(0.330, 0.290, 0.225) * (0.75 + 0.4 * mid.g), strip * 0.85); pv = mix(pv, metal * mix(vec3(0.62, 0.66, 0.70), vec3(0.86), team) * vein * mix(1.15, 0.58, half_), inlay * 0.94);
		// The border comes from the city: majolica in Naples, the tiles of the rubber barons' houses in Iquitos, the woven squares of raffia cloth in Kinshasa
		float hem = smoothstep(11.70 - aa, 11.70 + aa, far);
		if (hem > 0.0) {
			float u = an / 6.2832 * 60.0; vec2 t = vec2(fract(u), clamp((far - 11.76) / 1.18, 0.0, 1.0)); float px = fwidth(far) / 1.3 + 0.012; vec2 c = t - 0.5; vec2 ac = abs(c); float one = fract(floor(u) * 0.618); vec3 tile;
#if defined(TOWN_IQUITOS)
			float star = min(max(ac.x, ac.y) - 0.27, (ac.x + ac.y) * 0.7071 - 0.27); tile = mix(vec3(0.300, 0.262, 0.190), vec3(0.060, 0.150, 0.165), smoothstep(px, -px, star)); tile = mix(tile, vec3(0.330, 0.190, 0.055), smoothstep(px, -px, length(c) - 0.13)); tile = mix(tile, vec3(0.235, 0.085, 0.045), smoothstep(px, -px, length(ac - 0.5) - 0.20));
#elif defined(TOWN_KINSHASA)
			float zig = abs(fract(t.x + 0.5 * step(0.5, one) + (t.y - 0.5) * sign(one - 0.5)) - 0.5); float line_ = abs(fract((abs(c.x) + abs(c.y)) * 3.0) - 0.5) - 0.24; tile = mix(vec3(0.255, 0.170, 0.085), vec3(0.062, 0.036, 0.026), smoothstep(px * 3.0, -px * 3.0, line_)); tile = mix(tile, tile * vec3(1.15, 0.80, 0.62), step(0.25, zig) * 0.5);
#else
			float petal = min(length(ac - vec2(0.5, 0.0)) - 0.24, length(ac - vec2(0.0, 0.5)) - 0.24); tile = mix(vec3(0.330, 0.300, 0.235), vec3(0.045, 0.090, 0.190), smoothstep(px, -px, abs(length(ac - 0.5) - 0.34) - 0.075)); tile = mix(tile, vec3(0.090, 0.180, 0.235), smoothstep(px, -px, petal + 0.10)); tile = mix(tile, vec3(0.360, 0.215, 0.050), smoothstep(px, -px, ac.x + ac.y - 0.15));
#endif
			float grout = min(min(t.x, 1.0 - t.x), min(t.y, 1.0 - t.y)); tile *= (0.80 + 0.30 * one) * (0.70 + 0.55 * mid.g); tile = mix(vec3(0.062, 0.052, 0.042), tile, smoothstep(0.012, 0.030 + px, grout));
			tile = mix(tile, pv * 0.9, smoothstep(0.62, 0.78, big.b * 0.5 + mid.g * 0.5) * 0.7); pv = mix(pv, tile, hem);      // and here and there it is worn away
		}
		ra = mix(ra, pv, kept); road = max(road, kept); rn = mix(rn, vec3(0.5, 0.5, 1.0), kept * 0.8); ro = mix(ro, vec3(0.75 + 0.25 * st.x, mix(0.78, 0.45, inlay), 0.6), kept);
		vec3 fire = team < 0.5 ? vec3(0.10, 0.85, 0.42) : vec3(1.0, 0.24, 0.06); float alive = team < 0.5 ? hearth.x : hearth.y; glow = fire * kept * inlay * mix(0.07, 0.03, half_) * mix(0.3, 1.0, dusk) * alive;
		// the well where heroes come back: a stone basin, water, and on its tiled floor the side's sign once more
		vec2 wq = p - vec2(mix(well_at.x, 160.0 - well_at.x, team), well_at.y); float well = length(wq);
		if (well < 3.3) {
			float wa = atan(wq.y, wq.x) / 6.2832 * 20.0; float cut = min(fract(wa), 1.0 - fract(wa)) * 0.94; float one = fract(floor(wa) * 0.618); vec2 away = wq / max(well, 0.01);
			vec3 curb = mix(vec3(0.330, 0.290, 0.225), vec3(0.290, 0.225, 0.185), team) * (0.80 + 0.32 * one) * (0.72 + 0.5 * mid.g); curb *= mix(0.35, 1.0, smoothstep(0.015, 0.045 + aa, cut)); curb *= 1.0 - 0.55 * smoothstep(0.10, 0.0, abs(well - 3.12)) - 0.35 * smoothstep(0.12, 0.0, well - 2.52);
			float lip = smoothstep(3.12, 2.98, well) - smoothstep(2.72, 2.56, well);      // which way the curb is rounded: 0 is flat
			vec3 look = normalize(CAMERA_POSITION_WORLD - wp); float ripple = sin(well * 7.0 - TIME * 2.1) * smoothstep(2.6, 0.4, well); vec2 sway = 0.040 * vec2(sin(p.y * 3.1 + TIME * 1.3) + sin(p.x * 2.3 + p.y * 1.7 - TIME * 0.9), sin(p.x * 2.9 - TIME * 1.1) + sin(p.y * 2.1 - p.x * 1.9 + TIME * 0.8)) + away * ripple * 0.045;
			vec2 fq = wq - look.xz / max(look.y, 0.3) * 0.55 + sway; float fr = length(fq); float fa = atan(fq.y, fq.x);      // the floor, half a metre further down
			vec2 ft = rings(fq, 0.36, 0.40); float px = fwidth(well) + 0.02; float sign_;
			if (team < 0.5) { float k = 6.2832 / 8.0; sign_ = min(fr - 0.52, max(abs(mod(fa + k * 0.5, k) - k * 0.5) * fr - 0.26 * (1.62 - fr), 0.66 - fr)); } else sign_ = max(fr - 1.25, 0.98 - length(fq - vec2(0.50, 0.0)));
			vec3 bed = mix(vec3(0.030, 0.120, 0.085), vec3(0.185, 0.040, 0.022), team) * (0.65 + 0.7 * ft.y); bed = mix(bed, vec3(0.340, 0.300, 0.215) * (0.8 + 0.3 * ft.y), smoothstep(px, -px, sign_)); bed = mix(bed, bed * 1.7, smoothstep(0.09 + px, 0.09 - px, abs(fr - 2.05))); bed *= mix(0.45, 1.0, ft.x); bed = mix(bed, curb * 0.30, smoothstep(2.44, 2.50, fr));      // the wall of the basin
			vec2 cq = fq * 3.3; cq += 0.75 * vec2(sin(cq.y * 1.3 + TIME * 0.7), sin(cq.x * 1.5 - TIME * 0.6)); cq += 0.45 * vec2(sin(cq.y * 2.3 - TIME * 0.9), sin(cq.x * 2.1 + TIME * 0.8)); float net = 1.0 - min(abs(sin(cq.x * 0.9 + cq.y * 0.5)), abs(sin(cq.y * 0.95 - cq.x * 0.45 + 1.0))) * 1.5; net = clamp(net, 0.0, 1.0); net *= net * net * net * 0.75;      // light through moving water
			float in_ = smoothstep(2.54 + aa, 2.54 - aa, well); float stone_ = smoothstep(3.16 + aa, 3.16 - aa, well);
			ra = mix(ra, curb, stone_); ra = mix(ra, bed * 0.75, in_); road = max(road, stone_); rn = mix(rn, vec3(0.5 + away.x * lip * 0.42, 0.5 - away.y * lip * 0.42, 1.0), stone_); rn = mix(rn, vec3(0.5 + sway * 1.3, 1.0), in_); ro = mix(ro, vec3(1.0, 0.72, 0.6), stone_); ro = mix(ro, vec3(1.0, 0.10, 0.5), in_);
			glow *= 1.0 - stone_; glow += fire * in_ * (0.060 + 0.20 * net + 0.16 * smoothstep(px, -px, sign_) + 0.05 * max(ripple, 0.0)) * mix(0.9, 1.5, dusk) * mix(0.15, 1.0, alive);
		}
	}
	// Where The Mountain sleeps: black rock with a sun of yellow tuff in it. Nothing red and nothing that glows but the joints at its feet: its warnings are red rays.
	vec2 kq = (p - vec2(80.0, 30.0)) * 1.55; float kr = length(kq);
#if defined(TOWN_IQUITOS) || defined(TOWN_KINSHASA)
	kr = 99.0;
#endif
	if (kr < 9.0) {
		vec2 st = rings(kq, 1.45, 1.9); float kept = clamp((8.3 - kr) * 3.0, 0.0, 1.0) * smoothstep(0.6, 0.1, land); float an = atan(kq.y, kq.x); float k = 6.2832 / 12.0; float da = abs(mod(an + k * 0.5, k) - k * 0.5) * kr;
		float sun = max(smoothstep(0.05, -0.05, da - 0.42 * (6.6 - kr) / 3.6) * step(3.0, kr), smoothstep(0.24, 0.16, abs(kr - 2.65))); vec3 pv = vec3(0.036, 0.042, 0.054) * (0.62 + 0.5 * st.y) * (0.75 + 0.45 * mid.g); pv = mix(pv, vec3(0.008, 0.009, 0.013), smoothstep(2.45, 2.35, kr) * 0.8); pv = mix(pv, vec3(0.235, 0.172, 0.082) * (0.70 + 0.42 * st.y) * (0.70 + 0.55 * mid.g), sun * 0.92); pv = mix(vec3(0.014, 0.018, 0.020), pv, st.x);
		ra = mix(ra, pv * 1.7, kept); road = max(road, kept); glow += vec3(1.0, 0.075, 0.004) * kept * (1.0 - st.x) * (1.0 - sun) * 1.6 * smoothstep(3.6, 2.2, kr) * (0.65 + 0.35 * sin(TIME * 0.9 + kr * 1.7 + mid.r * 6.0)) * mix(0.75, 1.2, dusk); rn = mix(rn, vec3(0.5, 0.5, 1.0), kept); ro = mix(ro, vec3(1.0, 0.7, 0.6), kept);
	}
#ifdef TOWN_KINSHASA
	// Where Old Number Seven sleeps: the turntable, which it turns itself
	vec2 tq = p - vec2(80.0, 72.0); float tr = length(tq);
	if (tr < 9.5) {
		float aa = fwidth(tr) + 0.01; vec2 ta = vec2(0.8776, 0.4794); float al = dot(tq, ta); float ac = dot(tq, vec2(-ta.y, ta.x)); vec3 pn = texture(noise_tex, p / 2.3).rgb; vec3 tt = vec3(0.140, 0.098, 0.070) * (0.70 + 0.55 * pn.g) * (0.8 + 0.4 * pn.r);      // cinders
		tt = mix(tt, vec3(0.190, 0.168, 0.140) * (0.68 + 0.5 * pn.g) * (0.86 + 0.22 * hash(vec2(floor(atan(tq.y, tq.x) / 0.196), 4.0))), smoothstep(5.05 - aa, 5.05, tr) * smoothstep(5.75, 5.75 - aa, tr));      // the stone ring
		tt = mix(tt, vec3(0.045, 0.036, 0.030), smoothstep(0.10 + aa, 0.10, abs(tr - 5.0)) * 0.8); tt = mix(tt, vec3(0.255, 0.225, 0.190), smoothstep(0.055 + aa, 0.055 - aa * 0.5, abs(tr - 4.45)));      // and the rail it turns on
		float k_ = al / 0.62; float px = fwidth(k_); float deck = smoothstep(1.42 + aa, 1.42 - aa, abs(ac)) * smoothstep(5.0 + aa, 5.0 - aa, tr); vec3 plank_ = vec3(0.150, 0.100, 0.064) * (0.66 + 0.6 * hash(vec2(floor(k_), 9.0))) * (0.72 + 0.55 * texture(noise_tex, vec2(ac * 0.3, k_ * 1.4)).g); plank_ *= 1.0 - 0.6 * smoothstep(0.08, 0.0, min(fract(k_), 1.0 - fract(k_))) * smoothstep(0.7, 0.2, px); tt = mix(tt, plank_, deck);
		float rl = smoothstep(0.055 + aa, 0.055 - aa * 0.5, abs(abs(ac) - 0.74)) * smoothstep(7.4, 7.2, tr); tt = mix(tt, vec3(0.045, 0.034, 0.028), smoothstep(0.13 + aa, 0.13 - aa, abs(abs(ac) - 0.74)) * smoothstep(7.4, 7.2, tr) * 0.7); tt = mix(tt, vec3(0.285, 0.250, 0.210), rl);
		float stay = smoothstep(7.6, 6.2, tr + (mid.r - 0.5) * 2.0); stay = max(stay, rl); stay *= smoothstep(0.30, 0.15, land); ra = mix(ra, tt, stay); road = max(road, stay); rn = mix(rn, vec3(0.5, 0.5, 1.0), stay); ro = mix(ro, vec3(1.0, 0.8, 0.5), stay);
	}
#endif
#ifdef TOWN_IQUITOS
	// Where Grandfather Island sleeps: mud dried in plates, and in it the damp print of him, head to the viewer
	vec2 gq = p - vec2(80.0, 36.0); float gr = length(gq);
	if (gr < 8.5) {
		vec2 vq = gq / 0.66 + (mid.rg - 0.5) * 0.35; vec2 vi = floor(vq); float f1 = 9.0; float f2 = 9.0; vec2 who = vi;
		for (int y_ = -1; y_ <= 1; y_++) for (int x_ = -1; x_ <= 1; x_++) { vec2 c_ = vi + vec2(float(x_), float(y_)); vec2 at_ = c_ + 0.15 + 0.7 * vec2(hash(c_), hash(c_ + 17.3)); float d_ = distance(vq, at_); if (d_ < f1) { f2 = f1; f1 = d_; who = c_; } else if (d_ < f2) { f2 = d_; } }
		float px = fwidth(vq.x) + 0.01; float crack = smoothstep(0.055 + px, 0.01, f2 - f1) * smoothstep(0.6, 0.15, px);
		vec3 gn = texture(noise_tex, p / 1.9).rgb; vec3 mud = vec3(0.172, 0.104, 0.058) * (0.76 + 0.34 * hash(who + 3.1)) * (0.66 + 0.62 * gn.g); mud *= 1.0 + 0.16 * smoothstep(0.30, 0.12, f2 - f1); mud = mix(mud, vec3(0.062, 0.040, 0.026), crack * 0.85);
		vec2 bq = (gq + vec2(0.0, 0.5)) / 0.88 + (gn.rg - 0.5) * 0.12; float ax = abs(bq.x);      // the print: distance to its edge, below 0 inside
		float body = (length(vec2(bq.x / 2.15, (bq.y + 0.5) / 2.75)) - 1.0) * 2.15; float head = max(ax - (0.62 + 0.62 * smoothstep(1.25, 0.0, abs(bq.y - 3.05)) + 0.16 * smoothstep(0.6, 0.0, abs(bq.y - 5.2))) * sqrt(clamp((5.75 - bq.y) / 0.6, 0.02, 1.0)), abs(bq.y - 3.7) - 2.05);
		float ty = clamp((-bq.y - 2.4) / 4.4, 0.0, 1.0); float tail = max(abs(bq.x - 1.7 * sin(ty * 2.6)) - mix(1.10, 0.10, ty), max(-bq.y - 6.8, bq.y + 2.4));
		float legs = 9.0; for (int k = 0; k < 2; k++) { vec2 foot = vec2(3.15, k == 0 ? 1.9 : -1.9); vec2 lq = vec2(ax, bq.y) - foot; legs = min(legs, length(lq * vec2(1.0, 1.25)) - 0.55); legs = min(legs, max(abs(lq.y + lq.x * 0.25) - 0.36, abs(lq.x + 0.9) - 0.9)); for (int j = -1; j <= 1; j++) { vec2 toe = lq - vec2(0.72, float(j) * 0.42); legs = min(legs, length(toe * vec2(0.6, 1.0)) - 0.14); } }
		float print_ = min(min(body, head), min(tail, legs)); float aa = fwidth(print_) + 0.02; float in_ = smoothstep(0.05 + aa, -0.05 - aa, print_);
		vec3 damp = vec3(0.064, 0.041, 0.026) * (0.72 + 0.6 * gn.g); float scale_ = smoothstep(0.30, 0.48, max(abs(fract(bq.x / 0.55) - 0.5), abs(fract(bq.y / 0.62) - 0.5))) * smoothstep(-0.25, -0.7, min(body, tail)); damp *= 1.0 - 0.32 * scale_;      // his back plates, pressed into it
		mud *= 1.0 + 0.30 * smoothstep(0.34, 0.10, print_) * (1.0 - in_);      // pushed up round the edge
		mud = mix(mud, damp, in_ * 0.92);
		float stay = smoothstep(8.2, 6.4, gr + (mid.r - 0.5) * 2.4) * smoothstep(0.30, 0.15, land); ra = mix(ra, mud, stay); road = max(road, stay); rn = mix(rn, vec3(0.5, 0.5, 1.0), stay); ro = mix(ro, vec3(1.0, mix(0.92, 0.50, in_), 0.5), stay);
	}
#endif
	// Four quarters: honey litter in the west, plum in the east
	float east = smoothstep(56.0, 104.0, p.x + (big.g - 0.5) * 26.0); ca *= mix(vec3(0.98, 1.02, 0.97), vec3(1.06, 0.98, 0.93), east);
	// Nobody walks here: thickets are darker and mossier than the paths, with a shadow along the foot of the bank
	// Off the streets: a pale kerb, then terracotta laid in herringbone, so you can see where nobody can walk
	float yard = smoothstep(0.52, 0.60, land) * inside; vec2 hq = p / 0.62; float hb = step(0.5, fract((floor(hq.x) + floor(hq.y)) * 0.5)); vec2 hc = hb > 0.5 ? vec2(hq.x, hq.y * 2.0) : vec2(hq.x * 2.0, hq.y); vec2 hf = abs(fract(hc) - 0.5); float hp = max(fwidth(hc.x), fwidth(hc.y)); float gap = smoothstep(0.44 - hp, 0.49, max(hf.x, hf.y)) * smoothstep(0.8, 0.2, hp);
	vec3 brick = vec3(0.300, 0.150, 0.085) * (0.72 + 0.50 * hash(floor(hc))) * (0.70 + 0.55 * mid.g); brick = mix(brick, vec3(0.105, 0.080, 0.058), gap * 0.8);
#ifdef TOWN_KINSHASA
	brick = mix(vec3(0.128, 0.122, 0.038), vec3(0.088, 0.106, 0.030), fine.g) * (0.55 + 0.85 * grit.g); brick = mix(brick, vec3(0.215, 0.132, 0.076) * (0.8 + 0.3 * grit.r), smoothstep(0.44, 0.60, mid.r * 0.6 + fine.b * 0.4) * 0.8);
#endif
#ifdef TOWN_IQUITOS
	brick = mix(vec3(0.062, 0.098, 0.026), vec3(0.110, 0.140, 0.040), fine.g) * (0.55 + 0.85 * grit.g) ; brick = mix(brick, vec3(0.165, 0.098, 0.056), smoothstep(0.56, 0.68, mid.r * 0.6 + fine.b * 0.4) * 0.7);
#endif
	vec3 bare_ = ca; ca = mix(ca, brick, yard); cn = mix(cn, vec3(0.5, 0.5, 1.0), yard * 0.7);
	float kerb_ = smoothstep(0.30, 0.36, land) * (1.0 - yard) * inside; 
#ifdef TOWN_KINSHASA
	vec3 rim = vec3(0.255, 0.225, 0.185) * (0.66 + 0.5 * mid.r) * (0.85 + 0.3 * grit.g);      // the edge of a concrete drain
#elif defined(TOWN_IQUITOS)
	vec3 rim = mix(vec3(0.205, 0.145, 0.092), vec3(0.260, 0.190, 0.120), mid.r) * (0.70 + 0.6 * grit.g);      // a bank of trodden earth
#else
	// Naples: blocks of lava stone, all of one width whichever way the wall runs, worn round and pale along the outer edge
	vec3 rim = vec3(0.262, 0.236, 0.196) * (0.75 + 0.5 * mid.r); vec2 kpx = fwidth(p); kerb_ = 0.0;
	if (land > -1.7 && land < 0.45 && wp.y > -0.03) {
		// Along the houses: a course of long slabs of lava stone, then a row of small ones, and only then the fans
		vec2 u_ = (p + margin) / area; vec2 du = vec2(0.5, 0.0) / area.x; vec2 dv = vec2(0.0, 0.5) / area.y;
		vec2 gr_ = vec2(textureLod(plan, u_ + du, 0.0).b - textureLod(plan, u_ - du, 0.0).b, textureLod(plan, u_ + dv, 0.0).b - textureLod(plan, u_ - dv, 0.0).b);
		float out_ = 0.36 - land; float px = kpx.x + kpx.y; float aa = px * 0.6 + 0.004; float along = abs(gr_.x) > abs(gr_.y) ? p.y : p.x + 40.0;
		float bl = along / 1.72; float id = floor(bl); float two = step(0.52, out_); bl += two * 0.5; id = floor(bl);
		float cut = max(smoothstep(0.020 + px, 0.008, 0.86 - abs(fract(bl) - 0.5) * 1.72), smoothstep(0.018 + aa, 0.006, abs(out_ - 0.52)));
		float one = hash(vec2(id, 11.0 + two)); float skin = dot(IN(texture(slab_a, p / 3.4).rgb), vec3(0.3, 0.55, 0.15));
		vec3 slab_ = vec3(0.168, 0.164, 0.166) * (0.66 + 0.56 * one) * (0.62 + 3.2 * skin) * (0.82 + 0.36 * mid.r); slab_ = mix(slab_, slab_ * vec3(1.18, 1.0, 0.82), step(0.72, one));
		float sb = along / 0.27; float sone = hash(vec2(floor(sb), 3.0)); float soft = smoothstep(0.75, 0.25, px / 0.27); float sj = smoothstep(0.38, 0.48, abs(fract(sb) - 0.5)) * soft;
		vec3 small_ = vec3(0.262, 0.230, 0.180) * (0.74 + 0.46 * mix(0.5, sone, soft)) * (0.80 + 0.4 * mid.g);
		float row_ = smoothstep(1.02 - aa, 1.02 + aa, out_); vec3 course = mix(slab_, small_, row_);
		course = mix(course, vec3(0.056, 0.049, 0.041), max(mix(cut, sj, row_), smoothstep(0.030 + aa, 0.010, min(abs(out_ - 1.02), abs(out_ - 1.27)))) * 0.75);
		float gone = smoothstep(0.665, 0.675, big.b * 0.45 + mid.b * 0.55);      // here and there it was dug up for a pipe, and the fans laid across
		float lies = smoothstep(1.28 + aa, 1.28 - aa, out_) * (1.0 - gone) * smoothstep(-0.03, 0.02, wp.y) * inside;
		ca = mix(ca, course, lies);
	}
	if (land > -0.2 && land < 1.6) {
		vec2 u_ = (p + margin) / area; vec2 du = vec2(0.5, 0.0) / area.x; vec2 dv = vec2(0.0, 0.5) / area.y;
		vec2 gr_ = vec2(textureLod(plan, u_ + du, 0.0).b - textureLod(plan, u_ - du, 0.0).b, textureLod(plan, u_ + dv, 0.0).b - textureLod(plan, u_ - dv, 0.0).b);
		float len = max(length(gr_), 0.35); float off_ = (land - 0.36) / len; float px = kpx.x + kpx.y; float aa = px * 0.6 + 0.004;      // metres inwards from the outer edge
		float along = abs(gr_.x) > abs(gr_.y) ? p.y : p.x + 40.0; float bl = along / 1.15; float id = floor(bl); float cut = smoothstep(0.022 + px, 0.010, 0.575 - abs(fract(bl) - 0.5) * 1.15);
		kerb_ = smoothstep(-aa, aa, off_) * smoothstep(0.46 + aa, 0.46 - aa, off_) * inside;
		rim *= 0.80 + 0.36 * hash(vec2(id, 5.0)); rim *= 0.80 + 0.42 * smoothstep(0.17, 0.03, off_);
		rim = mix(rim, vec3(0.058, 0.050, 0.042), max(cut * 0.75, smoothstep(0.045 + aa, 0.015, abs(off_ - 0.44)) * 0.8));
		yard = smoothstep(0.46 - aa, 0.46 + aa, off_) * inside; ca = mix(ca, brick, yard * step(land, 0.60));
		ca *= 1.0 - 0.55 * smoothstep(-0.30, -0.02, off_) * (1.0 - smoothstep(-aa, aa, off_));      // dirt and shade in the gutter
	}
#endif
#if defined(TOWN_KINSHASA) || defined(TOWN_IQUITOS)
	if (land > -0.4 && land < 1.8) {      // of one width whichever way the bank runs, its edges worn and uneven
		vec2 u_ = (p + margin) / area; vec2 du = vec2(0.5, 0.0) / area.x; vec2 dv = vec2(0.0, 0.5) / area.y;
		float len = max(length(vec2(textureLod(plan, u_ + du, 0.0).b - textureLod(plan, u_ - du, 0.0).b, textureLod(plan, u_ + dv, 0.0).b - textureLod(plan, u_ - dv, 0.0).b)), 0.35);
		float off_ = (land - 0.34) / len + (fine.g - 0.5) * 0.16; float in_ = smoothstep(0.36, 0.48, off_) * inside;
		ca = mix(bare_, brick, in_); kerb_ = smoothstep(-0.05, 0.05, off_) * (1.0 - in_) * inside;
		ca = mix(ca, rim, kerb_ * 0.85); ca *= 1.0 - 0.38 * smoothstep(-0.34, -0.03, off_) * smoothstep(0.05, -0.05, off_);
	}
#else
	ca = mix(ca, rim, kerb_ * 0.96); cn = mix(cn, vec3(0.5, 0.5, 1.0), kerb_ * 0.85);
#endif
	// The quay's edge: long blocks of pale lava stone, worn by ropes
	float by = min(min(abs(p.y - 12.0), abs(p.y - 50.0)), abs(p.y - 88.0)); float quay = 0.0; float off_ = 9.0;
#if !defined(TOWN_IQUITOS) && !defined(TOWN_KINSHASA)
	{	// off_: metres from the edge, on land above 0. The blocks lie across the shore, whichever way it runs
		vec2 u_ = (p + margin) / area; vec2 du = vec2(0.6, 0.0) / area.x; vec2 dv = vec2(0.0, 0.6) / area.y; float w = texture(height_tex, u_).g;
		vec2 gr_ = vec2(texture(height_tex, u_ + du).g - texture(height_tex, u_ - du).g, texture(height_tex, u_ + dv).g - texture(height_tex, u_ - dv).g) / 1.2; float len = length(gr_); off_ = (0.47 - w) / max(len, 0.05); float aa = fwidth(off_) + 0.01;
		quay = smoothstep(0.86 + aa, 0.86 - aa, off_) * smoothstep(0.02, 0.10, len) * smoothstep(3.0, 3.6, by) * smoothstep(16.0, 14.0, abs(p.x - 80.0)) * smoothstep(9.6, 10.6, kr) * inside;      // not on the Mountain's island
		float along = abs(gr_.x) > abs(gr_.y) ? p.y : p.x + 40.0; float bl = along / 1.45; float id = floor(bl); float px = fwidth(p.x) + fwidth(p.y); float cut = smoothstep(0.030 + px, 0.015, abs(fract(bl) - 0.5) * 1.45 - 0.0); id = floor(bl + 0.5);
		vec3 stone_ = vec3(0.500, 0.462, 0.388) * (0.70 + 0.42 * hash(vec2(id, 7.0))) * (0.78 + 0.44 * mid.r); stone_ *= 0.86 + 0.30 * smoothstep(0.42, 0.05, off_);      // rubbed pale by ropes along the very edge
		stone_ = mix(stone_, vec3(0.070, 0.062, 0.052), max(cut, smoothstep(0.045 + aa, 0.02, abs(off_ - 0.84))) * 0.78);
		// every fourth block has an iron ring let into it
		vec2 at_ = vec2((bl - id) * 1.45, off_ - 0.45); float d_ = length(at_); float has = step(abs(mod(id, 4.0) - 1.0), 0.1); stone_ = mix(stone_, stone_ * vec3(0.62, 0.48, 0.38), has * smoothstep(0.34, 0.12, length(at_ * vec2(1.0, 0.7) + vec2(0.0, 0.10))) * 0.8); stone_ = mix(stone_, vec3(0.035, 0.032, 0.034), has * smoothstep(0.045 + px, 0.035, abs(d_ - 0.17)));
		ca = mix(ca, stone_, quay * 0.94); ra = mix(ra, stone_ * 0.8, quay * 0.94); cn = mix(cn, vec3(0.5, 0.5, 1.0), quay * 0.8); rn = mix(rn, vec3(0.5, 0.5, 1.0), quay * 0.8);
	}
#endif
	ra = mix(ra, vec3(0.060, 0.055, 0.050), gutter * edge * 0.6);
	vec3 a = mix(ca, ra * 1.25, road);
	vec3 o = mix(co, ro, road);
	vec3 n = bend(n0, mix(cn, rn, road), mix(0.75, firm, road));
	// Cliffs: rock projected from the side
	float cliff = smoothstep(0.86, 0.66, n0.y + (co.b - 0.5) * 0.18);
	if (cliff > 0.001) {
		vec3 w = pow(abs(n0), vec3(4.0)); w /= w.x + w.y + w.z;
		vec2 ux = vec2(wp.z, -wp.y) / 5.0; vec2 uy = p / 5.0; vec2 uz = vec2(wp.x, -wp.y) / 5.0;
		vec3 ka = IN(texture(rock_a, ux).rgb) * w.x + IN(texture(rock_a, uy).rgb) * w.y + IN(texture(rock_a, uz).rgb) * w.z;
		vec3 ko = ROCK_O(ux, uy, uz, w);
		vec2 dx = texture(rock_n, ux).rg * 2.0 - 1.0; vec2 dz = texture(rock_n, uz).rg * 2.0 - 1.0;
		vec3 kn = normalize(n0 + vec3(0.0, dx.y, dx.x) * w.x * 0.9 + vec3(dz.x, dz.y, 0.0) * w.z * 0.9);
		ka *= mix(vec3(1.18, 1.0, 0.84), vec3(0.78, 0.92, 0.88), south);
#if defined(TOWN_IQUITOS) || defined(TOWN_KINSHASA)
		ka = mix(ka, vec3(0.175, 0.092, 0.050) * (0.5 + 1.6 * dot(ka, vec3(0.333))), 0.80);
#endif
#if !defined(TOWN_IQUITOS) && !defined(TOWN_KINSHASA)
		{	// the wall of the quay: courses of stone, green where the water reaches
			float wall_ = smoothstep(0.02, -0.02, off_ - 0.05) * smoothstep(-1.6, -1.2, off_) * smoothstep(16.0, 14.0, abs(p.x - 80.0)) * inside; float row = wp.y / 0.26; float run = (abs(n0.x) > abs(n0.z) ? p.y : p.x) / 0.9 + 0.5 * mod(floor(row), 2.0); vec2 c_ = abs(fract(vec2(run, row)) - 0.5);
			vec3 kw = vec3(0.250, 0.222, 0.178) * (0.62 + 0.6 * hash(vec2(floor(run), floor(row)))); kw = mix(kw, vec3(0.055, 0.048, 0.040), smoothstep(0.38, 0.48, max(c_.x * 0.98, c_.y)) * 0.8); kw = mix(kw, vec3(0.050, 0.082, 0.032), smoothstep(-0.05, -0.26, wp.y + (mid.g - 0.5) * 0.2) * 0.75); ka = mix(ka, kw, wall_ * 0.9);
		}
#endif
		a = mix(a, ka, cliff); o = mix(o, ko, cliff); n = normalize(mix(n, kn, cliff));
	}
#if !defined(TOWN_IQUITOS) && !defined(TOWN_KINSHASA)
	{ float lava = smoothstep(11.6, 10.6, kr) * smoothstep(7.5, 8.0, kr); a = mix(a, vec3(0.052, 0.056, 0.068) * (0.6 + 0.8 * mid.g), lava); }      // below the columns of view/basalt.gd
#endif
	// Damp banks and river bed
	float wet = smoothstep(0.10, -0.12, wp.y) * inside;
	float paved = road * smoothstep(8.6, 8.0, kr); a = mix(a, vec3(0.105, 0.095, 0.070) * (0.7 + 0.6 * mid.g), wet * 0.62 * (1.0 - paved));
	a *= mix(1.0, 0.50, wet * (1.0 - paved));
	float rough = mix(o.g, 0.22, wet * 0.8);
	a *= 0.72 + 0.36 * big.b;
	a = mix(vec3(dot(a, vec3(0.3, 0.55, 0.15))), a, 0.82) * vec3(0.94, 0.98, 1.06);
	// After rain: darker stone, and puddles in the hollows that show the sky
	vec3 sheen = vec3(0.0);
	if (rained > 0.0) {
		float hollow_ = textureLod(noise_tex, p / 17.0 + 0.21, 4.5).r * 0.75 + textureLod(noise_tex, p / 5.5, 4.5).g * 0.25;
		float pool = smoothstep(0.575, 0.625, hollow_ + (rained - 1.0) * 0.14) * smoothstep(0.93, 0.98, n0.y) * smoothstep(-0.05, 0.0, wp.y);
		float soak = rained * smoothstep(-0.12, 0.0, wp.y); a *= mix(1.0, 0.58, soak); rough = mix(rough, 0.30, soak * 0.8); rough = mix(rough, 0.06, pool); a *= mix(1.0, 0.62, pool); n = normalize(mix(n, vec3(0.0, 1.0, 0.0), pool * 0.92));
		vec3 look = normalize(CAMERA_POSITION_WORLD - wp); float graze = 0.10 + 0.9 * pow(1.0 - clamp(dot(look, n), 0.0, 1.0), 3.0); vec2 sky = p * 0.06 - look.xz * 0.8;
		sheen = mix(mix(vec3(0.26, 0.36, 0.52), vec3(0.64, 0.63, 0.64), smoothstep(0.44, 0.60, textureLod(noise_tex, sky, 5.0).r)), vec3(0.10, 0.14, 0.34), dusk) * (graze * pool * 0.85 + graze * soak * 0.10);
	}
	float fog = mix(0.35, texture(fog_tex, p / vec2(160.0, 100.0)).r, inside);
	ALBEDO = a * mix(vec3(0.20, 0.24, 0.36), vec3(1.0), fog) * mix(vec3(1.0), vec3(0.60, 0.64, 0.74), dusk); EMISSION = (glow + sheen + a * vec3(1.0, 0.56, 0.22) * texture(lamp_tex, p / vec2(160.0, 100.0)).r * inside * smoothstep(0.25, 0.85, dusk) * 9.0) * mix(0.4, 1.0, fog);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	AO = o.r * hollow; AO_LIGHT_AFFECT = 0.6;
	ROUGHNESS = rough; SPECULAR = 0.4;
	OUT_ALBEDO OUT_EMISSION
}
