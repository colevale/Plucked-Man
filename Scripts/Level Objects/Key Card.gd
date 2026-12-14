extends Area2D

@export var barrier: TileMapLayer

func _on_body_entered(body: Node2D) -> void:
	barrier.buttonPressed()
	$CollisionShape2D.set_deferred("disabled", true)
	queue_free()
