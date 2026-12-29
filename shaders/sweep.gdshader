shader_type spatial;
// The sweep of a sword, or a ring on the ground: flat colour between two lines.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled, depth_draw_never;
uniform vec3 tint : source_color; uniform vec3 hot : source_color; uniform vec3 ink : source_color; uniform float go = 1.; uniform bool ring = false;
void fragment() {
	float inner; if (ring) inner = 0.; else { float t = clamp((go - UV.x) / .8, 0., 1.); if (UV.x > go || t >= 1.) discard; inner = 1. - .62 * sin((1. - t) * 1.9) * (1. - t * .6); if (UV.y < inner) discard; float s = fract((UV.y - inner) / (1. - inner) * 3. + .15); if (t > .45 && s < (t - .45) * 1.5) discard; }
	float k = (UV.y - inner) / max(.001, 1. - inner), e = ring ? .2 : max(.1, fwidth(k) * 1.4); ALBEDO = k < e || k > 1. - e ? ink : k > .62 ? hot : tint; ALPHA = 1.;
}
