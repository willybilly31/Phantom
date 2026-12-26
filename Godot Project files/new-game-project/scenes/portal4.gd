extends Area2D

func _ready():
	monitoring = true
	collision_mask = 0xFFFFFFFF
	body_entered.connect(_on_body_entered)
	print("Portal ready")

func _on_body_entered(body):
	print("Portal detected: ", body.name)

	if body is CharacterBody2D:
		print("Loading End Screen")
		change_level.call_deferred()

func change_level():
	var error = get_tree().change_scene_to_file("res://scenes/end_screen.tscn")

	if error != OK:
		print("Failed to load level: ", error)
