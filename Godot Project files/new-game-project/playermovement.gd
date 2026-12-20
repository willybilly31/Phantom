extends CharacterBody2D

@export var speed = 120.0
@export var jump_force = 150.0
@export var gravity = 400.0
@export var acceleration = 900.0
@export var friction = 1000.0

@export var dash_speed = 400.0
@export var dash_duration = 0.16
@export var dash_cooldown = 1.0
@export var has_dash = true

@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $CollisionShape2D

var facing = 1
var is_dashing = false
var dash_timer = 0.0
var cooldown_timer = 0.0

var spawn_position: Vector2
var safe_position: Vector2
var original_layer: int
var original_mask: int


func _ready():
	spawn_position = global_position

	# Enable normal and anti-dash wall collisions
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, true)

	original_layer = collision_layer
	original_mask = collision_mask


func _physics_process(delta):
	cooldown_timer = maxf(cooldown_timer - delta, 0.0)

	# Dash movement
	if is_dashing:
		var step = minf(delta, dash_timer)

		var collision = move_and_collide(
			Vector2(facing * dash_speed * step, 0)
		)

		dash_timer -= step

		# Remember last safe position
		if not inside_wall():
			safe_position = global_position

		# Stop when hitting an anti-dash wall
		if collision or dash_timer <= 0:
			end_dash()

		return

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

	# Space jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = -jump_force

	# W jump
	if Input.is_key_pressed(KEY_W) and is_on_floor():
		velocity.y = -jump_force

	var direction = 0

	# Movement
	if Input.is_key_pressed(KEY_A):
		direction -= 1

	if Input.is_key_pressed(KEY_D):
		direction += 1

	# Animations
	if direction < 0:
		facing = -1
		sprite.play("Left")

	elif direction > 0:
		facing = 1
		sprite.play("Right")

	else:
		sprite.play("Idle")

	# Dash
	if Input.is_action_just_pressed("dash"):
		if has_dash and cooldown_timer <= 0:
			start_dash()
			return

	# Acceleration and friction
	if direction != 0:
		velocity.x = move_toward(
			velocity.x,
			direction * speed,
			acceleration * delta
		)
	else:
		velocity.x = move_toward(
			velocity.x,
			0,
			friction * delta
		)

	move_and_slide()


func start_dash():
	is_dashing = true
	dash_timer = dash_duration
	safe_position = global_position
	velocity = Vector2.ZERO

	# Only collide with anti-dash walls
	collision_layer = 0
	collision_mask = 2

	# Ghost transparency effect
	sprite.modulate.a = 0.4

	sprite.play("Right" if facing == 1 else "Left")


func end_dash():
	global_position = safe_position
	is_dashing = false
	cooldown_timer = dash_cooldown

	# Restore normal collisions
	collision_layer = original_layer
	collision_mask = original_mask

	# Restore visibility
	sprite.modulate.a = 1.0


func inside_wall():
	var query = PhysicsShapeQueryParameters2D.new()

	query.shape = hitbox.shape
	query.transform = hitbox.global_transform
	query.collision_mask = original_mask
	query.exclude = [get_rid()]

	var space = get_world_2d().direct_space_state

	return not space.intersect_shape(query, 1).is_empty()


func die():
	if is_dashing:
		return

	velocity = Vector2.ZERO
	global_position = spawn_position
	cooldown_timer = 0.0
	facing = 1

	sprite.play("Idle")
