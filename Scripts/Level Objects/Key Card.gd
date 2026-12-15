extends Area2D

@export var activate_triggers: Array[Button_Interactable]

func _on_body_entered(body: Node2D) -> void:
	for i in activate_triggers:
		i._buttonPressed()
	queue_free()
