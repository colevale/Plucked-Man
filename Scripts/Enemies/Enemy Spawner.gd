extends Marker2D

@export var object_to_spawn: PackedScene
@export var camera: Node2D

var spawned_obj: Node2D = null

var spawnerRoom: TileMapLayer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	spawnerRoom = self.get_parent().get_parent()
	spawn_object()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if spawned_obj == null:
		var checkRoom = camera.getRoom()
		if spawnerRoom != checkRoom:
			spawn_object()

func spawn_object() -> void:
	if object_to_spawn == null:
		return
		
	if spawned_obj != null:
		return
	
	spawned_obj = object_to_spawn.instantiate()
	add_child(spawned_obj)
