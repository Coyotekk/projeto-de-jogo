class_name Hurtbox
extends Area3D
## A "parte que toma dano". Fica no player, inimigos, boneco...

signal hit(damage: float)

@export var stats: Stats


func _ready() -> void:
	monitoring = false
	# se não arrastou o Stats no Inspector, procura um nó "Stats" no pai
	if stats == null:
		stats = get_parent().get_node_or_null("Stats") as Stats


func receive_hit(damage: float) -> void:
	if stats:
		stats.take_damage(damage)
	hit.emit(damage)
