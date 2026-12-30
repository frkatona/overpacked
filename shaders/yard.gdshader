shader_type spatial;
// The whole picture: flat inks, hatched shadows, lines round everything, the fog and the sky.
render_mode unshaded, depth_test_disabled, depth_draw_never, fog_disabled, shadows_disabled, cull_disabled;
#include "ink.gdshaderinc"
#include "dots.gdshaderinc"
uniform sampler2D screen : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D depths : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D normals : hint_normal_roughness_texture, filter_nearest, repeat_disable;
uniform vec3 sky[5] : source_color;
uniform vec3 moon[3] : source_color;
uniform vec3 cloud[2] : source_color;
uniform vec3 ridge[3] : source_color;
uniform vec3 fog[3] : source_color;
uniform vec3 ink : source_color;
uniform vec3 lampglow : source_color;
uniform float throw_ = 0.;         // changes the lines from one blow to the next
uniform int fog_kind; uniform int ink_kind; uniform int glow_a; uniform int glow_b; uniform int glow_c; uniform int glow_d;
uniform int soft = 999;             // from this number on, kinds are patches on one and the same thing, and there's no line between them
uniform int stuck = 0;             // 0: the dots lie on the screen. 1: they stay on things. 2 and 3: only the dots of either, for looking at them
uniform float quiet = .72;          // how much of their spread the dots keep: 1 is as they first were
uniform float nearer = 0.;          // and how much of that is taken off what is near
uniform float murk = 40.;           // how far off things lose their colour, and are only shapes in the fog
uniform vec3 moon_at = vec3(.2, .24, -.95);
const float NEAR_ = 3., FAR_ = 30.;   // from here to there they come in
void vertex() { POSITION = vec4(VERTEX.xy * 2., 1., 1.); }
float hash(float x) { return fract(sin(x * 91.7) * 9871.3); }
float billow(float az, float el, float t) { return sin(az * 5. + 2.6 * sin(el * 13. + az) + t * .1) + .9 * sin(el * 21. + 2.2 * sin(az * 3. + 1.)) + .35 * sin(az * 17. + el * 30.); }
float teeth(float az, float el, int j) {
	float base = j == 0 ? .045 : j == 1 ? .0 : -.045, amp = j == 0 ? .03 : j == 1 ? .025 : .015, tall = j == 0 ? .05 : j == 1 ? .07 : .08, freq = j == 0 ? 30. : j == 1 ? 21. : 14.;
	float f = az * freq + float(j) * 3.3, i = floor(f), tooth = 1. - abs((f - i) * 2. - 1.);
	return base + amp * sin(az * 3. + float(j) * 2.) + tall * (.35 + .65 * hash(i + float(j) * 7.)) * floor(tooth * 6. + .5 * mod(floor(el * 160.), 2.)) / 6.;
}
vec3 heavens(vec3 d, float b, float px, float t) {
	float el = asin(clamp(d.y, -1., 1.)), az = atan(-d.z, d.x);
	float k = clamp(1. - (el + .02 * sin(az * 9.)) / .95, 0., .999) * 4.6; vec3 c = sky[int(clamp(floor(k + (b - .5) * .55), 0., 4.))];
	vec2 cell = floor(vec2(az, el) * 170.); if (el > .3 && fract(sin(dot(cell, vec2(12.9898, 78.233))) * 43758.5453) > .9965) c = moon[0];
	vec3 m = normalize(moon_at); float a = degrees(acos(clamp(dot(d, m), -1., 1.))); vec3 r = normalize(cross(m, vec3(0., 1., 0.))), u = cross(r, m); vec2 q = degrees(vec2(dot(d, r), dot(d, u)));
	if (a < 15.2 && b > .5) c = moon[1];
	if (a < 12.6) { c = ink; if (a < 12.) { c = moon[0]; if (length(q - vec2(3.2, 2.2)) > 11.2) c = moon[1]; if (length(q - vec2(5.6, 4.)) > 13.2) c = moon[2]; vec3 hole[4] = vec3[](vec3(-4., 4., 2.2), vec3(3., -3., 3.), vec3(4.5, 5., 1.4), vec3(-5., -4., 1.3)); for (int i = 0; i < 4; i++) if (length(q - hole[i].xy) < hole[i].z) c = moon[1]; } }
	if (el > .13 && el < .95) { float w = billow(az, el, t), e = 26. * px; if (w > 1.12) c = (w < 1.36 || billow(az, el - px * 4., t) < 1.12) ? cloud[1] : cloud[0]; else if (w > 1.12 - e) c = ink; }
	for (int j = 0; j < 3; j++) { float h = teeth(az, el, j); if (el < h) c = ridge[j]; else if (el < max(h, max(teeth(az - px, el, j), teeth(az + px, el, j))) + px) c = j == 0 ? ridge[1] : ink; }
	return c;
}
float far_at(ivec2 p, mat4 ip, vec2 size) { p = clamp(p, ivec2(0), ivec2(size) - 1); float d = texelFetch(depths, p, 0).r; if (d <= 0.) return 1e4; vec4 v = ip * vec4((vec2(p) + .5) / size * 2. - 1., d, 1.); return -v.z / v.w; }
bool other(int a, ivec2 q) { int b = int(round(texelFetch(screen, q, 0).b * 255.)); return a != b && (a < soft || b < soft); }
float gap(ivec2 p, mat4 ip, vec2 s) { return min(min(far_at(p + ivec2(1, 0), ip, s), far_at(p - ivec2(1, 0), ip, s)), min(far_at(p + ivec2(0, 1), ip, s), far_at(p - ivec2(0, 1), ip, s))); }
bool edge(ivec2 p, mat4 ip, vec2 s) { float z = far_at(p, ip, s), n = gap(p, ip, s); return n < z * .955 - .12 && n < 60.; }
void fragment() {
	vec2 size = VIEWPORT_SIZE; ivec2 p = ivec2(FRAGCOORD.xy); mat4 ip = INV_PROJECTION_MATRIX; float b = bayer(p); vec3 s = texelFetch(screen, p, 0).rgb; float z = far_at(p, ip, size); int id = int(round(s.b * 255.));
	vec4 v = ip * vec4((vec2(p) + .5) / size * 2. - 1., .5, 1.); vec3 look = normalize((INV_VIEW_MATRIX * vec4(v.xyz / v.w, 0.)).xyz); vec3 eye = INV_VIEW_MATRIX[3].xyz; float px = 1. / (size.y * .5 * PROJECTION_MATRIX[1][1]); px = abs(px); vec3 c;
	if (stuck > 0 && stuck < 3) {
		if (z > 9e3) { float up = cos(asin(clamp(look.y, -1., 1.))); vec2 q = vec2(atan(-look.z, look.x) * max(.05, floor(up * 6. + .5) / 6.), asin(clamp(look.y, -1., 1.))); b = dots(q, vec2(px, 0.), vec2(0., px)); }   // the sky's hang in the sky
		else { float h = texelFetch(normals, p, 0).w; if (h < .99 && h > .005) b = h; }   // whatever has none of its own keeps the screen's
	}
	float raw = b, much = quiet * mix(1., smoothstep(NEAR_, FAR_, z), nearer); if (stuck < 2) b = .5 + (b - .5) * much;
	if (z > 9e3) c = heavens(look, b, px, TIME);
	else if (id == fog_kind) { vec3 w = eye + look * ((eye.y + 9.) / max(.004, -look.y)); vec2 q = vec2(w.x, -w.z); float n = sin(q.x * .11 + 1.6 * sin(q.y * .07 + TIME * .2)) + sin(q.y * .16 + 1.4 * sin(q.x * .09 - TIME * .15)) + (b - .5) * .3; c = z > 95. ? fog[0] : n > .55 ? fog[0] : n > -.5 ? fog[1] : fog[2]; }
	else {
		int tone = s.r + (b - .5) * .1 < .17 ? 0 : s.r + (b - .5) * .07 < .5 ? 1 : 2; bool warm = s.g + (b - .5) * .4 > .34, shines = id == glow_a || id == glow_b || id == glow_c || id == glow_d; if (warm) tone = min(tone + 1, 2); if (shines) tone = 1;
		c = z > murk + (b - .5) * 2.5 && !(shines && z < 60.) ? ridge[2 - tone] : ink_of(id, tone); if (warm && !shines && s.g + (b - .5) * .8 > .95) c = mix(c, lampglow, .5);
		if (tone == 0 && z < min(34., murk) && !shines && (stuck == 1 ? raw < .15 * much : ((p.x + p.y) & 3) == 0)) c = stuck == 1 ? ink : mix(c, ink, much);
		if (z < 26. && id != ink_kind) { ivec2 l = p - ivec2(1, 0), u = p - ivec2(0, 1); vec3 n = texelFetch(normals, p, 0).xyz * 2. - 1.; float zl = far_at(l, ip, size), zu = far_at(u, ip, size); if (abs(z - zl) < 1.2 && abs(z - zu) < 1.2 && (dot(n, texelFetch(normals, l, 0).xyz * 2. - 1.) < .8 || dot(n, texelFetch(normals, u, 0).xyz * 2. - 1.) < .8 || other(id, l) || other(id, u))) c = mix(c, ink, .75); }
	}
	float n = gap(p, ip, size);
	if (edge(p, ip, size)) c = ink;
	else if (n >= 60. && n < 130. && n < z * .9 - 1.) c = ridge[2];
	else if (min(n, z) < 20.) for (int i = 0; i < 4; i++) { ivec2 o = p + ivec2(i == 0 ? 1 : i == 1 ? -1 : 0, i == 2 ? 1 : i == 3 ? -1 : 0); if (edge(o, ip, size) && gap(o, ip, size) < 20.) { c = ink; break; } }
	if (drawn(vec2(p), size.y, bayer(p))) {   // ink on paper, with something of the colours left in it
		bool light = dot(c, vec3(.3, .59, .11)) > .13 + (b - .5) * .05; vec2 d = (vec2(p) - hit_at) / size.y; float far = length(d * vec2(.8, 1.)), a = atan(d.y, d.x) / 6.2831853 + .5;
		for (int i = 0; i < 2; i++) { float n = i == 0 ? 34. : 61., k = floor(a * n), h1 = hash(k + throw_ + float(i) * 40.), h2 = hash(k * 1.7 + throw_ + 9.); if (h1 > .42 && abs(fract(a * n) - .5) < (far - .2 - h2 * .35) * (.35 + h1 * .7)) light = false; }
		float burst = .10 + .11 * abs(fract(a * 9. + throw_ * .37) * 2. - 1.) + .03 * hash(floor(a * 18.) + throw_); if (far < burst) light = true; else if (far < burst + .022) light = false;
		c = light ? mix(c, paper, .6) : ink;
	}
	if (stuck > 1) c = vec3(b);
	ALBEDO = c;
}
