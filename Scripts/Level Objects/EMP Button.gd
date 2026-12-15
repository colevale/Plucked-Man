extends Node2D

var colList : ColliderList

var speed : float = 1
var t : float
var buttonHit : bool = false
var hasDisabled : bool = true

var maxTime : float = 25
var maxRadius : float = 0.46

var pulseSprite : Sprite2D

@onready var soundPress : AudioRand = $"Sound Press"
@onready var soundScramble : AudioRand = $"Sound Scramble"

func _ready() -> void:
	colList = $"Field Hitbox"
	
	pulseSprite = $"Pulse"
	pulseSprite.material.set_shader_parameter("T", 0)
	pulseSprite.material.set_shader_parameter("Alpha_Radius", 0)
	
func _process(delta: float) -> void:
	if !buttonHit :
		return
	
	t += delta * speed
	if sin(t) < 0 :
		t = 0
		buttonHit = false
		
	if sin(t) > 0.75 && !hasDisabled :
		hasDisabled = true
		for i in colList.objs :
			i._enableRay(false)
		
		if colList.objs.size() > 0 :
			soundScramble.playRand()
	
	pulseSprite.material.set_shader_parameter("T", sqrt(t) * maxTime)
	pulseSprite.material.set_shader_parameter("Alpha_Radius", sin(t) * maxRadius)
	

func _on_body_entered(body: Node2D) -> void:
	if (!body.is_in_group("Player") && !body.is_in_group("Minion")) || buttonHit:
		return
	
	buttonHit = true
	hasDisabled = false
	t = 0
	
	soundPress.playRand()
