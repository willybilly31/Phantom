extends Control

@onready var back = $Back
@onready var background = $Background

func _ready():
	back.pressed.connect(back_menu)

	get_viewport().size_changed.connect(update_menu)
	update_menu()


func update_menu():
	var screen = get_viewport_rect().size
	var factor = min(screen.x / 320.0, screen.y / 180.0)

	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)

	size = Vector2(320, 180)
	scale = Vector2(factor, factor)
	position = (screen - size * factor) / 2

	background.position = Vector2.ZERO
	background.size = Vector2(320, 180)

	back.position = Vector2(95, 130)


func back_menu():
	get_tree().change_scene_to_file("res://scenes/title_screen.tscn")
