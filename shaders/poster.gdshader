shader_type canvas_item;
// The knight on the menu: the same drawing as in the yard, at the size of a poster, with a thick line and another round that.
#include "ink.gdshaderinc"
uniform int ink_kind; uniform int glow_a; uniform vec3 rim : source_color; uniform vec3 drop : source_color; uniform float flash = 0.; uniform float dim = 0.; uniform float thin = 0.;
vec4 look(sampler2D s, ivec2 q, ivec2 n) { return q.x < 0 || q.y < 0 || q.x >= n.x || q.y >= n.y ? vec4(0.) : texelFetch(s, q, 0); }
void fragment() {
	ivec2 n = textureSize(TEXTURE, 0), q = ivec2(floor(UV * vec2(n))); vec4 s = look(TEXTURE, q, n); COLOR = vec4(0.);
	if (s.a > .5) { int id = int(round(s.b * 255.)); int tone = id == glow_a ? 1 : s.r + (bayer(q) - .5) * .08 < .32 ? 0 : s.r < .76 ? 1 : 2; vec4 l = look(TEXTURE, q - ivec2(1, 0), n), u = look(TEXTURE, q - ivec2(0, 1), n); bool crease = l.a > .5 && u.a > .5 && id != glow_a && int(round(l.b * 255.)) != glow_a && int(round(u.b * 255.)) != glow_a && (int(round(l.b * 255.)) != id || int(round(u.b * 255.)) != id || abs(u.g - s.g) > .42); COLOR = vec4(flash > .5 ? vec3(1.) : crease ? ink_of(ink_kind, 0) : ink_of(id, tone), 1.); if (dim > .5) COLOR.rgb = mix(COLOR.rgb, ink_of(ink_kind, 0), ((q.x + q.y) & 1) == 0 ? .62 : .34); }
	else if (thin > .5) { float d = 99.; for (int y = -2; y <= 2; y++) for (int x = -2; x <= 2; x++) if (look(TEXTURE, q + ivec2(x, y), n).a > .5) d = min(d, float(x * x + y * y)); if (d < 1.5) COLOR = vec4(ink_of(ink_kind, 0), 1.); else if (d < 5.5) COLOR = vec4(rim, 1.); }
	else { float d = 99.; for (int y = -6; y <= 6; y++) for (int x = -6; x <= 6; x++) if (look(TEXTURE, q + ivec2(x, y), n).a > .5) d = min(d, float(x * x + y * y)); if (d < 11.) COLOR = vec4(ink_of(ink_kind, 0), 1.); else if (d < 30.) COLOR = vec4(rim, 1.); else if (look(TEXTURE, q + ivec2(-9, -7), n).a > .5 || look(TEXTURE, q + ivec2(-13, -10), n).a > .5) COLOR = vec4(drop, 1.); }
}
