extends Minijeu

const REMORDS := preload("res://prefabs/minijeux/esquive/remords.tscn")
const DUREE := 32.0
const BLESSURES_MAX := 3

@export_range(1, 20, 1) var maximum_remords := 9
@export_range(160.0, 500.0, 10.0) var distance_apparition := 260.0
@export_range(0.0, 10.0, 0.5) var debut_ruees := 2.0

@onready var joueur: CharacterBody2D = $Joueur
@onready var info: Label = $Interface/Info
@onready var cinematic_drums: AudioStreamPlayer = $cinematic_drums
var temps := 0.0
var prochain := 0.8
var touches := 0
var invulnerable := 0.0
var actif := true
var attaquants: Array[CharacterBody2D] = []

var _couche_vie: CanvasLayer
var _barre_vie: ProgressBar
var _tween_vie: Tween
var _coeur: AudioStreamPlayer


func _ready() -> void:
	super._ready()

	if is_instance_valid(info):
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_couche_vie = CanvasLayer.new()
	_couche_vie.name = "CoucheVie"
	_couche_vie.layer = 10
	add_child(_couche_vie)

	_barre_vie = ProgressBar.new()
	_barre_vie.name = "BarreVie"
	_barre_vie.min_value = 0.0
	_barre_vie.max_value = float(BLESSURES_MAX)
	_barre_vie.value = float(BLESSURES_MAX)
	_barre_vie.step = 0.01
	_barre_vie.show_percentage = false
	_barre_vie.position = Vector2(24, 20)
	_barre_vie.size = Vector2(220, 20)

	var style_cinematic_drums := StyleBoxFlat.new()
	style_cinematic_drums.bg_color = Color(0.18, 0.05, 0.05, 0.85)
	style_cinematic_drums.set_corner_radius_all(4)

	var remplissage := StyleBoxFlat.new()
	remplissage.bg_color = Color(0.82, 0.14, 0.14, 1.0)
	remplissage.set_corner_radius_all(4)

	_barre_vie.add_theme_stylebox_override("background", style_cinematic_drums)
	_barre_vie.add_theme_stylebox_override("fill", remplissage)
	_couche_vie.add_child(_barre_vie)
	
	_coeur = AudioStreamPlayer.new()
	_coeur.stream = preload("res://assets/sound/effects/ambiance/heartbeat.ogg")
	_coeur.volume_db = -6.0
	_coeur.finished.connect(_coeur.play)
	add_child(_coeur)


func _animer_vie(nouvelle_vie: float) -> void:
	if not is_instance_valid(_barre_vie):
		return
	var degat := nouvelle_vie < _barre_vie.value
	if _tween_vie and _tween_vie.is_running():
		_tween_vie.kill()

	_tween_vie = create_tween()
	_tween_vie.set_parallel(true)
	_tween_vie.tween_property(_barre_vie, "value", maxf(0.0, nouvelle_vie), 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	if degat:
		_barre_vie.modulate = Color(1.35, 0.45, 0.45, 1.0)
		_tween_vie.tween_property(_barre_vie, "modulate", Color.WHITE, 0.35)
		var pos_base := _barre_vie.position
		_barre_vie.position = pos_base + Vector2(8, 0)
		_tween_vie.tween_property(_barre_vie, "position", pos_base, 0.22).set_trans(Tween.TRANS_ELASTIC)


func _process(delta: float) -> void:
	if not actif or Transition.occupe:
		return
	temps += delta
	invulnerable = maxf(0.0, invulnerable - delta)
	joueur.modulate.a = 0.45 if invulnerable > 0.0 else 1.0
	joueur.position = joueur.position.clamp(Vector2(50, 105), Vector2(1230, 675))
	info.text = "FUIS LES REMORDS   ·   %02d s\nFlèches ou ZQSD pour se déplacer" % ceili(maxf(0.0, DUREE - temps))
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
	if joueur.has_method("jouer_gong"):
		joueur.jouer_gong()
	touches += 1
	if touches == BLESSURES_MAX - 1 and not _coeur.playing:
		_coeur.play()
	invulnerable = 1.2
	_animer_vie(float(BLESSURES_MAX - touches))
	if touches >= BLESSURES_MAX:
		actif = false
		info.text = "Les remords te rattrapent... Recommence."
		await get_tree().create_timer(1.0).timeout
		Transition.aller_vers(scene_file_path)
