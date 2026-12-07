extends EnemyState
## Golpe do inimigo. Tempos em segundos, ajustáveis no Inspector.

@export var animation := &"global/heavy_punch"
@export var damage := 15.0
@export var track_time := 0.5      # até quando ele ainda "mira" no player
@export var hit_time := 0.92       # quando o golpe acerta
@export var hit_duration := 0.2    # quanto tempo a hitbox fica ligada
@export var end_time := 2.0        # quando o ataque termina

var _time := 0.0
var _hit_started := false


func enter() -> void:
	enemy.hitbox.damage = damage
	enemy.play_anim(animation, 0.15)
	_time = 0.0
	_hit_started = false


func exit() -> void:
	enemy.hitbox.deactivate()
	enemy.start_attack_cooldown()


func physics_update(delta: float) -> void:
	enemy.stop_horizontal()
	_time += delta

	# mira no começo; depois "trava" a direção (dá tempo do player desviar)
	if _time < track_time:
		enemy.face_target(delta)

	if not _hit_started and _time >= hit_time:
		_hit_started = true
		enemy.hitbox.activate(hit_duration)

	if _time >= end_time:
		state_machine.change_state(&"Chase")
