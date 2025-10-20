// Merely copies the Game of Life canvas to present a buffer to work with the Game of Life shader

shader_type canvas_item;

uniform sampler2D original;

void fragment() 
{
	COLOR = texture(original, UV);
}
