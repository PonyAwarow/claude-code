extends CharacterBody2D
class_name Unit

signal selected_changed(unit: Unit, is_selected: bool)

@export var move_speed: float = 150.0
@export var stop_distance: float = 8.0

var target_position: Vector2
var has_target := false
var is_selected := false

@onready var selection_ring: Line2D = $SelectionRing

func _ready() -> void:
	target_position = global_position
	_update_visual_state()
	add_to_group("units")

func _physics_process(_delta: float) -> void:
	if not has_target:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	var to_target := target_position - global_position
	if to_target.length() <= stop_distance:
		has_target = false
		velocity = Vector2.ZERO
	else:
		velocity = to_target.normalized() * move_speed
	move_and_slide()

func issue_move_command(world_position: Vector2) -> void:
	target_position = world_position
	has_target = true

func set_selected(value: bool) -> void:
	if is_selected == value:
		return
	is_selected = value
	_update_visual_state()
	selected_changed.emit(self, is_selected)

func _update_visual_state() -> void:
	selection_ring.visible = is_selected
