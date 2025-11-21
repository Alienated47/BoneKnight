extends CharacterBody2D
class_name PlayerController

@export var run_speed = 300.0
@export_range(0, 1) var deceleration = 0.1
@export_range(0, 1) var acceleration = 0.1

@export var jump_force = -400.0
@export_range(0, 1) var decelerate_on_jump_release = 0.5

@export var slide_speed = 1000.0
@export var slide_max_distance = 100.0
@export var slide_curve : Curve
@export var slide_cooldown = 0.5

@onready var animated_sprite = $AnimatedSprite2D #animation handler

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var is_sliding = false
var slide_start_position = 0
var slide_direction = 0
var slide_timer = 0

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and (is_on_floor() or is_on_wall()):
		velocity.y = jump_force
	if Input.is_action_just_released("jump") and velocity.y <0:
		velocity.y *=decelerate_on_jump_release
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * run_speed, run_speed * acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, run_speed * deceleration)
		
	#SLIDE ACTIVATION
	if Input.is_action_just_pressed("slide") and direction and not is_sliding and slide_timer <= 0 :
		is_sliding = true
		slide_start_position = position.x
		slide_direction = direction
		slide_timer = slide_cooldown
	
	#slide perform
	if is_sliding:
		var current_distance = abs(position.x - slide_start_position)
		if current_distance >= slide_max_distance or is_on_wall():
			is_sliding = false
		else:
			velocity.x = slide_direction * slide_speed * slide_curve.sample(current_distance  / slide_max_distance)
			velocity.y = 0
	# dash timer
	if slide_timer > 0 :
		slide_timer -= delta

	move_and_slide()
	handle_movement_animation(direction)

#animation handler
func handle_movement_animation(dir):
	if is_on_floor():
		if !velocity:
			animated_sprite.play("idle")
		if velocity:
			animated_sprite.play("run")
			flip_sprite(dir)
		if is_sliding:
			animated_sprite.play("slide")
			flip_sprite(dir)
	elif !is_on_floor():
		if Input.is_action_just_pressed("jump"):
			animated_sprite.play("jump-full")
			flip_sprite(dir)
			if is_on_wall():
				animated_sprite.play("wall climb - jump")
				flip_sprite(dir)
	
# TOGGLE FLIP
func flip_sprite(dir):
	if dir == 1:
		animated_sprite.flip_h = false
	if dir == -1:
		animated_sprite.flip_h = true
	
