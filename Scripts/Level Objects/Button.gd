extends Area2D

# Each Button Can be connected to multiple triggers
@export var activate_triggers: Array[Button_Interactable]

@export var off_and_on: bool = false

@onready var soundPress : AudioRand = $"Sound Press"

# When Colliding with Button Remove activate all triggers
# If we want button pushed animation add it here
func _on_body_entered(body: Node2D) -> void:
	for i in activate_triggers:
		i._buttonPressed()
		
	if off_and_on == false:
		$CollisionShape2D.set_deferred("disabled", true)
		
	soundPress.playRand()


func _on_body_exited(body: Node2D) -> void:
	if off_and_on == false:
		return
		
	for i in activate_triggers:
		i._buttonReleased()
