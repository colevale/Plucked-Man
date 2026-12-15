extends Node2D

@onready var door_handler: Area2D = $DoorHandler
@onready var boss_area: Area2D = $BossArea

@onready var boss_door: TileMapLayer = $DoorHandler/BossDoor

@export var doorToOpen: Button_Interactable

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	boss_door.collision_enabled = false
	boss_door.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func boss_defeated():
	doorToOpen._buttonPressed()
	boss_area.queue_free()
	door_handler.queue_free()


func _on_boss_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		boss_door.collision_enabled = false
		boss_door.visible = false

func _on_door_handler_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		boss_door.collision_enabled = true
		boss_door.visible = true
		
