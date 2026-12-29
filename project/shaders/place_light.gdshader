shader_type canvas_item;
render_mode blend_add;               // light and fire: added to what is behind
#include "res://shaders/place_layer.gdshaderinc"
void fragment() {
	COLOR = layer(texture(TEXTURE, moved(UV)), UV);
}
