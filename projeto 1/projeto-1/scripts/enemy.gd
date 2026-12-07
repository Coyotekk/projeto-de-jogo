class_name Enemy
extends CharacterBody3D
## Inimigo básico. Só tem as "ferramentas"; quem decide são os estados.

@export var move_speed := 3.0
@export var turn_speed := 8.0
@export var detection_range := 12.0   # distância pra começar a perseguir
@export var lose_range := 20.0        # distância pra desistir
@export var attack_range := 2.2       # distância pra atacar
@export var attack_cooldown := 1.5    # pausa entre ataques

@onready var visuals: Node3D = $visuals/y_bot
@onready var anim: AnimationPlayer = $visuals/y_bot/AnimationPlayer
@onready var hitbox: Hitbox = $visuals/y_bot/Hitbox
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var stats: Stats = $Stats
@onready var state_machine: StateMachine = $statemachine

var target: Player
var _cooldown := 0.0


func _ready() -> void:
	add_to_group("enemy")
	stats.died.connect(_on_died)
	state_machine.init(self)


func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Player
	_cooldown = maxf(_cooldown - delta, 0.0)

	if not is_on_floor():
		velocity += get_gravity() * delta

	state_machine.physics_update(delta)
	move_and_slide()


func is_target_alive() -> bool:
	return target != null and not target.stats.is_dead


func distance_to_target() -> float:
	if target == null:
		return INF
	var diff := target.global_position - global_position
	diff.y = 0.0
	return diff.length()


func direction_to_target() -> Vector3:
	if target == null:
		return Vector3.ZERO
	var diff := target.global_position - global_position
	diff.y = 0.0
	return diff.normalized()


func face_target(delta: float) -> void:
	var dir := direction_to_target()
	if dir == Vector3.ZERO:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	visuals.rotation.y = lerp_angle(visuals.rotation.y, target_yaw, turn_speed * delta)


func move_toward_target(delta: float) -> void:
	var dir := direction_to_target()
	velocity.x = dir.x * move_speed
	velocity.z = dir.z * move_speed
	face_target(delta)


func stop_horizontal() -> void:
	velocity.x = 0.0
	velocity.z = 0.0


func can_attack() -> bool:
	return _cooldown <= 0.0


func start_attack_cooldown() -> void:
	_cooldown = attack_cooldown


func play_anim(anim_name: StringName, blend := 0.3, speed := 1.0) -> void:
	anim.play(anim_name, blend, speed)


func _on_died() -> void:
	state_machine.change_state(&"Dead")
