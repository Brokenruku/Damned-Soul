extends CharacterBody2D

enum Etat { POURSUITE, ATTENTE, AVERTISSEMENT, RUEE, RECUPERATION }

@export_range(0.1, 3.0, 0.1) var delai_alerte_min := 0.2
@export_range(0.1, 3.0, 0.1) var delai_alerte_max := 0.5
@export_range(0.5, 3.0, 0.05) var duree_avertissement := 0.85
@export_range(0.1, 1.0, 0.05) var duree_recul := 0.3
@export_range(0.0, 100.0, 1.0) var distance_recul := 28.0
@export_range(100.0, 1500.0, 10.0) var vitesse_ruee := 850.0
@export_range(0.1, 2.0, 0.05) var duree_ruee := 0.5

var cible: Node2D
var vitesse := 100.0
var etat := Etat.POURSUITE
var temps_etat := 0.0
var direction_ruee := Vector2.ZERO
var _debut_recul := Vector2.ZERO

@onready var detection: Area2D = $Detection
@onready var degats: Area2D = $Degats
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var avertissement: Node2D = $Avertissement
@onready var animation: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	sprite.play("course")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(cible) or not get_parent().actif or Transition.occupe:
		return
	if degats.monitoring and degats.overlaps_body(cible):
		get_parent()._touche(cible, self)
		if is_queued_for_deletion():
			return
	match etat:
		Etat.POURSUITE:
			if detection.overlaps_body(cible):
				etat = Etat.ATTENTE
				temps_etat = randf_range(delai_alerte_min, delai_alerte_max)
			_poursuivre()
		Etat.ATTENTE:
			if not detection.overlaps_body(cible):
				etat = Etat.POURSUITE
			else:
				temps_etat -= delta
				if temps_etat <= 0.0 and _visible_a_lecran() and get_parent().demander_ruee(self):
					_preparer_ruee()
			if etat != Etat.AVERTISSEMENT:
				_poursuivre()
		Etat.AVERTISSEMENT:
			temps_etat += delta
			var progression := minf(temps_etat / duree_recul, 1.0)
			move_and_collide(_debut_recul - direction_ruee * distance_recul * progression - position)
			if temps_etat >= duree_avertissement:
				etat = Etat.RUEE
				temps_etat = 0.0
				collision_layer = 0
				avertissement.visible = false
				sprite.play("attaque")
				var duree_animation := 0.0
				for frame in sprite.sprite_frames.get_frame_count("attaque"):
					duree_animation += sprite.sprite_frames.get_frame_duration("attaque", frame)
				sprite.speed_scale = duree_animation / sprite.sprite_frames.get_animation_speed("attaque") / duree_ruee
				animation.play("ruee", -1.0, 0.5 / duree_ruee)
		Etat.RUEE:
			var pas := minf(delta, duree_ruee - temps_etat)
			temps_etat += pas
			position += direction_ruee * vitesse_ruee * pas
			if temps_etat >= duree_ruee:
				_disparaitre()


func _poursuivre() -> void:
	velocity = position.direction_to(cible.position) * vitesse
	if velocity.x != 0.0:
		sprite.flip_h = velocity.x < 0.0
	move_and_slide()


func _preparer_ruee() -> void:
	etat = Etat.AVERTISSEMENT
	temps_etat = 0.0
	direction_ruee = global_position.direction_to(cible.global_position)
	if direction_ruee.x != 0.0:
		sprite.flip_h = direction_ruee.x < 0.0
	_debut_recul = position
	avertissement.rotation = direction_ruee.angle()
	avertissement.scale.x = vitesse_ruee * duree_ruee / 350.0
	avertissement.visible = true
	sprite.speed_scale = 1.0
	sprite.play("chargement")
	animation.play("alerte")
	Sfx.jouer(Sfx.ALERTE, -10.0, 0.05)


func toucher_joueur() -> void:
	degats.set_deferred("monitoring", false)
	if etat != Etat.AVERTISSEMENT and etat != Etat.RUEE:
		_disparaitre()


func _disparaitre() -> void:
	etat = Etat.RECUPERATION
	collision_layer = 0
	degats.set_deferred("monitoring", false)
	get_parent().terminer_ruee(self)
	avertissement.visible = false
	sprite.speed_scale = 1.0
	sprite.play("mort")
	Sfx.jouer(Sfx.FANTOME, -10.0, 0.12)
	animation.play("disparition")


func _visible_a_lecran() -> bool:
	var position_ecran := get_global_transform_with_canvas().origin
	var marge := 30.0 + distance_recul
	return Rect2(Vector2(marge, marge), get_viewport_rect().size - Vector2(marge * 2.0, marge * 2.0)).has_point(position_ecran)


func _on_animation_finished(nom: StringName) -> void:
	if nom == &"disparition":
		queue_free()
