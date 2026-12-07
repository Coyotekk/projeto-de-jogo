extends CharacterBody3D


const SPEED = 5.0
const JUMP_VELOCITY = 4.5

@onready var camera_pivot: Node3D = $camera_m # o Node3D que fica acima do SpringArm3D
@onready var visuals: Node3D = $visuals/x_bot       # o modelo/mesh do personagem
@onready var anim: AnimationPlayer = $visuals/x_bot/AnimationPlayer
#@onready var camera: Camera3D = $camera_m/SpringArm3D/Camera3D

 
# Quanto maior, mais rápido a câmera gira
@export var mouse_sensitivity := 0.003
@export var turn_speed := 10.0    # quão rápido o personagem vira pra direção que anda
@export var tilt_limit := deg_to_rad(45.0)




func _ready() -> void:
	
	# Prende e esconde o mouse dentro da janela do jogo
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED



func _unhandled_input(event: InputEvent) -> void:
	# Clicar na tela recaptura o mouse
	if event is InputEventMouseButton:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# Esc solta o mouse
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# A câmera gira em volta do personagem. O corpo NÃO gira com o mouse.
		camera_pivot.rotation.y -= event.relative.x * mouse_sensitivity
		camera_pivot.rotation.x -= event.relative.y * mouse_sensitivity
		camera_pivot.rotation.x = clampf(camera_pivot.rotation.x, -tilt_limit, tilt_limit)
 

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	
	# Direção relativa à câmera (só o giro horizontal, sem a inclinação)
	var yaw_basis := Basis(Vector3.UP, camera_pivot.rotation.y)
	var direction := (yaw_basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		var target_yaw := atan2(-direction.x, -direction.z)
		visuals.rotation.y = lerp_angle(visuals.rotation.y, target_yaw, turn_speed * delta)
		
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	var vel_horizontal = Vector2(velocity.x, velocity.z).length()
	
	if vel_horizontal > 0.1:
		anim.play("global/slow_run", 0.2)
	else:
		anim.play("global/idle", 0.2)

	move_and_slide()
