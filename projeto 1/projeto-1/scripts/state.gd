class_name State
extends Node
## Base de todo estado. Cada estado novo (Ataque, Esquiva...) herda disso.

var actor: Node
var state_machine: StateMachine

# Atalho pros estados do player (os estados do inimigo usam EnemyState)
var player: Player:
	get:
		return actor as Player



# Estados que têm requisito (ex: stamina) sobrescrevem isso.
func can_enter() -> bool:
	return true

func enter() -> void:
	pass


func exit() -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
