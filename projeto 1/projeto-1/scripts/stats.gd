class_name Stats
extends Node
## Vida e stamina. Serve pro player e também pros inimigos (é só colocar o nó neles).

signal health_changed(current: float, maximum: float)
signal stamina_changed(current: float, maximum: float)
signal died

@export var max_health := 100.0
@export var max_stamina := 100.0
@export var stamina_regen_rate := 25.0   # quanto regenera por segundo
@export var stamina_regen_delay := 1.0   # segundos de espera depois de gastar

var health: float
var stamina: float
var is_dead := false
var invulnerable := false   # true durante os frames de invencibilidade (roll)

var _regen_timer := 0.0


func _ready() -> void:
	health = max_health
	stamina = max_stamina


func _process(delta: float) -> void:
	if is_dead:
		return
	if _regen_timer > 0.0:
		_regen_timer -= delta
	elif stamina < max_stamina:
		_set_stamina(stamina + stamina_regen_rate * delta)


func take_damage(amount: float) -> void:
	if is_dead or invulnerable:
		return
	health = clampf(health - amount, 0.0, max_health)
	health_changed.emit(health, max_health)
	if health <= 0.0:
		is_dead = true
		died.emit()


func heal(amount: float) -> void:
	if is_dead:
		return
	health = clampf(health + amount, 0.0, max_health)
	health_changed.emit(health, max_health)


func has_stamina(amount: float) -> bool:
	return stamina >= amount


# Tenta gastar. Retorna false se não tiver stamina suficiente (e não gasta nada).
func use_stamina(amount: float) -> bool:
	if stamina < amount:
		return false
	_set_stamina(stamina - amount)
	_regen_timer = stamina_regen_delay
	return true


func _set_stamina(value: float) -> void:
	stamina = clampf(value, 0.0, max_stamina)
	stamina_changed.emit(stamina, max_stamina)

func reset() -> void:
	is_dead = false
	health = max_health
	stamina = max_stamina
	_regen_timer = 0.0
	health_changed.emit(health, max_health)
	stamina_changed.emit(stamina, max_stamina)
