class_name Explosion
extends Node2D


var anim : AnimationPlayer
@export var animSpeed : float = 2

@export var whichSplosion : ExplosionType = ExplosionType.SMALL
@export var numSplosions : int = 1
var splosionsLeft : int

@export var randomPositionRange : Vector2 = Vector2.ZERO

var isPlaying : bool = false

var sprite : Sprite2D

@export var delayTime : float = 0

@onready var sound : AudioRand = $ExplodeSound
@export var clip : AudioStream

enum ExplosionType {
	SMALL = 1,
	ELECTRIC = 2,
	BIG = 3
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	anim = $AnimationPlayer
	sprite = $"Explosion Sprite"
	anim.speed_scale = animSpeed
	sound.stream = clip


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if isPlaying && !anim.is_playing():
		_onLoop()
	
	_isFinished()

func _play() :
	
	splosionsLeft = numSplosions
	await get_tree().create_timer(delayTime).timeout
	isPlaying = true
	_onLoop()

func _onLoop() :
	anim.stop()
	anim.play("Explosion " + str(whichSplosion))
	splosionsLeft -= 1
	isPlaying = splosionsLeft > 0
	sprite.position = Vector2(randf_range(-randomPositionRange.x, randomPositionRange.x), \
		randf_range(-randomPositionRange.y, randomPositionRange.y))
	
	sound.playRand()
		
func _isFinished() -> bool :
	return !(anim.is_playing() || splosionsLeft > 0)
	
