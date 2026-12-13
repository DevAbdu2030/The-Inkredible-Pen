extends Node
class_name HealthComponent

@export var max_health : float = 100.0

var health : float
var parent : Area2D

func _ready() -> void:
	health = max_health
	parent = get_parent()
	parent.took_damage.connect(change_health)

func change_health(dmg: float) -> void:
	health -= dmg
	if health <= 0.0:
		parent.call_deferred("queue_free")
