extends EnemyState


func enter() -> void:
	enemy.play_anim(&"global/idle")


func physics_update(_delta: float) -> void:
	enemy.stop_horizontal()
	if enemy.is_target_alive() and enemy.distance_to_target() <= enemy.detection_range:
		state_machine.change_state(&"Chase")
