extends StaticBody3D
## Boneco de treino: toma dano, pisca, e renasce depois de morrer.

@onready var stats: Stats = $Stats
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var mesh: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	stats.died.connect(_on_died)


func _on_hit(damage: float) -> void:
	print("Boneco tomou ", damage, " | vida: ", stats.health, "/", stats.max_health)
	mesh.scale = Vector3.ONE * 1.15
	create_tween().tween_property(mesh, "scale", Vector3.ONE, 0.15)


func _on_died() -> void:
	print("Boneco morreu (renasce em 2s)")
	await get_tree().create_timer(2.0).timeout
	stats.reset()
