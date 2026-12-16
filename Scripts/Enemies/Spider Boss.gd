class_name SpiderBoss
extends Node2D


var leftRay : RayCast2D
var rightRay : RayCast2D

var rotateSpeed : float = 0.013
var moveSpeed : float = 80
var direction : float = 1

var frontRayLen : float = 80
var backRayLen : float = 225

var rotationDeadZone : float = 0.01


var phase : int = 0
var iframes : float
var iframesMax : float = 5

var bodyAnim : AnimationPlayer

var legs : Array[SpiderLeg]

@export var player : Node2D

var isSeeking : bool = true
var goalRotation : float

@export var platformHolder : Node2D
var platforms : Array[BossPlatform]
var dontStop : bool = false

var phasePositions : Array[Vector2] = [Vector2(0, 0.5), Vector2(0, 0.5), Vector2(-PI/2, 0.5), Vector2(PI/2, 0.25), Vector2(0, 0.75)]
var stopAfterFinalRotate : bool = false

var bobT : float
var frameNode : Node2D
var bobAmplitude : float = 10
var frameBasePos : float = 66


@export var cannonCooldownMax : float = 1
var cannonNextCooldown : float
var cannonCooldown1 : float
var cannonCooldown2 : float

var curCannon : int = 0
var cannon1Node : Node2D
var cannon2Node : Node2D

@export var projectileScene : String

var explosions : Array[Explosion]
var isDefeated : bool = false

var contactDamage : int = 2

@export var bossEventHandler: Node2D

@onready var soundHit : AudioRand = $Sounds/Hit
@onready var soundShoot : AudioRand = $Sounds/Shoot

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	leftRay = $"Rays/Left Ray"
	rightRay = $"Rays/Right Ray"
	bodyAnim = $"Body Anims"
	frameNode = $Parts/Sprites
	
	cannon1Node = $"Parts/Sprites/Cannon 1"
	cannon2Node = $"Parts/Sprites/Cannon 2"
	
	for i in $Parts/Explosions.get_children() :
		explosions.append(i)
	
	for i in $"Parts/Legs".get_children() :
		legs.append(i)
	
	
	if platformHolder != null :
		for i in platformHolder.get_children() :
			platforms.append(i)
	else :
		print("Boss failed to find platforms")
	
	frameBasePos = frameNode.position.y
	
	_setDirection(0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	iframes -= delta
	cannonCooldown1 -= delta
	cannonCooldown2 -= delta
	cannonNextCooldown -= delta
	
	if direction == 0:
		return
		
	if isSeeking && !isDefeated:
		_seekMove(delta)
	elif isSeeking :
		var deathT : float = (1- bodyAnim.current_animation_position/bodyAnim.current_animation_length)
		for i in legs :
			i._setSpeed(sign(direction) * deathT)
		_seekMove(delta * deathT)
	
	var bobAdder : float = 0
	for i in legs :
		bobAdder += -delta * 1/legs.size() if i.isTouchingGround else delta*3/legs.size()
	
	bobT += bobAdder
	bobT = clamp(bobT, -1, 0.5)
	var t = bobT*bobT * sign(bobT)
	frameNode.position.y = frameBasePos + t*bobAmplitude
	

func _seekMove(delta) :
	var moveDelta : float = delta * moveSpeed * direction
	
	var frontRay : RayCast2D = rightRay if direction > 0 else leftRay
	var backRay : RayCast2D = leftRay if direction > 0 else rightRay
	
	if is_instance_valid(frontRay.get_collider()) && frontRay.is_colliding() && !frontRay.get_collider().is_in_group("Player") && !frontRay.get_collider().is_in_group("Minion") && !frontRay.get_collider().is_in_group("Enemy"):#|| leftRay.is_colliding() :
		rotation += moveDelta * rotateSpeed * -1
	elif is_instance_valid(backRay.get_collider()) && backRay.is_colliding() && !backRay.get_collider().is_in_group("Player") && !backRay.get_collider().is_in_group("Minion") && !backRay.get_collider().is_in_group("Enemy"):
		var dir : Vector2 = Vector2.from_angle(rotation)
		if abs(dir.x) > rotationDeadZone && abs(dir.y) > rotationDeadZone :
			rotation += moveDelta * rotateSpeed * -1
	
	position += Vector2.from_angle(rotation) * moveDelta
	
	if rotation > PI:
		rotation-=PI*2
	elif rotation < -PI:
		rotation += PI*2
		
	if !dontStop && !backRay.is_colliding() && rotation + rotationDeadZone > goalRotation && rotation - rotationDeadZone < goalRotation :
		isSeeking = false
		rotation = goalRotation
		for i in legs :
			i._setSpeed(0)
	elif stopAfterFinalRotate && rotation + rotationDeadZone > goalRotation && rotation - rotationDeadZone < goalRotation :
		isSeeking = false
		rotation = goalRotation
		for i in legs :
			i._setSpeed(0)


func _setDirection(dir : float) :
	isSeeking = true
	direction = dir
	
	if direction < 0 :
		leftRay.target_position.x = -frontRayLen
		rightRay.target_position.x = backRayLen
	else :
		leftRay.target_position.x = -backRayLen
		rightRay.target_position.x = frontRayLen
	for i in legs :
		i._setSpeed(dir)


func _on_cover_hitbox_body_entered(body: Node2D) -> void:
	print(body.name)
	if iframes > 0 || !body.is_in_group("Minion"):
		return
	
	soundHit.playRand()
	
	iframes = iframesMax
	phase += 1
	AudioManager.instance._setPhase(phase)
	
	match phase :
		1:
			bodyAnim.play("Intro")
		2:
			direction = 1 if player.global_position.x < global_position.x else -1
		3:
			stopAfterFinalRotate = true
		4:
			stopAfterFinalRotate = false
			direction *= -1
			dontStop = true
		5 : 
			_defeat()
			AudioManager.instance._setPhase()
			return

	
	goalRotation = phasePositions[phase].x * direction
	_setDirection(direction)
	
	for i in platforms :
		i._updatePhase(phase, Vector2.from_angle(goalRotation + PI/2))
	

func _defeat() :
	for i in explosions :
		i._play()
	
	isDefeated = true
	bodyAnim.play("Death")
	await get_tree().create_timer(bodyAnim.current_animation_length).timeout
	
	bossEventHandler.boss_defeated()
	
	queue_free()
	
func _onRayEnter(colNode: Node2D) : #PROJECTILES_____________________________
	if cannonNextCooldown > 0 :
		return
	
	
	var tempCannon : Node2D
	if curCannon == 0 && cannonCooldown1 < 0 :
		cannonCooldown1 = cannonCooldownMax
		curCannon = 1
		tempCannon = cannon1Node
	elif curCannon == 1 && cannonCooldown2 < 0 :
		cannonCooldown2 = cannonCooldownMax
		curCannon = 0
		tempCannon = cannon2Node
	else :
		return
	
	cannonNextCooldown = cannonCooldownMax/4
	
	var proj : HomingProjectile = load(projectileScene).instantiate()
	get_tree().root.add_child(proj)
	proj._shootSpecial(tempCannon.global_position-global_position, tempCannon.global_position, colNode)
	soundShoot.playRand()
	
	
func _on_hitbox_body_entered(body: Node2D) -> void:
	print(body.name + ", in hitbox")
	if body.is_in_group("Player") :
		body._updateHP(contactDamage)


func _on_boss_area_body_entered(body: Node2D) -> void:
	if player == null && body.is_in_group("Player"):
		player = body
