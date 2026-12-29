// Dots that stay on what they are on. The idea is Rune Skovbo Johansen's surface-stable fractal dithering; this is written from the idea, not from his code.
// A dot has its place on the surface, so it moves with the thing and not with the screen. So that dots stay about as large in the picture however near one is, the pattern is one of itself in finer and finer steps:
// from twice as near, a new row has come in between every two, and none of the old ones has moved. In between, the new ones come one after another, in the order of a Bayer matrix.
// What comes out is a height between 0 and 1, spread evenly: whoever is brighter than it at a point is light there.
const float DOT_EVERY = 3.4;   // how many of the picture's points lie between two dots, about
float dot_one(vec2 cell, float among) {   // when it comes in, of four: the ones on even places belong to the coarser pattern and are always there
	vec2 m = mod(cell, 2.); float order = m.x + m.y < .5 ? 0. : m.x > .5 && m.y > .5 ? 1. : m.x > .5 ? 2. : 3.; return clamp(among - order, 0., 1.);
}
// at: where on the surface, dx and dy: how that changes from one of the picture's points to the next
float dots(vec2 at, vec2 dx, vec2 dy) {
	float a = dot(dx, dx) + dot(dy, dy), d = abs(dx.x * dy.y - dx.y * dy.x), r = sqrt(max(0., a * a - 4. * d * d)), wide = sqrt((a + r) * .5), slim = d / max(wide, 1e-9);   // how far one point reaches, the long way and the short way
	float every = DOT_EVERY * pow(max(wide, 1e-7), .72) * pow(max(slim, wide * .04), .28), l = log2(every), f = fract(l), size = exp2(floor(l));   // the finest pattern there is now, and how much of it
	float thick = pow(4., -f), among = clamp(thick * 4., 1., 4.);   // just after a step all four, and only the one just before the next
	vec2 p = at / size, c = floor(p); float best = 9.;
	for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++) { vec2 q = c + vec2(float(x), float(y)); float in_ = dot_one(q, among); if (in_ > .01) { vec2 e = p - q; best = min(best, dot(e, e) / in_); } }
	for (int i = 0; i < 4; i++) { vec2 q = (floor(p * .5) + vec2(float(i & 1), float(i >> 1))) * 2.; vec2 e = p - q; best = min(best, dot(e, e)); }   // the old ones, which may be farther off
	float t = 3.14159 * best * thick;   // the share of the picture that lies nearer to a dot than this
	return clamp(t < .7854 ? t : 1. - (1.5708 - min(t, 1.5708)) * (1.5708 - min(t, 1.5708)) / .6169 * .2146, .02, .98);
}
// The same for a thing in space, laid on it from whichever side it looks to
float dots_on(vec3 at, vec3 n, vec3 dx, vec3 dy) { n = abs(n); return n.y >= max(n.x, n.z) * .99 ? dots(at.xz, dx.xz, dy.xz) : n.x > n.z ? dots(at.zy, dx.zy, dy.zy) : dots(at.xy, dx.xy, dy.xy); }
