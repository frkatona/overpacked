shader_type spatial;
// The inside of a trunk: what the other one looks out on, already drawn, with a rim that won't keep still. Without a view of it, a drain of ink.
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never, cull_back;
uniform sampler2D view : source_color, filter_nearest, repeat_disable;
uniform vec3 ink : source_color; uniform vec3 tint : source_color; uniform vec3 hot : source_color; uniform vec3 dark : source_color;
uniform float open = 0.; uniform float since = 9.;
void fragment() {
	vec2 p = (UV * 2. - 1.) * vec2(1., 1.25), q = abs(p); float d = min(1. - q.x, 1.25 - q.y), a = atan(p.y, p.x), r = length(p);
	float wob = .035 * sin(a * 7. + TIME * 3.1) + .02 * sin(a * 13. - TIME * 4.7) + .12 * exp(-since * 4.) * sin(a * 5. + since * 30.); vec3 c;
	if (open > .5) { float k = exp(-since * 3.2) * .05; vec2 uv = SCREEN_UV + normalize(p + .0001) * vec2(1., -1.) * k * sin(r * 14. - since * 26.); c = texture(view, uv).rgb; }
	else { float s = fract(a / 6.2831853 * 3. + log(r + .05) * 1.3 + TIME * .35); c = s < .36 ? ink : s < .7 ? dark : tint * .7; if (r < .16 + .02 * sin(TIME * 5.)) c = hot; }
	if (since < .16) c = mix(c, hot, .55);
	if (d < .055 + wob * .5) c = hot; else if (d < .1 + wob) c = tint; else if (d < .125 + wob) c = ink;
	ALBEDO = c; ALPHA = 1.;
}
