extends CharacterBody2D
class_name PlayerController

#MOVEMENT VAR SETUP
@export var run_speed = 300.0
@export_range(0, 1) var deceleration = 0.2
@export_range(0, 1) var acceleration = 0.2

@export var jump_force = -400.0
@export_range(0, 1) var decelerate_on_jump_release = 0.5

@export var slide_speed = 1000.0
@export var slide_max_distance = 250.0
@export var slide_curve : Curve
@export var slide_cooldown = 0.5

@onready var animated_sprite = $AnimatedSprite2D #animation handler

var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var is_sliding = false
var slide_start_position = 0
var slide_direction = 0
var slide_timer = 0

#COMBAT VAR SETUP
@onready var attack_area = $AttackArea
@onready var attack_collision = $AttackArea/CollisionShape2D
var attack_default_offset = Vector2.ZERO
var attack_default_scale = Vector2.ONE
var facing = 1 # 1 = right, -1 = left
var attacking = false
var heavy_attacking = false

#HITBOX
func _ready():
	attack_default_offset = attack_area.position
	attack_default_scale = attack_area.scale  
	attack_area.monitoring = false
	attack_area.monitorable = false
	attack_collision.disabled = true

#MOVEMENT FUNCTION
func _physics_process(delta: float) -> void:
	var input_dir := Input.get_axis("move_left", "move_right")
	if input_dir != 0:
		facing = input_dir
	flip_sprite(facing)

	if attacking or heavy_attacking:
		velocity.x = 0
		move_and_slide()
		return
		
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and (is_on_floor() or is_on_wall()):
		velocity.y = jump_force
	if Input.is_action_just_released("jump") and velocity.y < 0:
		velocity.y *= decelerate_on_jump_release

	# Get the input direction and handle the movement/deceleration.
	var direction := Input.get_axis("move_left", "move_right")
	if direction:
		velocity.x = move_toward(velocity.x, direction * run_speed, run_speed * acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, run_speed * deceleration)

	#SLIDE ACTIVATION
	if Input.is_action_just_pressed("slide") and direction and not is_sliding and slide_timer <= 0:
		is_sliding = true
		slide_start_position = position.x
		slide_direction = direction
		slide_timer = slide_cooldown

	#SLIDE PERFORM
	if is_sliding:
		var current_distance = abs(position.x - slide_start_position)
		if current_distance >= slide_max_distance or is_on_wall():
			is_sliding = false
		else:
			velocity.x = slide_direction * slide_speed * slide_curve.sample(current_distance / slide_max_distance)
			velocity.y = 0

	# dash timer
	if slide_timer > 0:
		slide_timer -= delta

	move_and_slide()
	handle_movement_animation(direction)
	handle_attack_input()  
	
#ATTACK HANDLER
func handle_attack_input():
		
	if attacking or heavy_attacking:
		return
	if not is_on_floor():
		return
	if is_sliding:
		return
	
	if Input.is_action_just_pressed("heavy_attack"):
		play_heavy_attack()
		return

	if Input.is_action_just_pressed("attack"):
		play_light_attack()

func play_light_attack():
	attacking = true
	heavy_attacking = false
	_enable_attack_hitbox()
	animated_sprite.play("attack1")
	animated_sprite.connect("animation_finished", Callable(self, "_on_attack_animation_finished"), CONNECT_ONE_SHOT)

func play_heavy_attack():
	heavy_attacking = true
	attacking = false
	_enable_attack_hitbox()
	animated_sprite.play("heavy_attack")
	animated_sprite.connect("animation_finished", Callable(self, "_on_attack_animation_finished"), CONNECT_ONE_SHOT)

func _on_attack_animation_finished():
	attacking = false
	heavy_attacking = false
	_disable_attack_hitbox()
	
# HITBOX CONTROL FUNCTIONS
func _enable_attack_hitbox():
	attack_area.monitoring = true
	attack_area.monitorable = true
	attack_collision.disabled = false

func _disable_attack_hitbox():
	attack_area.monitoring = false
	attack_area.monitorable = false
	attack_collision.disabled = true
	
#ANIMATION HANDLER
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

#TOGGLE FLIP
func flip_sprite(facing_dir):
	animated_sprite.flip_h = facing_dir < 0
	attack_area.scale.x = attack_default_scale.x * facing_dir
	attack_area.scale.y = attack_default_scale.y
