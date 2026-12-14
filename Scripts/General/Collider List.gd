class_name ColliderList
extends Node


var objs : Array[Node2D]


func _on_body_entered(body: Node2D) -> void:
	#print(name + ", " + body.name + " entered")
	if body.is_in_group("EMP") :
		
		objs.append(body)


func _on_body_exited(body: Node2D) -> void:
	#print(name + ", " + body.name + " exited")
	objs.erase(body)
