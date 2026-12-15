class_name HomingProjectile
extends Projectile

var t : float = 0
var focusSpeed : float = 2.5
var startDir : Vector2

var targetNode : Node2D

var projSprite : Sprite2D
var explosion : Explosion

var hitTarget : bool = false

func _ready() :
	explosion = $Explosion
	projSprite = $Sprite

func _process(delta: float) -> void:
	#super._process(delta)
	if !isFired :
		return
	if targetNode == null :
		return
		
	lifetime -= delta
	if lifetime < 0 :
		_killSelf()
		
	if hitTarget : 
		if explosion._isFinished():
			queue_free()
		return
	
	
	if is_instance_valid(targetNode):
		direction = direction * (1-delta) + focusSpeed*(targetNode.global_position-global_position).normalized()*delta
		direction = direction.normalized()
		#if t < 1 :
			#t += delta * focusSpeed
			#if t > 1 :
				#t=1
			#
			#direction = t*(targetNode.global_position-global_position).normalized() + (1-t)*startDir
			#direction = direction.normalized()
			##look_at(direction)
			##rotate(-PI/2)

			
		global_position += direction * speed * delta
		look_at(global_position+direction)
		rotate(PI/2)
	else:
		queue_free()
	
	
	
	
	lifetime -= delta
	if lifetime < 0 :
		queue_free()



func _shootSpecial(dir : Vector2, startPos : Vector2, _targetNode : Node2D):
	startDir = dir.normalized()
	_shoot(startDir, startPos)
	targetNode = _targetNode
	look_at(startDir)
	rotate(-PI/2)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") :
		body._updateHP(contactDamage)
	
	_killSelf()
	
func _killSelf():
	hitTarget = true
	explosion._play()
	projSprite.modulate.a = 0
