class_name StateMachine
extends Node
## Gerencia qual estado está ativo. Os estados são nós filhos dela.

@export var initial_state: State

var current_state: State


func init(owner_actor: Node) -> void:
	for child in get_children():
		if child is State:
			child.actor = owner_actor
			child.state_machine = self
		if initial_state == null:
			initial_state = child
	for child in get_children():
		var script_path: String = child.get_script().resource_path if child.get_script() else "SEM SCRIPT"
		print(get_parent().name, " | filho: ", child.name, " | é State? ", child is State, " | script: ", script_path)

	if initial_state == null:
		push_error("StateMachine de '%s' nao tem nenhum filho que seja State" % get_parent().name)
		return
	current_state = initial_state
	current_state.enter()


func change_state(state_name: StringName) -> void:
	var new_state := get_node_or_null(NodePath(state_name)) as State
	if new_state == null:
		push_warning("Estado nao encontrado: %s" % state_name)
		return
	if new_state == current_state:
		return
	if not new_state.can_enter():
		return
	current_state.exit()
	current_state = new_state
	current_state.enter()


func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
