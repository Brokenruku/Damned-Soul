extends Minijeu

const REMORDS := preload("res://prefabs/minijeux/esquive/remords.tscn")
const DUREE := 30.0

@onready var joueur: CharacterBody2D = $Joueur
@onready var info: Label = $Interface/Info
var temps := 0.0
var prochain := 1.5
var touches := 0
var invulnerable := 0.0
var actif := true


func _process(delta: float) -> void:
	if not actif or Transition.occupe:
		return
	temps += delta
	invulnerable = maxf(0.0, invulnerable - delta)
	joueur.modulate.a = 0.45 if invulnerable > 0.0 else 1.0
	joueur.position = joueur.position.clamp(Vector2(50, 105), Vector2(1230, 675))
	info.text = "FUIS LES REMORDS   ·   %02d s   ·   Blessures %d / 3\nFlèches ou ZQSD pour se déplacer" % [ceili(maxf(0.0, DUREE - temps)), touches]
	if temps >= DUREE:
		actif = false
		terminer(true, 3 - touches)
		return
	prochain -= delta
	if prochain <= 0.0:
		_ajouter_remords()
		prochain = maxf(0.95, 2.25 - temps * 0.04)


func _ajouter_remords() -> void:
	var remords := REMORDS.instantiate()
	var positions := [Vector2(randf_range(50, 1230), 90), Vector2(randf_range(50, 1230), 680), Vector2(40, randf_range(120, 650)), Vector2(1240, randf_range(120, 650))]
	var positions_sures: Array[Vector2] = []
	for position_possible in positions:
		if position_possible.distance_to(joueur.position) >= 160.0:
			positions_sures.append(position_possible)
	remords.position = positions_sures.pick_random()
	remords.cible = joueur
	remords.vitesse = 80.0 + temps * 1.65
	remords.body_entered.connect(_touche.bind(remords))
	add_child(remords)


func _touche(corps: Node2D, remords: Area2D) -> void:
	if corps != joueur or not actif or invulnerable > 0.0:
		return
	remords.queue_free()
	touches += 1
	invulnerable = 1.5
	if touches >= 3:
		actif = false
		info.text = "Les remords te rattrapent... Recommence."
		await get_tree().create_timer(1.0).timeout
		get_tree().reload_current_scene()
