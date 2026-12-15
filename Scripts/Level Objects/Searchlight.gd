extends Node

var light : Sprite2D
var eyeSprite : Sprite2D
var ray : RayCast2D

@export var cooldownMax : float = 5
var cooldownCur : float

var idleColor : Color = Color.GREEN
var spotColor : Color = Color.RED
var offColor : Color = Color.CYAN

@export var rayDest : SpiderBoss
var explosion : Explosion

@onready var soundSpot : AudioRand = $"Sound Spot"
var prevColliding : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	light = $"Light/Searchlight"
	eyeSprite = $Eye
	ray = $Light/RayCast2D
	explosion = $Explosion


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if cooldownCur > 0 :
		cooldownCur -= delta
		var t : float = sqrt(cooldownCur/cooldownMax)
		var tempColor : Color = idleColor * (1 - t) + offColor*t
		light.material.set_shader_parameter("Color", tempColor)
		eyeSprite.self_modulate = tempColor
		
		if cooldownCur < 0 :
			_enableRay(true)
		else :
			return
	
	if ray.is_colliding() && ray.get_collider().is_in_group("Player") :
		light.material.set_shader_parameter("Color", spotColor)
		eyeSprite.self_modulate = spotColor
		if rayDest != null :
			rayDest._onRayEnter(ray.get_collider())
		else :
			print("Searchlight with no destination node: " + name)
<<<<<<< HEAD
			
		if !prevColliding :
			prevColliding = true
			soundSpot.playRand()
	else :
		light.material.set_shader_parameter("Color", idleColor)
		eyeSprite.self_modulate = idleColor
		prevColliding = false
=======
	else :
		light.material.set_shader_parameter("Color", idleColor)
		eyeSprite.self_modulate = idleColor
>>>>>>> parent of 11d327c (Boss Added)
		
		
func _enableRay(isOn : bool) :
	
	if isOn :
		light.material.set_shader_parameter("Color", idleColor)
		eyeSprite.self_modulate = idleColor
	else :
		cooldownCur = cooldownMax
		light.material.set_shader_parameter("Color", offColor)
		eyeSprite.self_modulate = offColor
		explosion._play()
	
