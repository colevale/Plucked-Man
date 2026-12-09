extends Button_Interactable

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") or body.is_in_group("Minion"):
		body.queue_free()
