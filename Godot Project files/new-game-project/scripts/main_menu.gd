extends Control

@onready var play = $Play
@onready var quit = $Quit
@onready var background = $Background
@onready var controls = $Controls

func _ready():
	play.pressed.connect(start_game)
	quit.pressed.connect(quit_game)
	controls.pressed.connect(control_menu)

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

	play.position = Vector2(30, 90)
	quit.position = Vector2(160, 90)
	controls.position = Vector2(95, 124)


func start_game():
	get_tree().change_scene_to_file("res://scenes/level_1.tscn")


func quit_game():
	get_tree().quit()

func control_menu():
	get_tree().change_scene_to_file("res://scenes/control_menu.tscn")
