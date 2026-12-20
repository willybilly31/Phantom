extends Control

@onready var play = $Play
@onready var quit = $Quit

func _ready():
	play.pressed.connect(start_game)
	quit.pressed.connect(quit_game)

func start_game():
	get_tree().change_scene_to_file("res://node_2d.tscn")

func quit_game():
	get_tree().quit()
