extends State


func enter() -> void:
	player.play_anim(&"global/slow_run")


func physics_update(delta: float) -> void:
	var direction := player.get_move_direction()

	if not player.is_on_floor():
		state_machine.change_state(&"Air")
	elif Input.is_action_just_pressed("roll"):
		state_machine.change_state(&"Roll")
	elif Input.is_action_just_pressed("attack"):
		state_machine.change_state(&"Attack")
	elif Input.is_action_just_pressed("jump"):
		player.jump()
		state_machine.change_state(&"Air")
	elif direction == Vector3.ZERO:
		state_machine.change_state(&"Idle")
	else:
		player.move_horizontal(direction, delta)
