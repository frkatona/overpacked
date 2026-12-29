shader_type spatial;
// A splinter of light or wood, drawn out along the way it flies.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never;
uniform vec3 ink : source_color;
void vertex() {
	float s = length(MODEL_MATRIX[1].xyz); vec3 c = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.)).xyz; vec2 d = (VIEW_MATRIX * vec4(MODEL_MATRIX[1].xyz, 0.)).xy; d = length(d) > .001 ? normalize(d) : vec2(0., 1.); vec2 o = vec2(-d.y, d.x);
	s *= clamp(-c.z / 5., .12, 1.);   // small when it comes close to the eye
	MODELVIEW_MATRIX = mat4(1.); VERTEX = c + vec3(d * VERTEX.y * s * 3.2 + o * VERTEX.x * s * .85, 0.);
}
void fragment() { float half_ = (1. - abs(UV.y * 2. - 1.)), x = abs(UV.x * 2. - 1.); if (x > half_) discard; ALBEDO = x > half_ - max(fwidth(UV.x) * 2.4, .3) ? ink : COLOR.rgb; ALPHA = 1.; }
