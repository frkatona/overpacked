// Which colour a kind of thing has at a tone: one row for each kind, three tones across.
uniform sampler2D palette : source_color, filter_nearest, repeat_disable;
vec3 ink_of(int kind, int tone) { return texelFetch(palette, ivec2(tone, kind), 0).rgb; }
float bayer(ivec2 p) { int x = p.x & 3, y = p.y & 3; int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5); return float(m[y * 4 + x]) / 16. + .03125; }
