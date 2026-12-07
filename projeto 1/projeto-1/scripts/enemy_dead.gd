extends EnemyState
## Morte do inimigo (por enquanto: cai, espera e renasce, pra você poder testar).

@export var respawn_time := 3.0

var _time := 0.0


func enter() -> void:
	_time = 0.0
	enemy.stop_horizontal()
	enemy.hurtbox.set_deferred("monitorable", false)
	var tween := enemy.create_tween()
	tween.tween_property(enemy.visuals, "rotation:x", -PI / 2.0, 0.4)


func physics_update(delta: float) -> void:
	enemy.stop_horizontal()
	_time += delta
	if _time >= respawn_time:
		enemy.stats.reset()
		enemy.visuals.rotation.x = 0.0
		enemy.hurtbox.set_deferred("monitorable", true)
		state_machine.change_state(&"Idle")
