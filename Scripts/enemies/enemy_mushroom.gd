extends CharacterBody2D

@export var speed = 100
@export var limit = 0.5
@onready var animated_sprite = $AnimatedSprite2D #animation handler

var endPosition
var startPosition

func _ready():
	startPosition = position 
	endPosition = position + Vector2(2 * 32, 0)

func changeDirection():
	var tempEnd = endPosition
	endPosition = startPosition
	startPosition = tempEnd
	
func updateVelocity():
	var moveDirection = endPosition - position
	if moveDirection.length() < limit:
		changeDirection()
	velocity = moveDirection.normalized()*speed
	
func updateAnimation():
	

func _physics_process(delta: float):
	updateVelocity()
	move_and_slide()
