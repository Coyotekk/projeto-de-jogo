extends CharacterBody3D

class_name Player

## O player só guarda as "ferramentas" (mover, pular, tocar animação).
## Quem decide O QUE fazer são os estados.

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@export var turn_speed := 10.0

@onready var camera_rig: CameraRig = $camera_m
@onready var visuals: Node3D = $visuals/x_bot
@onready var anim: AnimationPlayer = $visuals/x_bot/AnimationPlayer
@onready var state_machine: StateMachine = $statemachine
@onready var stats: Stats =$Stats
@onready var hitbox: Hitbox = $visuals/x_bot/Hitbox

func _ready() -> void:
	add_to_group("player")
	state_machine.init(self)


func _physics_process(delta: float) -> void:
	apply_gravity(delta)
	state_machine.physics_update(delta)
	move_and_slide()


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta


# Direção do input, relativa à câmera (só o giro horizontal)
func get_move_direction() -> Vector3:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var yaw_basis := Basis(Vector3.UP, camera_rig.rotation.y)
	return (yaw_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()


func move_horizontal(direction: Vector3, delta: float) -> void:
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	var target_yaw := atan2(-direction.x, -direction.z)
	visuals.rotation.y = lerp_angle(visuals.rotation.y, target_yaw, turn_speed * delta)


func stop_horizontal() -> void:
	velocity.x = move_toward(velocity.x, 0, SPEED)
	velocity.z = move_toward(velocity.z, 0, SPEED)


func jump() -> void:
	velocity.y = JUMP_VELOCITY


func play_anim(anim_name: StringName, blend := 0.45, speed :=1.0) -> void:
	anim.play(anim_name, blend, speed)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_T:
			stats.take_damage(10)
			print("Vida: ", stats.health)
		elif event.keycode == KEY_Y:
			print("Gastou? ", stats.use_stamina(30), " | Stamina: ", stats.stamina)
