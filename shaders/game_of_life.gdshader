// Main Game of Life shader
shader_type canvas_item;

group_uniforms Config;
uniform sampler2D cache_texture;
uniform float initial_chance_of_life = 0.5;
uniform float chance_of_life_mouse = 0.2;
uniform float mouse_size = 0.05;

group_uniforms SetThroughCode;
uniform int current_frame;
uniform vec2 mouse_position;
uniform bool mouse_down;
uniform vec4 alive_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform vec4 dead_color = vec4(0.0, 0.0, 0.0, 1.0);

float random (vec2 uv)
{
    return fract(sin(dot(uv.xy,
        vec2(12.9898,78.233))) * 43758.5453123);
}

int get_num_alive_surrounding(vec2 uv, vec2 screen_pixel_size)
{
	int count = 0;

	for (int y = -1; y <= 1; y++)
	{
		for (int x = -1; x <= 1; x++)
		{
			// Don't sample self
			if (x == 0 && y == 0)
				continue;

			vec2 offset_uv = uv + screen_pixel_size * vec2(float(x), float(y));

			// Ignore out of bounds coordinates
			if (offset_uv.x < 0.0 || offset_uv.x >= 1.0 || offset_uv.y < 0.0 || offset_uv.y >= 1.0)
				continue;

			// If sampled pixel is alive, increment
			const float EPSILON = 1.0 / 255.0;
			vec4 sample = texture(cache_texture, offset_uv);

			// Squared distance check
			if (dot(sample.rgb - alive_color.rgb, sample.rgb - alive_color.rgb) <= EPSILON * EPSILON)
				count++;
		}
	}

	return count;
}

void fragment() {
	if (current_frame == 0)
	{
		COLOR = random(UV) > initial_chance_of_life ? dead_color : alive_color;
	}
	else
	{
		vec4 cached_pixel = texture(cache_texture, UV);
		int num_surrounding = get_num_alive_surrounding(UV, SCREEN_PIXEL_SIZE);

		/*
	    1. Any live cell with fewer than two live neighbours dies, as if by underpopulation.
	    2. Any live cell with two or three live neighbours lives on to the next generation.
	    3. Any live cell with more than three live neighbours dies, as if by overpopulation.
	    4. Any dead cell with exactly three live neighbours becomes a live cell, as if by reproduction.
		*/

		//a:2 - b:3 default
		//a:2 - b:4 neat
		//a:3 - b:4 unstable
		int a = 2;
		int b = 3;
		int c = 3;
		int d = 3;

		bool stable = a <= num_surrounding && num_surrounding <= b;
		bool born = c <= num_surrounding && num_surrounding <= d;

		if (born)
			COLOR = alive_color;
		else if (stable)
			COLOR = cached_pixel;
		else
			COLOR = dead_color;
	}

	// Mouse input handling
	if (mouse_down)
	{
		float ratio = SCREEN_PIXEL_SIZE.x / SCREEN_PIXEL_SIZE.y;
		vec2 scaled_uv = UV;
		scaled_uv.y *= ratio;
		vec2 scaled_mouse_position = mouse_position;
		scaled_mouse_position.y *= ratio;
		float mouse_distance = distance(scaled_uv, scaled_mouse_position);

		// Draw if in range
		if (mouse_distance <= mouse_size)
		{
			// The closer we are to the center, the more likely live will spawn, causing it to feather out.
			float t_distance = mouse_distance / mouse_size;
			bool create_life = random(vec2(UV.x * TIME, UV.y * TIME)) < chance_of_life_mouse * (1.0 - t_distance);
			if (create_life)
				COLOR = alive_color;
		}
	}
}