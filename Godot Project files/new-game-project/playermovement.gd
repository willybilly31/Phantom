extends CharacterBody2D

@export var speed = 120.0
@export var jump_force = 150.0
@export var gravity = 400.0
@export var acceleration = 900.0
@export var friction = 1000.0

@export var dash_speed = 400.0
@export var dash_duration = 0.16
@export var vertical_dash_duration = 0.10
@export var dash_cooldown = 1.0
@export var has_dash = true


@onready var sprite = $AnimatedSprite2D
@onready var hitbox = $CollisionShape2D
@onready var progress_bar = $CanvasLayer/ProgressBar
@onready var dash_bar = $CanvasLayer/DashBar

var tokens_collected = 0
var facing = 1
var is_dashing = false
var dash_direction = Vector2.RIGHT
var dash_timer = 0.0
var current_dash_duration = 0.0
var cooldown_timer = 0.0

var spawn_position: Vector2
var safe_position: Vector2
var original_layer: int
var original_mask: int
var w_held = false


func _ready():
	spawn_position = global_position

	# Enable normal and anti-dash wall collisions
	set_collision_mask_value(1, true)
	set_collision_mask_value(2, true)

	original_layer = collision_layer
	original_mask = collision_mask

	# Fix UI positioning
	$CanvasLayer.follow_viewport_enabled = false
	$CanvasLayer.offset = Vector2.ZERO
	$CanvasLayer.scale = Vector2.ONE
	$CanvasLayer.rotation = 0.0

	# Token progress bar
	progress_bar.centered = false
	progress_bar.position = Vector2(8, 8)
	progress_bar.visible = true
	progress_bar.stop()
	progress_bar.frame = 0

	# Dash recharge bar
	dash_bar.centered = false
	dash_bar.position = Vector2(8, 28)
	dash_bar.animation = "Recharge"
	dash_bar.stop()

	update_dash_bar()


func _physics_process(delta):
	cooldown_timer = maxf(cooldown_timer - delta, 0.0)

	# Dash movement
	if is_dashing:
		var step = minf(delta, dash_timer)

		var collision = move_and_collide(
			dash_direction * dash_speed * step
		)

		dash_timer -= step

		# Remember last safe position
		if not inside_wall():
			safe_position = global_position

		# Stop when hitting an anti-dash wall
		if collision or dash_timer <= 0:
			end_dash()

		update_dash_bar()
		return

	# Update recharge bar
	update_dash_bar()

	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta

		# Jump
	if Input.is_action_just_pressed("ui_accept") and is_on_floor() or Input.is_key_pressed(KEY_W) and is_on_floor() and not w_held:
		velocity.y = -jump_force

	w_held = Input.is_key_pressed(KEY_W)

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
	safe_position = global_position
	velocity = Vector2.ZERO

	# Upward dash
	if (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE)) and is_on_floor():
		dash_direction = Vector2.UP
		current_dash_duration = vertical_dash_duration

	# Downward dash
	elif (Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_CTRL)) and is_on_floor():
		dash_direction = Vector2.DOWN
		current_dash_duration = vertical_dash_duration

	# Horizontal dash
	else:
		dash_direction = Vector2(facing, 0)
		current_dash_duration = dash_duration

	dash_timer = current_dash_duration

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


func update_dash_bar():
	var last_frame = dash_bar.sprite_frames.get_frame_count("Recharge") - 1
	var charge = 1.0

	# Hide bar if dash is disabled
	dash_bar.visible = has_dash

	# Drain during dash
	if is_dashing and dash_duration > 0:
		charge = dash_timer / dash_duration

	# Refill during cooldown
	elif cooldown_timer > 0 and dash_cooldown > 0:
		charge = 1.0 - (cooldown_timer / dash_cooldown)

	charge = clampf(charge, 0.0, 1.0)

	# Show full bar when ready
	if not is_dashing and cooldown_timer <= 0:
		dash_bar.frame = last_frame
	else:
		dash_bar.frame = floori(charge * last_frame)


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
	update_dash_bar()


func collect_token():
	tokens_collected = mini(tokens_collected + 1, 3)
	progress_bar.frame = tokens_collected
