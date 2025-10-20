@tool
class_name GameOfLifeNode extends Control

## Node which holds the Game of Life shader
@export var target_node: Node
## SubViewports used in rendering
@export var viewports: Array[SubViewport]

@onready var shader_material: ShaderMaterial = target_node.material as ShaderMaterial;

func _ready() -> void:
	if Engine.is_editor_hint():
		return

	# See https://oklch.com/
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	var hue: float = random.randi_range(0, 255) / 255.0
	var alive_color: Color = Color.from_ok_hsl(hue, 1.0, 0.7)
	var dead_color: Color = Color.from_ok_hsl(hue, 1.0, 0.3)

	print(alive_color.r, ", ", alive_color.g, ", ", alive_color.b)
	print(dead_color.r, ", ", dead_color.g, ", ", dead_color.b)

	# var a: Vector4 = Vector4(alive_color.r, alive_color.g, alive_color.b, 1.0)
	# var b: Vector4 = Vector4(dead_color.r, dead_color.g, dead_color.b, 1.0)

	# print((a - a).dot(a - a))

	shader_material.set_shader_parameter("alive_color", alive_color)	
	shader_material.set_shader_parameter("dead_color", dead_color)	


func _process(_delta) -> void:
	# Auto sets viewport resolutions to match settings
	if Engine.is_editor_hint():
		for viewport: SubViewport in viewports:
			viewport.size = Vector2i(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
	# Sets current fame in shader
	else:
		shader_material.set_shader_parameter("current_frame", Engine.get_frames_drawn())	
	
func _input(event) -> void:
	if Engine.is_editor_hint():
		return

	# Set mouse position in shader
	if event is InputEventMouseMotion:
		var render_scale: float = ProjectSettings.get_setting("display/window/stretch/scale")
		shader_material.set_shader_parameter("mouse_position", (event.position / get_viewport().get_visible_rect().size) / render_scale)
	
	# Sets mouse down bool in shader
	elif event is InputEventMouseButton:
		shader_material.set_shader_parameter("mouse_down", event.is_pressed())
