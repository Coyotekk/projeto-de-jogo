extends State


func physics_update(delta: float) -> void:
	var direction := player.get_move_direction()
	if direction != Vector3.ZERO:
		player.move_horizontal(direction, delta)

	if player.is_on_floor() and player.velocity.y <= 0.0:
		if direction != Vector3.ZERO:
			state_machine.change_state(&"Move")
		else:
			state_machine.change_state(&"Idle")
