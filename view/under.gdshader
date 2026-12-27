shader_type canvas_item;
// The card with the city under the city: a painted tunnel (tools/blender/under.py) that a lantern really lights, because the second picture says
// which way every spot faces. It is drawn flat on the screen, where a browser and a computer agree about colours: no screen.gdshaderinc.
uniform sampler2D colour : filter_linear_mipmap;
uniform sampler2D faces : filter_linear_mipmap;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec2 lamp = vec2(0.0, 1.0);      // where the lantern is, in metres: from the middle, above the floor
uniform vec3 sky = vec3(0.9, 0.95, 1.0); // what falls down the shafts
uniform float open_ = 1.0;
const vec2 SIZE = vec2(16.0, 5.3125);
void fragment() {
	vec4 t = texture(colour, UV); vec3 c = t.rgb * t.rgb * (0.3 + 0.7 * t.rgb); vec3 n = normalize(texture(faces, UV).rgb * 2.0 - 1.0);
	vec2 p = vec2((UV.x - 0.5) * SIZE.x, (1.0 - UV.y) * SIZE.y - 1.05);
	float flick = 0.92 + 0.08 * sin(TIME * 11.0) * sin(TIME * 7.3 + 1.0);
	vec3 to = vec3(lamp - p, 1.1); float d = length(to); float face = max(dot(n, to / d), 0.0);
	vec3 light = vec3(0.055, 0.085, 0.165) + vec3(5.4, 2.85, 1.10) * flick * (0.25 + 0.75 * face) / (1.0 + d * d * 0.62);
	float shaft = smoothstep(1.5, 0.2, abs(abs(p.x) - 6.4)) * smoothstep(-1.2, 3.6, p.y); light += sky * shaft * (0.55 + 0.45 * n.y) * 1.3;
	float water = smoothstep(0.02, 0.10, t.g - t.r); light += water * vec3(0.9, 1.5, 1.2) * smoothstep(0.55, 0.75, texture(noise_tex, vec2(p.x * 0.35 + TIME * 0.05, p.y * 1.7 - TIME * 0.03)).r) * (0.4 + 2.0 / (1.0 + d * d * 0.5));
	c *= light * 1.5; c = c / (0.75 + 0.45 * c);
	vec2 m = vec2(0.5 * SIZE.x - abs(p.x), min(p.y + 1.05, SIZE.y)); float torn = texture(noise_tex, p / 3.1).r * 0.30 + texture(noise_tex, p / 0.7).g * 0.10;      // torn out by hand on three sides, the street is the fourth
	float edge = min(m.x, m.y) - torn; float px = SIZE.x * fwidth(UV.x);
	c = mix(vec3(0.80, 0.74, 0.62), c, smoothstep(0.07, 0.07 + px, edge));
	COLOR = vec4(pow(clamp(c, vec3(0.0), vec3(1.0)), vec3(0.4545)), t.a * smoothstep(0.0, px, edge) * open_);
}
