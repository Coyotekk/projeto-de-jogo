extends State
## Rolamento. Tudo ajustável pelo Inspector (tempos em segundos).

@export var animation := &"global/stand_roll"
@export var animation_speed := 2.0     # 2.0 = animação toca 2x mais rápido
@export var stamina_cost := 20.0
@export var roll_duration := 1.0       # quanto tempo o estado dura (tempo real)
@export var roll_speed := 7.0          # velocidade no começo do rolamento
@export var invulnerable_time := 0.4   # frames de invencibilidade no começo

var _time := 0.0
var _direction := Vector3.ZERO


func can_enter() -> bool:
	return player.stats.has_stamina(stamina_cost)


func enter() -> void:
	player.stats.use_stamina(stamina_cost)

	# rola pra direção do input; se estiver parado, rola pra frente do personagem
	_direction = player.get_move_direction()
	if _direction == Vector3.ZERO:
		_direction = -player.visuals.global_basis.z
		_direction.y = 0.0
		_direction = _direction.normalized()

	player.visuals.rotation.y = atan2(-_direction.x, -_direction.z)
	player.play_anim(animation, 0.1, animation_speed)
	player.stats.invulnerable = true
	_time = 0.0


func exit() -> void:
	player.stats.invulnerable = false


func physics_update(delta: float) -> void:
	_time += delta

	if _time >= invulnerable_time:
		player.stats.invulnerable = false

	# começa rápido e vai perdendo velocidade até o fim
	var progress := clampf(_time / roll_duration, 0.0, 1.0)
	var speed := lerpf(roll_speed, roll_speed * 0.3, progress)
	player.velocity.x = _direction.x * speed
	player.velocity.z = _direction.z * speed

	if _time >= roll_duration:
		_finish()


func _finish() -> void:
	if not player.is_on_floor():
		state_machine.change_state(&"Air")
	elif player.get_move_direction() != Vector3.ZERO:
		state_machine.change_state(&"Move")
	else:
		state_machine.change_state(&"Idle")
