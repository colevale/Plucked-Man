class_name SpiderLeg
extends RayCast2D

var downPos : Vector2
@export var upOffset : float
@export var downOffset : float = -35

var footNode : Node2D
var legSprites : Array[Sprite2D]
var bezierGravPoint : Node2D

var t : float
var tCounter : float


const walkAnimUpDist : float = 40

var basePos : Vector2
var prevPos : Vector2


var baseSpeed : float = 2
var distanceSpeed : float = 0.1
var speedVariance : float = 0.1
@export var tOffset : float
var speed : float
var externalSpeed : float = 0
var prevExternalSpeed : float
var hasRandSpeed : bool

var downPosUpdateSpeed : float = 20

var isTouchingGround : bool = false

var groundTouchThresh : float = 0.7
#var legSegRounding : float = 512

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	footNode = $"Foot"
	for i in $"Leg Parts".get_children() :
		legSprites.append(i)
		#i.material.set_shader_parameter("Rounding", legSegRounding)
	bezierGravPoint = $"Bezier Grav Point"
		
		
	basePos = position
	prevPos = global_position
	_randomizeSpeed()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if externalSpeed == 0 && prevExternalSpeed == 0:
		return
	
	var moveDist : float = (prevPos-global_position).length()
	if externalSpeed != 0 :
		t += delta * externalSpeed * (speed+distanceSpeed*sqrt(moveDist))
	else :
		t += delta * prevExternalSpeed * (speed+distanceSpeed*sqrt(moveDist))
	
	#var sinT = sin(t*PI - PI/2)/2 + 0.5
	var sinT = sin(t - PI/2) + 0.5
	sinT *= sinT
	
	if sinT < 0.05 && !hasRandSpeed :
		hasRandSpeed = true
		_randomizeSpeed()
		
	if sinT < 0.05 && externalSpeed == 0:
		prevExternalSpeed = 0
		return
		
	isTouchingGround = sinT < groundTouchThresh && is_colliding()
	if !isTouchingGround:
		downPos = (downPos * (1-delta*downPosUpdateSpeed) + downPosUpdateSpeed * delta * get_collision_point())
		hasRandSpeed = false
	
	
	
	
	position = basePos
	var truePos : Vector2 = global_position
	#position.x = basePos.x + sin(t*PI) * walkAnimUpDist * -1
	position.x = basePos.x + sin(t) * walkAnimUpDist * -1
	
	
	footNode.global_position = (global_position) * sinT + (1-sinT) * downPos
	footNode.position.y += sinT*upOffset + (1-sinT)*downOffset
	
	
	for i in range(0, legSprites.size()) :
		var t2 : float = 1/float(legSprites.size()+1) * float(i+1)
		legSprites[i].global_position = pow(t2, 2) * truePos \
		+ 2*t2*(1-t2) * bezierGravPoint.global_position \
		+ pow(1-t2, 2) * footNode.global_position
		
		if i > 0 :
			legSprites[i].look_at(legSprites[i-1].global_position)# - legSprites[i].global_position)
		else :
			legSprites[i].look_at(footNode.global_position)
		
		legSprites[i].rotate(-PI/2)
		
		
	#material relies on the positions being set already
	#var startPos : Vector2
	#var endPos : Vector2
	#var distance : float
	#var winSize : Vector2 = Vector2(get_window().size)
	#for i in range(0, legSprites.size()) :
		#if i==0 :
			#startPos = get_screen_transform().origin / winSize
		#else :
			#startPos = legSprites[i-1].get_screen_transform().origin / winSize
		#
		#if i == legSprites.size()-1 :
			#endPos = footNode.get_screen_transform().origin / winSize
		#else :
			#endPos = legSprites[i+1].get_screen_transform().origin / winSize
		#
		#distance = (startPos/winSize - endPos/winSize).length()*winSize.x/2
		#
		#print(str(i) + ": " + str(startPos) + ", " + str(endPos) + ", " + str(distance))
		#
		#legSprites[i].material.set_shader_parameter("StartPos", startPos)
		#legSprites[i].material.set_shader_parameter("EndPos", endPos)
		#legSprites[i].material.set_shader_parameter("Min_Dist", distance)
		
	


func _setSpeed(newSpeed : float) :
	prevExternalSpeed = externalSpeed
	externalSpeed = newSpeed
	
	if prevExternalSpeed == 0 :
		t = tOffset
		
		if is_colliding() :
			downPos = get_collision_point()

func _randomizeSpeed() :
	speed = baseSpeed + speed*randf_range(-speedVariance, speedVariance)
