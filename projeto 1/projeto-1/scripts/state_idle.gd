extends State


func enter() -> void:
	
	
	
	player.play_anim(&"global/idle")


func physics_update(_delta: float) -> void:
	player.stop_horizontal()

	if not player.is_on_floor():
		state_machine.change_state(&"Air")
	elif Input.is_action_just_pressed("roll"):
		state_machine.change_state(&"Roll")
	elif Input.is_action_just_pressed("attack"):
		state_machine.change_state(&"Attack")
	elif Input.is_action_just_pressed("jump"):
		player.jump()
		state_machine.change_state(&"Air")
	elif player.get_move_direction() != Vector3.ZERO:
		state_machine.change_state(&"Move")
