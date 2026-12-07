class_name EnemyState
extends State
## Base dos estados do inimigo: dá acesso ao "enemy".

var enemy: Enemy:
	get:
		return actor as Enemy
