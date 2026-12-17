extends Minijeu

const REMORDS := preload("res://prefabs/minijeux/esquive/remords.tscn")
const DUREE := 32.0
const BLESSURES_MAX := 2

@export_range(1, 20, 1) var maximum_remords := 9
@export_range(160.0, 500.0, 10.0) var distance_apparition := 260.0
@export_range(0.0, 10.0, 0.5) var debut_ruees := 2.0

@onready var joueur: CharacterBody2D = $Joueur
@onready var info: Label = $Interface/Info
var temps := 0.0
var prochain := 0.8
var touches := 0
var invulnerable := 0.0
var actif := true
var attaquants: Array[CharacterBody2D] = []


func _process(delta: float) -> void:
	if not actif or Transition.occupe:
		return
	temps += delta
	invulnerable = maxf(0.0, invulnerable - delta)
	joueur.modulate.a = 0.45 if invulnerable > 0.0 else 1.0
	joueur.position = joueur.position.clamp(Vector2(50, 105), Vector2(1230, 675))
	info.text = "FUIS LES REMORDS   ·   %02d s   ·   Blessures %d / %d\nFlèches ou ZQSD pour se déplacer" % [ceili(maxf(0.0, DUREE - temps)), touches, BLESSURES_MAX]
	if temps >= DUREE:
		actif = false
		terminer(true, BLESSURES_MAX - touches)
		return
	prochain -= delta
	if prochain <= 0.0:
		_ajouter_remords()
		prochain = maxf(0.4, 0.9 - temps * 0.02)


func _ajouter_remords() -> void:
	var nombre := 0
	for autre in get_tree().get_nodes_in_group("remords"):
		if is_instance_valid(autre) and not autre.is_queued_for_deletion():
			nombre += 1
	if nombre >= maximum_remords:
		return
	var remords := REMORDS.instantiate()
	var positions := [Vector2(randf_range(50, 1230), 90), Vector2(randf_range(50, 1230), 680), Vector2(40, randf_range(120, 650)), Vector2(1240, randf_range(120, 650))]
	var positions_sures: Array[Vector2] = []
	for position_possible in positions:
		if position_possible.distance_to(joueur.position) < distance_apparition:
			continue
		var libre := true
		for autre in get_tree().get_nodes_in_group("remords"):
			if is_instance_valid(autre) and not autre.is_queued_for_deletion() and autre.position.distance_to(position_possible) < 80.0:
				libre = false
				break
		if libre:
			positions_sures.append(position_possible)
	if positions_sures.is_empty():
		remords.free()
		return
	remords.position = positions_sures.pick_random()
	remords.cible = joueur
	remords.vitesse = 115.0 + temps * 1.6
	remords.get_node("Degats").body_entered.connect(_touche.bind(remords))
	add_child(remords)


func demander_ruee(remords: CharacterBody2D) -> bool:
	if not actif or temps < debut_ruees or invulnerable > 0.0:
		return false
	for index in range(attaquants.size() - 1, -1, -1):
		var attaquant := attaquants[index]
		if not is_instance_valid(attaquant) or attaquant.is_queued_for_deletion():
			attaquants.remove_at(index)
	if attaquants.size() >= 2:
		return false
	attaquants.append(remords)
	return true


func terminer_ruee(remords: CharacterBody2D) -> void:
	attaquants.erase(remords)


func _touche(corps: Node2D, remords: CharacterBody2D) -> void:
	if corps != joueur or not actif or invulnerable > 0.0 or remords.is_queued_for_deletion() or remords.etat == remords.Etat.RECUPERATION:
		return
	remords.toucher_joueur()
	touches += 1
	invulnerable = 1.2
	if touches >= BLESSURES_MAX:
		actif = false
		info.text = "Les remords te rattrapent... Recommence."
		await get_tree().create_timer(1.0).timeout
		get_tree().reload_current_scene()
