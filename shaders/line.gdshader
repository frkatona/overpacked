shader_type spatial;
// A straight cut from one place to another, always turned to the screen and pointed at both ends. go: how far along its life it is.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never, skip_vertex_transform;
uniform vec3 tint : source_color; uniform vec3 ink : source_color; uniform float thick = .1; uniform float go = 0.; uniform float blunt = 3.;
void vertex() {
	vec3 along = MODEL_MATRIX[1].xyz, c = MODEL_MATRIX[3].xyz, side = cross(along, CAMERA_POSITION_WORLD - c); side = length(side) > .001 ? normalize(side) : vec3(1., 0., 0.);
	float far = -(VIEW_MATRIX * vec4(c, 1.)).z; VERTEX = (VIEW_MATRIX * vec4(c + along * VERTEX.y + side * VERTEX.x * 2. * max(thick, far * .011), 1.)).xyz;
}
void fragment() {
	float v = 1. - UV.y; if (v > go * 9.) discard;
	float wide = (1. - pow(abs(v * 2. - 1.), blunt)) * min(1., (1. - go) * 2.4), u = abs(UV.x * 2. - 1.); if (u > wide) discard;
	ALBEDO = u > wide - max(.2, fwidth(UV.x) * 2.2) ? ink : tint; ALPHA = 1.;
}
