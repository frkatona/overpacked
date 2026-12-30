shader_type spatial;
// Things that fly off for a moment, always turned to the screen: a square, a round puff, a star, a cross, a ticket, a sock or a leaf, each with its line.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never;
uniform vec3 ink : source_color;
uniform int form = 0;
void vertex() { float s = length(MODEL_MATRIX[0].xyz); vec3 c = MODEL_MATRIX[3].xyz; s *= clamp(-(VIEW_MATRIX * vec4(c, 1.)).z / 5., .12, 1.); vec2 v = VERTEX.xy; float a = INSTANCE_CUSTOM.x; if (form > 3) v.x *= .3 + .7 * abs(cos(TIME * 6.5 + float(INSTANCE_ID) * 1.9)); v = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * v; MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(INV_VIEW_MATRIX[0].xyz * s, 0.), vec4(INV_VIEW_MATRIX[1].xyz * s, 0.), vec4(INV_VIEW_MATRIX[2].xyz * s, 0.), vec4(c, 1.)); VERTEX = vec3(v, 0.); }
void fragment() {
	vec2 p = UV * 2. - 1.; float e = max(fwidth(UV.x) * 2.6, .16), d = form == 0 ? max(abs(p.x), abs(p.y)) : length(p); if (form == 2) { float a = atan(p.y, p.x) * 6. / 6.2831853, k = abs(fract(a) * 2. - 1.); d = length(p) / mix(.38, 1., k); }
	if (form == 3) d = max(max(abs(p.x), abs(p.y)), min(abs(p.x), abs(p.y)) * 2.6);
	bool line = false;
	if (form == 4) { d = max(abs(p.x), abs(p.y) * 1.7); if (length(p - vec2(sign(p.x), 0.)) < .26) discard; line = abs(p.x - .35) < .07; }
	if (form == 5) { d = min(max(abs(p.x + .25) / .34, abs(p.y + .2) / .8), max(abs(p.x - .1) / .72, abs(p.y - .62) / .36)); line = abs(p.y + .55) < .08 && p.x < .1; }
	if (form == 6) { float y = p.y * .5 + .5; d = abs(p.x) / max(.05, .62 * sin(3.14159 * pow(clamp(y, 0., 1.), .75))); line = abs(p.x) < .07; }
	if (d > 1.) discard; ALBEDO = d > 1. - e || line ? ink : COLOR.rgb; ALPHA = 1.;
}
