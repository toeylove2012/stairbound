shader_type canvas_item;
// the picture on a hand card
#include "res://shaders/night.gdshaderinc"
uniform vec2 box = vec2(348.0, 430.0); varying vec2 at;
void vertex() { at = VERTEX / box; }
void fragment() { vec4 c = texture(TEXTURE, UV); COLOR = vec4(night(c.rgb, at, box.x / box.y), c.a * COLOR.a); }
