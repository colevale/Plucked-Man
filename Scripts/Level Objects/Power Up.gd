extends Area2D

enum Type { JUMP, PLUCKMAN_AMOUNT, LEVERS}

@export var sprite: int
@export var whichPowerup: Type
@export var amount: int

func _ready() -> void:
	$AnimatedSprite2D.frame = sprite

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		print("grabbed powerup")
		if whichPowerup == Type.JUMP:
			changeJump()
		elif whichPowerup == Type.PLUCKMAN_AMOUNT:
			changeAmount()
		elif whichPowerup == Type.LEVERS:
			changeLeverControl()
		queue_free()

func changeJump():
	PlayerPowerupVariables.max_jumps = amount
	print("jump changed")
	
func changeAmount():
	PlayerPowerupVariables.pluckmanAmount = amount
	
func changeLeverControl():
	PlayerPowerupVariables.pluckmanLeverInteraction = true
