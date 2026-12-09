extends Area2D

# Each Button Can be connected to multiple triggers
@export var activate_triggers: Array[Button_Interactable]

# When Colliding with Button Remove activate all triggers
# If we want button pushed animation add it here
func _on_body_entered(body: Node2D) -> void:
	for i in activate_triggers:
		i._buttonPressed()
	$CollisionShape2D.set_deferred("disabled", true)
