class_name AudioManager
extends Node



@export var curPhase : int

@onready var roamingSong : AudioStreamPlayer2D = $Roaming
var bossSongs : Array[AudioStreamPlayer2D]

var roamT : float = 0
var bossT : Array[float]

var roamDir : float = 1
var bossDir : Array[float]

@export var transSpeed : float = 0.2

static var instance : AudioManager

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if instance == null :
		instance = self
	else :
		queue_free()
	
	for i in range(1, get_child_count()) :
		bossSongs.append(get_child(i))
		bossT.append(0.0)
		bossDir.append(0.0)
		bossSongs[i-1].play()
		bossSongs[i-1].volume_linear = 0
	
	roamingSong.play()
	roamingSong.volume_linear = 0
	
	
	_setPhase(curPhase)


func _process(delta: float) -> void:
	#if Input.is_action_just_pressed("move_right") :
	#	_setPhase(curPhase+1)
	
	roamT += roamDir * delta * transSpeed
	roamT = clamp(roamT, 0, 1)
	roamingSong.volume_linear = roamT
	
	for i in bossSongs.size() :
		bossT[i] += bossDir[i] * delta * transSpeed
		bossT[i] = clamp(bossT[i], 0, 1)
		bossSongs[i].volume_linear = bossT[i]
	

func _setPhase(phase : int = 0) :
	curPhase = phase
	if curPhase > bossSongs.size()+1 :
		curPhase = 0
	
	if curPhase == 0 :
		roamDir = 1
		for i in range(bossSongs.size()) :
			bossDir[i] = -1
	else :
		roamDir = -1
		for i in range(0, bossSongs.size()) :
			if i < curPhase :
				bossDir[i] = 1
			else :
				bossDir[i] = -1
				
func _resetPhase() :
	if curPhase != 0 :
		_setPhase()
