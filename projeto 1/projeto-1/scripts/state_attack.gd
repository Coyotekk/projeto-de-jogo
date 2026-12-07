extends State
## Golpe pesado. Tudo ajustável pelo Inspector (tempos em segundos).

@export var animation := &"global/heavy_punch"
@export var stamina_cost := 30.0
@export var damage := 25.0
@export var hit_time := 0.92       # quando o golpe acerta (desde o início da animação)
@export var hit_duration := 0.2    # quanto tempo a hitbox fica ligada
@export var end_time := 2.0        # quando o estado termina (pode ser menor que a animação)

var _time := 0.0
var _hit_started := false


func can_enter() -> bool:
	return player.stats.has_stamina(stamina_cost)


func enter() -> void:
	player.stats.use_stamina(stamina_cost)
	player.hitbox.damage = damage
	player.play_anim(animation, 0.1)
	_time = 0.0
	_hit_started = false


func exit() -> void:
	player.hitbox.deactivate()


func physics_update(delta: float) -> void:
	player.stop_horizontal()
	_time += delta

	if not _hit_started and _time >= hit_time:
		_hit_started = true
		player.hitbox.activate(hit_duration)

	if _time >= end_time:
		_finish()


func _finish() -> void:
	if not player.is_on_floor():
		state_machine.change_state(&"Air")
	elif player.get_move_direction() != Vector3.ZERO:
		state_machine.change_state(&"Move")
	else:
		state_machine.change_state(&"Idle")
