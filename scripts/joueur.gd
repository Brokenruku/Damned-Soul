class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
@export var vitesse := 230.0
@export var eclairage_lanterne := false
@export_range(0.1, 8.0, 0.1) var rayon_lanterne := 3.2
@export_range(0.1, 8.0, 0.1) var rayon_partage := 2.1

@onready var _chaines: Array[CanvasItem] = [
	$Chaines/Chaine1, $Chaines/Chaine2, $Chaines/Chaine3
]


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)
	GameState.drapeau_pose.connect(_on_drapeau_pose)
	GameState.objet_ajoute.connect(_on_objet_ajoute)
	$AnimatedSprite2D.play("idle")
	_maj_chaines()
	_maj_lanterne()


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe or GameState.controles_bloques:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()
	$AnimatedSprite2D.speed_scale = 1.8 if velocity.length() > 0 else 0.6


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe or GameState.controles_bloques:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


func _on_drapeau_pose(_nom: String) -> void:
	_maj_chaines()
	_maj_lanterne()


func _on_objet_ajoute(_nom: String) -> void:
	_maj_lanterne()


func _maj_lanterne() -> void:
	$LumiereLanterne.enabled = eclairage_lanterne and GameState.a_objet("Lanterne")
	$LumiereLanterne.texture_scale = rayon_partage if GameState.a_drapeau("flamme_partagee") else rayon_lanterne


func _maj_chaines() -> void:
	var chaines := _chaines.size()
	if GameState.minijeu_reussi("esquive"):
		chaines -= 1
	if GameState.minijeu_reussi("tri"):
		chaines -= 1
	if GameState.a_drapeau("aveu"):
		chaines = 0
	for i in _chaines.size():
		_chaines[i].visible = i < chaines
