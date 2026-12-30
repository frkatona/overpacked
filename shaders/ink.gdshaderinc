// Which colour a kind of thing has at a tone: one row for each kind, three tones across.
uniform sampler2D palette : source_color, filter_nearest, repeat_disable;
vec3 ink_of(int kind, int tone) { return texelFetch(palette, ivec2(tone, kind), 0).rgb; }
// The drawing of a great blow: whether a point of the screen shows it yet, or still. Whole round the blow, thinning out in dots further off, and less of it as impact goes from 1 to 0.
uniform float impact = 0.; uniform vec2 hit_at = vec2(240., 135.); uniform vec3 paper : source_color = vec3(1.);
bool drawn(vec2 p, float tall, float b) { return impact > 0. && b < impact * 1.05 * (1. - smoothstep(.2, .72, length((p - hit_at) / tall * vec2(.8, 1.)))); }
float bayer(ivec2 p) { int x = p.x & 3, y = p.y & 3; int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5); return float(m[y * 4 + x]) / 16. + .03125; }
