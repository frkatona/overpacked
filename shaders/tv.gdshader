shader_type spatial;
// A screen in the world, in its own colours: drawn after yard.gdshader has made its picture of everything else, like the insides of the trunks.
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_never, cull_back;
uniform sampler2D view : source_color, filter_nearest, repeat_disable;
uniform float glow = 1.;
void fragment() { vec2 p = UV * 2. - 1.; float edge = 1. - smoothstep(.86, 1., max(abs(p.x), abs(p.y))) * .55; ALBEDO = texture(view, UV).rgb * edge * glow; ALPHA = 1.; }
