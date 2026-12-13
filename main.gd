extends Node2D
var guage_level = 1
var shake_strength = 0.0
var is_game_over = false
var eye_scene = preload("res://eye.tscn")
@export var guage_textures: Array[Texture2D]
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if not is_game_over:
		$Label.text = str(snapped($survival.time_left, 0.1))
	$Camera2D.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))




func _on_guage_button_pressed() -> void:
	if is_game_over:
		return
	guage_level += 1
	if guage_level > 11:
		guage_level = 1
	$guage_button.texture_normal = guage_textures[guage_level-1]
	if guage_level == 11:
		shake_strength = 25.0
	else :
		shake_strength = guage_level * 1.5
	$spawn_time.wait_time = max(0.4, 2.2 - (guage_level * 0.16))
	
	if guage_level == 11:
		shake_strength = 25.0
	else:
		shake_strength = guage_level * 1.5
	$fight_music.pitch_scale = 1.0 + ((guage_level - 1) * 0.05)
	
	if guage_level == 11:
		shake_strength = 25.0
		$guage_break.play()
	else:
		shake_strength = guage_level * 1.5
		$guage_turn.play()


func _on_spawn_time_timeout() -> void:
	if is_game_over:
		return
	var new_eye = eye_scene.instantiate()
	new_eye.position = Vector2(randf_range(-600, 600), randf_range(-300, 300))
	new_eye.get_node("Timer").wait_time = max(1.0, 4.0 - (guage_level * 0.25))
	new_eye.killed_player.connect(_on_player_died)
	$eyes.add_child(new_eye)
	
	if $eyes.get_child_count() >= 4:
		_on_player_died()

func _on_survival_timeout() -> void:
	if is_game_over:
		return
	is_game_over = true
	$spawn_time.stop()
	$fight_music.stop()
	shake_strength = 0.0
	$Label.text = "YOU SHOULD LEAVE NOW"
	
	# Give the player 2 seconds to read the message
	await get_tree().create_timer(2.0).timeout
	
	# Fade to black and return to the main menu
	var tween = create_tween()
	tween.tween_property($FadeRect, "modulate:a", 1.0, 1.5)
	await tween.finished
	
	get_tree().change_scene_to_file("res://main_menu.tscn")
	
	
func _on_player_died():
	is_game_over = true
	$glassBreaking.visible = true
	$glass_break.play()
	$spawn_time.stop()
	$survival.stop()
	shake_strength = 30.0
	await get_tree().create_timer(1.0).timeout
	$fight_music.stop()
	
	var tween = create_tween()
	tween.tween_property($FadeRect, "modulate:a", 1.0, 1.5)
	await tween.finished
	get_tree().change_scene_to_file("res://main_menu.tscn")
