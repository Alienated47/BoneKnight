extends CharacterBody2D

@export var speed = 100
var endPosition
var startPosition

func _ready():
	startPosition = position 
	endPosition = position + Vector2(2 * 32, 0)

func updateVelocity():
	var moveDirection = endPosition - position
	velocity = moveDirection.normalized()*speed

func _physics_process(delta: float):
	updateVelocity()
	move_and_slide()
