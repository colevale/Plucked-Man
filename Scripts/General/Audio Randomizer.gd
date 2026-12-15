class_name AudioRand
extends AudioStreamPlayer2D

@export var randScale : float = 0.05
@export var basePitch : float = 1




func playRand(from_position: float = 0.0) :
	pitch_scale = basePitch + randf_range(-randScale, randScale)
	super.play(from_position)
