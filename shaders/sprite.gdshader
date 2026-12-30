shader_type spatial;
// A flat figure that faces the screen, one of its pixels to one of the picture's. Its line is drawn here, outside the figure.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never;
#include "ink.gdshaderinc"
uniform sampler2D sheet : filter_nearest, repeat_disable;
uniform vec3 accent : source_color = vec3(1., 0., .2);
uniform float quiet = .72; uniform float nearer = 0.; varying flat float off_;   // as in yard.gdshader
uniform int ink_kind; uniform int glow_a; uniform int glow_b;
instance uniform vec4 cell = vec4(0., 0., 128., 1.);   // where on the sheet, how big, and how high its middle is
instance uniform vec4 style = vec4(2., -1., 1., 0.);   // how thick a line, the colour round it (-1 for none), its tone, and 1 for a flash
instance uniform float ppm = 40.;                      // how large it was taken; through a trunk it is nearer or farther than that
global uniform vec4 door_plane_a; global uniform vec4 door_plane_b;
void vertex() {
	vec4 v = VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz + vec3(0., cell.w, 0.), 1.); float l = length(v.xyz); vec4 c = PROJECTION_MATRIX * vec4(v.xyz * max(.2, l - .75) / l, 1.);
	float big = 1.; bool gone = false; if ((CAMERA_VISIBLE_LAYERS & 12288u) != 0u) { big = clamp(abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * .5 / max(.3, -v.z) / max(1., ppm), .1, 6.); vec4 q = (CAMERA_VISIBLE_LAYERS & 4096u) != 0u ? door_plane_a : door_plane_b; gone = dot(MODEL_MATRIX[3].xyz + vec3(0., cell.w, 0.), q.xyz) < q.w; }
	else { float want = abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y * .5 / max(.3, -v.z) / max(1., ppm); if (want > 1.12) big = min(want, 4.); }
	vec2 at = floor((c.xy / c.w * .5 + .5) * VIEWPORT_SIZE) + VERTEX.xy * vec2(1., sign(PROJECTION_MATRIX[1][1])) * cell.z * big; POSITION = vec4((at / VIEWPORT_SIZE * 2. - 1.) * c.w, c.z, c.w); UV = vec2(VERTEX.x + .5, .5 - VERTEX.y);
	off_ = quiet * mix(1., smoothstep(3., 30., -v.z), nearer);
	if (v.z > -.3 || gone) POSITION = vec4(2., 2., 2., 1.);
}
vec4 look(ivec2 q) { return q.x < 0 || q.y < 0 || q.x >= int(cell.z) || q.y >= int(cell.z) ? vec4(0.) : texelFetch(sheet, ivec2(cell.xy) + q, 0); }
void fragment() {
	ivec2 q = ivec2(floor(UV * cell.z)); vec4 s = look(q); float b = bayer(q); int thick = int(style.x); ALPHA = 1.; bool blow = drawn(floor(FRAGCOORD.xy), VIEWPORT_SIZE.y, bayer(ivec2(FRAGCOORD.xy)));
	if (s.a > .5) {
		int id = int(round(s.b * 255.)); bool glows = id == glow_a || id == glow_b; int tone = glows ? 1 : s.r + (b - .5) * .08 * off_ < .32 ? 0 : s.r < .76 ? 1 : 2; vec3 c = ink_of(id, tone);
		if (thick > 1 && !glows) { vec4 l = look(q - ivec2(1, 0)), u = look(q - ivec2(0, 1)); int il = int(round(l.b * 255.)), iu = int(round(u.b * 255.)); if (l.a > .5 && u.a > .5 && il != glow_a && iu != glow_a && il != glow_b && iu != glow_b && (il != id || iu != id || abs(u.g - s.g) > .5)) c = ink_of(ink_kind, 0); }
		ALBEDO = blow ? (style.w > .5 ? accent : ink_of(ink_kind, 0)) : style.w > .5 ? vec3(1.) : c;
	} else {
		float d = 99.; for (int y = -4; y <= 4; y++) for (int x = -4; x <= 4; x++) if (look(q + ivec2(x, y)).a > .5) d = min(d, float(x * x + y * y));
		float t = float(thick * thick) + 1.5, r = float((thick + 1) * (thick + 1)) + 1.5;
		if (blow) { if (d < t) ALBEDO = paper; else discard; }
		else if (d < t) ALBEDO = ink_of(ink_kind, 0); else if (style.y >= 0. && d < r) ALBEDO = ink_of(int(style.y), int(style.z)); else discard;
	}
}
