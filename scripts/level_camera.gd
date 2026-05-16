extends Camera2D


@export var speed: float = 2000.0
@export var locked: bool = true

func _process(delta):
	if locked:
		return

	var dir := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	)
	
	if Input.is_action_just_pressed("equals"):
		_set_zoom(zoom.x - zoom_step)

	# zoom out
	if Input.is_action_just_pressed("minus"):
		_set_zoom(zoom.x + zoom_step)

	if dir != Vector2.ZERO:
		position += dir.normalized() * speed * delta

@export var zoom_step: float = 0.1
@export var min_zoom: float = 0.005
@export var max_zoom: float = 1000

func _set_zoom(value: float):
	value = clamp(value, min_zoom, max_zoom)
	zoom = Vector2(value, value)
