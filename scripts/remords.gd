extends Area2D

var cible: Node2D
var vitesse := 100.0


func _physics_process(delta: float) -> void:
	if is_instance_valid(cible):
		position += position.direction_to(cible.position) * vitesse * delta
