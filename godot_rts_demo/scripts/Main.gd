extends Node2D

signal move_command_issued(units: Array[Unit], destination: Vector2)

@export var selection_drag_threshold := 8.0
@export var command_spread_radius := 24.0

var selected_units: Array[Unit] = []
var is_drag_selecting := false

@onready var camera: CameraController = $Camera2D
@onready var units_root: Node2D = $Units
@onready var selection_box: SelectionBox = $UI/SelectionBox

func _ready() -> void:
	for unit in get_tree().get_nodes_in_group("units"):
		if unit is Unit:
			unit.selected_changed.connect(_on_unit_selected_changed)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			is_drag_selecting = true
			selection_box.begin_selection(event.position)
		else:
			if is_drag_selecting:
				_finish_selection(event.position)
	elif event is InputEventMouseMotion and is_drag_selecting:
		selection_box.update_selection(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		_issue_group_move(get_global_mouse_position())

func _finish_selection(mouse_pos: Vector2) -> void:
	selection_box.update_selection(mouse_pos)
	var rect := selection_box.get_selection_rect()
	selection_box.end_selection()
	is_drag_selecting = false

	if rect.size.length() < selection_drag_threshold:
		_single_pick(mouse_pos)
	else:
		_box_pick(rect)

func _single_pick(screen_pos: Vector2) -> void:
	clear_selection()
	for unit in _all_units():
		var unit_screen_pos := camera.unproject_position(unit.global_position)
		if unit_screen_pos.distance_to(screen_pos) <= 20.0:
			unit.set_selected(true)
			selected_units.append(unit)
			break

func _box_pick(screen_rect: Rect2) -> void:
	clear_selection()
	for unit in _all_units():
		var unit_screen_pos := camera.unproject_position(unit.global_position)
		if screen_rect.has_point(unit_screen_pos):
			unit.set_selected(true)
			selected_units.append(unit)

func _issue_group_move(destination: Vector2) -> void:
	if selected_units.is_empty():
		return

	var count := selected_units.size()
	for i in count:
		var angle := TAU * (float(i) / max(count, 1))
		var offset := Vector2.RIGHT.rotated(angle) * command_spread_radius
		selected_units[i].issue_move_command(destination + offset)

	move_command_issued.emit(selected_units, destination)

func clear_selection() -> void:
	for unit in selected_units:
		unit.set_selected(false)
	selected_units.clear()

func _all_units() -> Array[Unit]:
	var out: Array[Unit] = []
	for child in units_root.get_children():
		if child is Unit:
			out.append(child)
	return out

func _on_unit_selected_changed(_unit: Unit, _is_selected: bool) -> void:
	# 预留：可在这里更新UI，例如已选中单位数量。
	pass
