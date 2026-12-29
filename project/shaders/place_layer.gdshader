shader_type canvas_item;
#include "res://shaders/place_layer.gdshaderinc"
void fragment() {
	COLOR = layer(texture(TEXTURE, moved(UV)), UV);
}
