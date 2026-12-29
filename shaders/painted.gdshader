shader_type spatial;
// Like world.gdshader, but what kind of thing a point is comes from a texture: red is its number, green how much lighter or darker it is than the light makes it.
// Blue is for what is carved out of one white stone: the light falls off sooner on it, so that its folds show, and it's never quite dark.
render_mode diffuse_lambert, specular_disabled, fog_disabled, cull_disabled;
#include "dots.gdshaderinc"
uniform sampler2D tex : filter_nearest, repeat_enable;
global uniform vec4 door_plane_a; global uniform vec4 door_plane_b;
varying vec3 at_; varying vec3 n_;
void vertex() { at_ = VERTEX; n_ = NORMAL; }
void fragment() {
	if ((CAMERA_VISIBLE_LAYERS & 12288u) != 0u) { vec4 q = (CAMERA_VISIBLE_LAYERS & 4096u) != 0u ? door_plane_a : door_plane_b; if (dot((INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz, q.xyz) < q.w) discard; }
	vec2 size = vec2(textureSize(tex, 0)), at = UV * size; float fine = max(length(dFdx(at)), length(dFdy(at)));   // how many of its points fall on one of the picture's
	float k = exp2(floor(log2(max(1., fine * .75)))); vec4 t = texture(tex, (floor(at / k) * k + .5) / size);   // from far away only every second or fourth, always the same ones, or it would crawl
	float d = (t.g * 255. - 128.) / 40. * clamp(1.5 - fine * .32, 0., 1.);
	ALBEDO = vec3((1. + min(d, 0.) * .62) * (1. - .5 * t.b), 1., 0.); ROUGHNESS = dots_on(at_, n_, dFdx(at_), dFdy(at_)); EMISSION = vec3(max(d, 0.) * .22 + .14 * t.b, 0., floor(t.r * 255. + .5) / 255.); }
