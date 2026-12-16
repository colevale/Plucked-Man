extends Area2D

@export var activate_triggers: Array[Button_Interactable]
@export var keycardNum: int = 0
@onready var pickupSound : AudioRand = $"Pickup Sound"

func _ready() -> void:
	$AnimatedSprite2D.frame = keycardNum

func _on_body_entered(body: Node2D) -> void:
	for i in activate_triggers:
		i._buttonPressed()
	
	modulate.a = 0
	pickupSound.playRand()
	await get_tree().create_timer(0.5).timeout
	queue_free()
