extends Area2D

func _ready():
	monitoring = true
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	print("Water detected: ", body.name)

	if body.has_method("die"):
		body.call_deferred("die")
