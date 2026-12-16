extends Area2D

signal touche(element: Area2D)
signal depasse(element: Area2D)

@export var bonus := false
var vitesse := 320.0
var limite := 160.0
var actif := true


func _ready() -> void:
	area_entered.connect(_sur_zone)


func _physics_process(delta: float) -> void:
	if not actif or Transition.occupe:
		return
	position.x -= vitesse * delta
	if position.x < limite:
		actif = false
		depasse.emit(self)
		queue_free()


func _sur_zone(zone: Area2D) -> void:
	if actif and zone.is_in_group("runner_joueur"):
		actif = false
		touche.emit(self)
		queue_free()
