extends Camera2D
class_name CameraController

@export var edge_scroll_margin := 20.0
@export var edge_scroll_speed := 550.0
@export var keyboard_scroll_speed := 450.0
@export var world_rect := Rect2(Vector2(-1000, -1000), Vector2(2000, 2000))

func _process(delta: float) -> void:
	var viewport_size := get_viewport_rect().size
	var mouse_pos := get_viewport().get_mouse_position()

	var edge_dir := Vector2.ZERO
	if mouse_pos.x <= edge_scroll_margin:
		edge_dir.x -= 1.0
	elif mouse_pos.x >= viewport_size.x - edge_scroll_margin:
		edge_dir.x += 1.0

	if mouse_pos.y <= edge_scroll_margin:
		edge_dir.y -= 1.0
	elif mouse_pos.y >= viewport_size.y - edge_scroll_margin:
		edge_dir.y += 1.0

	var keyboard_dir := Vector2(
		Input.get_action_strength("camera_right") - Input.get_action_strength("camera_left"),
		Input.get_action_strength("camera_down") - Input.get_action_strength("camera_up")
	)

	if edge_dir.length() > 1.0:
		edge_dir = edge_dir.normalized()
	if keyboard_dir.length() > 1.0:
		keyboard_dir = keyboard_dir.normalized()

	var move_delta := edge_dir * edge_scroll_speed + keyboard_dir * keyboard_scroll_speed
	global_position += move_delta * delta
	global_position = global_position.clamp(world_rect.position, world_rect.end)
