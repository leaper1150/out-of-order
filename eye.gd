extends Area2D
signal killed_player
var is_hit = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and not is_hit:
		is_hit = true
		$Timer.stop()
		$AnimatedSprite2D.play("hit")

func _on_timer_timeout() -> void:
	if not is_hit:
		killed_player.emit()

func _on_animated_sprite_2d_animation_finished() -> void:
	if is_hit:
		queue_free()
