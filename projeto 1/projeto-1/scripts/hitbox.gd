class_name Hitbox
extends Area3D
## A "arma": área que causa dano. Fica desligada e só liga durante o golpe.

@export var damage := 10.0

var _already_hit: Array[Hurtbox] = []
var _swing_id := 0


func _ready() -> void:
	monitoring = false
	monitorable = false
	area_entered.connect(_on_area_entered)


# Liga a hitbox. Se passar duração, desliga sozinha depois desse tempo.
func activate(duration := 0.0) -> void:
	_swing_id += 1
	var id := _swing_id
	_already_hit.clear()
	set_deferred("monitoring", true)
	if duration > 0.0:
		await get_tree().create_timer(duration).timeout
		if id == _swing_id:
			deactivate()


func deactivate() -> void:
	set_deferred("monitoring", false)


func _on_area_entered(area: Area3D) -> void:
	# cada alvo só toma dano 1 vez por golpe
	if area is Hurtbox and not _already_hit.has(area):
		_already_hit.append(area)
		area.receive_hit(damage)
