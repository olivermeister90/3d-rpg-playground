extends CharacterBody3D

enum States {IDLE, ATTACK, CHASE, DIE}

var state = States.IDLE
var hp = 20
var speed = 4
var accel = 10
var gravity = 9.8
var target = null
var damage = 10
var gold_value = 15

@export var navAgent : NavigationAgent3D
@export var animationPlayer : AnimationPlayer


func enemy():
	pass


func _process(delta):
	if hp <= 0:
		state = States.DIE
	

func _physics_process(delta) -> void:
	if not is_on_floor():
		velocity.y -= gravity
	
	if state == States.IDLE:
		velocity = Vector3(0, velocity.y, 0)
		animationPlayer.play("Idle")
	
	elif state == States.ATTACK:
		look_at(Vector3(target.global_position.x, global_position.y, global_position.z), Vector3.UP, true)
		velocity = Vector3.ZERO
		animationPlayer.play("Punch")
		
	elif state == States.CHASE:
		look_at(Vector3(target.global_position.x, global_position.y, global_position.z), Vector3.UP, true)
		navAgent.target_position = target.global_position
		
		var direction = navAgent.get_next_path_position() - global_position
		direction = direction.normalized()
		
		velocity = velocity.lerp(direction * speed, accel * delta)
		animationPlayer.play("Walk")
		
	elif state == States.DIE:
		velocity = Vector3.ZERO
		animationPlayer.play("Die")
	
	move_and_slide()


func attack():
	target.hp -= damage


func give_loot():
	target.gold += gold_value


func _on_chase_area_body_entered(body) -> void:
	if body.has_method("player") and state != States.DIE:
		target = body
		state = States.CHASE


func _on_chase_area_body_exited(body: Node3D) -> void:
	if body.has_method("player") and state != States.DIE:
		target = null
		state = States.IDLE


func _on_attack_area_body_entered(body: Node3D) -> void:
	if body.has_method("player") and state != States.DIE:
		state = States.ATTACK


func _on_attack_area_body_exited(body: Node3D) -> void:
	if body.has_method("player") and state != States.DIE:
		state = States.CHASE
