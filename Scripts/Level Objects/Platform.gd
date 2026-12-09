extends Button_Interactable

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var button_activated: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if button_activated:
		sprite_2d.visible = false
		collision_shape_2d.set_deferred("disabled", true)
		
func _buttonPressed():
	if button_activated:
		sprite_2d.visible = true
		collision_shape_2d.set_deferred("disabled", false)
