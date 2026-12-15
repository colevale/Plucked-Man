class_name Pluckman
extends Entity

# States Pluckman can be in
enum State { IDLE, FOLLOWING, THROWN, CONTROL}

# Collision Variables
@onready var physicsCollider: CollisionShape2D = $CollisionShape2D
@onready var pickupCollider: CollisionShape2D = $PickupArea/CollisionShape2D

# Variables Pluckman has (can be edited for testing)
@export var pluckman_state: State = State.IDLE
@export var follow_speed: float = 200.0
@export var jump_velocity: float = -400.0
@export var jump_threshold: float = 50.0
@export var throwDamage: int = 3

var player: Node2D
var playerGrounded: bool = true

#Throwing Variables
@export var friction: float = 1200.0

var targetPos: Vector2
var isThrown: bool = false
var controlable: bool = false

#Controlling Variables
@export var spriteRadius: float = 24.0
@export var moveAreaRadius: float = 200.0

var clickPos: Vector2
var clicked: bool = false
var move: bool = false

@onready var sprites : Node2D = $Sprites
@onready var legAnimTree : AnimationTree = $Sprites/LegsAnimTree
@onready var bodyAnimTree : AnimationTree = $Sprites/BodyAnimTree

@onready var soundJump : AudioRand = $Sounds/Jump
@onready var soundLand : AudioRand = $Sounds/Land
@onready var soundHit : AudioRand = $Sounds/Hit
@onready var soundAttack : AudioRand = $Sounds/Attack
@onready var soundThrow : AudioRand = $Sounds/Throw


var prevOnFloor : bool = true

func _ready():
	#Turns off physics collider and sets the target position to where it is on spawn
	change_state(0)
	set_collision_layer_value(1, true)

func _physics_process(delta: float) -> void:
	# Changes what to do depending on state (For idle currently nothing but can be changed if we add pluckman spawners)
	if pluckman_state == State.IDLE:
		idle_command(delta)
	elif pluckman_state == State.FOLLOWING:
		following_commands(delta)
	elif pluckman_state == State.THROWN:
		throwing_commands(delta)
	elif pluckman_state == State.CONTROL:
		control_commands(delta)
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	if is_on_floor() && !prevOnFloor :
		soundLand.playRand()
	prevOnFloor = is_on_floor()
	
	move_and_slide()
	if velocity.x > 0 :
		sprites.scale.x = 1
	elif velocity.x < 0 :
		sprites.scale.x = -1
	
	legAnimTree.set("parameters/Ground/blend_position", abs(velocity.x))
	legAnimTree.set("parameters/Air/blend_position", velocity.y)
	
	bodyAnimTree.set("parameters/StateMachine/Ground/blend_position", abs(velocity.x))
		

# Save for later if we want to do draggables
func _input(event):
	pass

func idle_command(delta: float):
	pass

#If State = 1
func following_commands(delta: float):
	# Gets direction it should be moving by looking at previous target with current pos
	var directionX = targetPos.x - global_position.x
	
	# Checks if it's moving left or right
	if abs(directionX) > 5.0:
		velocity.x = sign(directionX) * follow_speed
	else:
		velocity.x = move_toward(velocity.x, 0, follow_speed)
	
	# Checks if it is on the floor and player is above a certain height
	if is_on_floor() and abs(global_position.y - targetPos.y) > jump_threshold and !playerGrounded:
		velocity.y = jump_velocity
		soundJump.playRand()

#If State = 2
func throwing_commands(delta: float):
	if is_on_floor():
		# If on the floor (need to potentially update becuase having issues reading before moving to target on player//Reading as on floor before throw even occurs)
		velocity.x = move_toward(velocity.x, 0, friction * delta) # Adds friction to throw
		isThrown = false # Changes throw bool
		if velocity == Vector2.ZERO: # Sets back to idle when it stops moving // If we add a state for when it can be commanded should go here
			change_state(3)
			controlable = true

func control_commands(delta: float):
	if controlable == true:
		if Input.is_action_just_pressed("click"):
			clickPos = get_global_mouse_position()
			if not clicked:
				if global_position.distance_to(clickPos) < spriteRadius:
					clicked = true
			elif clicked:
				if global_position.distance_to(clickPos) < moveAreaRadius:
					move = true
				clicked = false
		
		if move == true:
			var distance = clickPos.x - global_position.x
			if abs(distance) <= follow_speed * delta:
				velocity.x = 0.0
				global_position.x = clickPos.x
				move = false
			else:
				velocity.x = sign(distance) * follow_speed
		else:
			velocity.x = 0

# Function for throwing 
func throw(throwVelocity: Vector2) -> void:
	velocity = throwVelocity
	isThrown = true
	bodyAnimTree.set("parameters/Attack/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	soundThrow.playRand()
	

func change_state(index: int):
	pluckman_state = index

func change_playerGrounded(state: bool):
	playerGrounded = state

func _updateHP(dir : int):
	super._updateHP(dir)
	if dir > 0 :
		soundHit.playRand()
	
	bodyAnimTree.set("parameters/Hit/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
	bodyAnimTree.set("parameters/Hit HP/blend_position", curHP)

func _onDeath():
	if player != null:
		player.remove_pluckman(self)
	queue_free()

func remove_player():
	velocity = Vector2.ZERO
	player = null

# Function on picking up pluckman
func _on_pickup_area_body_entered(body: Node2D) -> void:
	# Checks if it's player (can probably be better than this)
	if body.is_in_group("Player"):
		if pluckman_state != State.FOLLOWING and body.addMorePluckman() and player == null: # Checks if the pluckman not following and if the array is the right size (should probably change to a get variable)
			# Turns on physics collider, adds the pluckman, turns off pickup collider (a little redundant but can be changed later)
			set_collision_layer_value(1, false)
			player = body
			change_state(1)
			player.add_pluckman(self)

func _on_hitbox_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemy"):
		if pluckman_state == State.THROWN:
			body._updateHP(throwDamage)
