extends EnemyState

var _running := true


func enter() -> void:
	_running = true
	enemy.play_anim(&"global/slow_run")


func physics_update(delta: float) -> void:
	if not enemy.is_target_alive() or enemy.distance_to_target() > enemy.lose_range:
		state_machine.change_state(&"Idle")
		return

	if enemy.distance_to_target() <= enemy.attack_range:
		if enemy.can_attack():
			state_machine.change_state(&"Attack")
			return
		# perto demais, mas ainda em cooldown: fica parado olhando pro player
		if _running:
			_running = false
			enemy.play_anim(&"global/idle")
		enemy.stop_horizontal()
		enemy.face_target(delta)
	else:
		if not _running:
			_running = true
			enemy.play_anim(&"global/slow_run")
		enemy.move_toward_target(delta)
