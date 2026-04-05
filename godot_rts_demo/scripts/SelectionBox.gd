extends Control
class_name SelectionBox

var drag_start := Vector2.ZERO
var drag_end := Vector2.ZERO
var active := false

func begin_selection(start: Vector2) -> void:
	drag_start = start
	drag_end = start
	active = true
	queue_redraw()

func update_selection(current: Vector2) -> void:
	drag_end = current
	queue_redraw()

func end_selection() -> void:
	active = false
	queue_redraw()

func get_selection_rect() -> Rect2:
	return Rect2(drag_start, drag_end - drag_start).abs()

func _draw() -> void:
	if not active:
		return
	var rect := get_selection_rect()
	draw_rect(rect, Color(0.2, 0.8, 1.0, 0.16), true)
	draw_rect(rect, Color(0.2, 0.8, 1.0, 0.9), false, 2.0)
