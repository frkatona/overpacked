shader_type spatial;
// The same behind things that fly about the yard. Signals, not colours, as in world.gdshader.
render_mode unshaded, fog_disabled, shadows_disabled, cull_disabled;
uniform float kind;
void fragment() { float s = fract(UV.y * 2.5 + .2); if (UV.x < .5 && s < .5 - UV.x) discard; ALBEDO = vec3(1., 0., kind / 255.); }
