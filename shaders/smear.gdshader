shader_type spatial;
// The path of a blade between two drawings, in the studio with the figure, so that it gets the figure's line. Its tail breaks up like a dry brush.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
uniform float kind;
void fragment() { float s = fract(UV.y * 3.5 + .2); if (UV.x < .62 && s < .62 - UV.x) discard; ALBEDO = vec3(UV.y > .55 ? 1. : .6, .5, kind / 255.); }
