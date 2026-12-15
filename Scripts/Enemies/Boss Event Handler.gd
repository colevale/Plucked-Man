extends Node2D

@onready var boss_area: Area2D = $BossArea
@onready var door_closer: Area2D = $DoorCloser

@onready var special_boss_barrier: TileMapLayer = $DoorCloser/SpecialBossBarrier

@onready var boss: Node2D = $Boss

@export var doorToOpen: Button_Interactable

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	special_boss_barrier.collision_enabled = false
	special_boss_barrier.visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func boss_defeated():
	doorToOpen._buttonPressed()
	boss_area.queue_free()
	door_closer.queue_free()

func _on_door_closer_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		special_boss_barrier.collision_enabled = true
		special_boss_barrier.visible = true


func _on_boss_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		special_boss_barrier.collision_enabled = false
		special_boss_barrier.visible = false
