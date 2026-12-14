extends Button_Interactable

@onready var barrier: TileMapLayer = $"."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	barrier.collision_enabled = true
	barrier.visible = true

func _buttonPressed():
	barrier.collision_enabled = false
	barrier.visible = false
	
func _buttonReleased():
	barrier.collision_enabled = true
	barrier.visible = true
