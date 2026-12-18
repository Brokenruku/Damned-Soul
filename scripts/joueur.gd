class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
@export var vitesse := 230.0
@export var animation_deplacement: StringName = &"run"
@export var eclairage_lanterne := true
@export_range(0.1, 8.0, 0.1) var rayon_lanterne := 2.1
@export_range(0.1, 8.0, 0.1) var rayon_partage := 1.4
@onready var gong: AudioStreamPlayer2D = $gong

@onready var _chaines: Array[CanvasItem] = [
	$Chaines/Chaine1, $Chaines/Chaine2, $Chaines/Chaine3
]
@onready var _sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)
	GameState.drapeau_pose.connect(_on_drapeau_pose)
	GameState.objet_ajoute.connect(_on_objet_ajoute)
	_sprite.play("idle")
	_sprite.frame_changed.connect(_on_frame_changed)
	_maj_chaines()
	_maj_lanterne()


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe or GameState.controles_bloques:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()
	_sprite.play(animation_deplacement if velocity.length_squared() > 0.0 else &"idle")
	if velocity.x != 0.0:
		_sprite.flip_h = velocity.x < 0.0


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe or GameState.controles_bloques:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				Sfx.jouer(Sfx.CLOCHE_DOUCE, -10.0)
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
	var lanterne := GameState.a_objet("Lanterne")
	if not lanterne and GameState.a_drapeau("lanterne_trouvee"):
		GameState.ajouter_objet("Lanterne")
		lanterne = true
	$LumiereLanterne.enabled = eclairage_lanterne and lanterne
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


func jouer_gong() -> void:
	if is_instance_valid(gong):
		gong.play()

const FRAMES_PAS := [0, 2]  # images de "run" où le pied touche le sol


func _on_frame_changed() -> void:
	if _sprite.animation == animation_deplacement and velocity.length_squared() > 0.0 and _sprite.frame in FRAMES_PAS:
		Sfx.pas(_surface())


func _surface() -> String:
	var scene := get_tree().current_scene
	return scene.nom_lieu if scene is Lieu else "cendres"
