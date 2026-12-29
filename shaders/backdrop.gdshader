shader_type canvas_item;
// Behind the menus: stripes that never stop, dots, and a great many suitcases. With see > 0 the game shows through one side.
uniform vec3 one : source_color; uniform vec3 two : source_color; uniform vec3 three : source_color; uniform vec3 ink : source_color;
uniform vec2 size = vec2(480., 270.); uniform float t = 0.; uniform float see = 0.; uniform float open = 1.; uniform float jolt = 0.;
float case_(vec2 p) { vec2 b = abs(p) - vec2(8., 5.5); float d = max(b.x, b.y); vec2 h = abs(p - vec2(0., -7.)) - vec2(3.2, 2.); float handle = max(h.x, h.y); return (d < 0. && abs(abs(p.x) - 4.) > .8) || (handle < 0. && handle > -1.3) ? 1. : 0.; }
void fragment() {
	vec2 p = floor(UV * size); float d = p.x + p.y * .55; vec3 c = fract((d - t * 16.) / 58.) < .5 ? one : mix(one, two, .55);
	vec2 q = mat2(vec2(.978, -.208), vec2(.208, .978)) * p + vec2(t * 9., -t * 5.); vec2 cell = floor(q / vec2(34., 27.)); q = mod(q + vec2(mod(cell.y, 2.) * 17., 0.), vec2(34., 27.)) - vec2(17., 13.5); if (case_(q) > .5) c = mix(c, two, .8);
	float slab = p.x - size.x * .56 + p.y * .42 - jolt * 26.; if (slab > 0.) { c = three; vec2 g = mod(p + vec2(floor(t * 10.), 0.), 6.) - 3.; float r = clamp((slab - 30.) / 90., 0., 1.) * 3.6; if (length(g) < r) c = mix(three, two, .75); } else if (slab > -5.) c = ink; else if (slab > -8.) c = vec3(1.);
	float a = 1.; if (see > 0.) { float k = clamp((p.x - size.x * .52 + p.y * .42) / 60., 0., 1.); if (k > .0) { ivec2 i = ivec2(p); a = k > .5 ? 0. : ((i.x + i.y) & 1) == 0 ? 1. : 0.; if (slab > -8. && slab <= 0.) a = 1.; } }
	COLOR = vec4(c, a);
}
