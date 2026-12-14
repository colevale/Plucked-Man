class_name BossPlatform
extends Node2D

@export var onPos : Vector2
@export var offPos : Vector2

var t : float

var isOn : bool = false
var speed : float = 0.25

@export var onPhases : Array[bool] = [false, false, false, false, false]

@export var whichWall : Vector2
@export var swapXOnFail : bool = false
@export var doubleXOnFinal : bool = false

var col : CollisionShape2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	position = offPos
	col = $Collision
	
	#col.disabled = !isOn


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var dir : float = 1 if isOn else -1
	
	t += delta * speed * dir
	if t < 0 :
		t = 0
	elif t > 1 :
		t = 1
		
	var sinT = sin(t*PI - PI/2)/2 + 0.5
	
	
	position = sinT * onPos + (1-sinT) * offPos
	

func _updatePhase(newPhase : int, bossWall : Vector2) : 
	isOn = onPhases[newPhase]
	print(isOn)
	col.set_deferred("disabled", !isOn)
	
	if !isOn : 
		return
	if whichWall.dot(bossWall) > 0.5 && !swapXOnFail:
		isOn = false
	elif whichWall.dot(bossWall) > 0.5 :
		onPos.x *= -1
		offPos.x *= -1
		swapXOnFail = false
	
	if doubleXOnFinal && newPhase == onPhases.size() - 2 :
		offPos = position
		onPos.x /= 2
		t = 0
	
	
