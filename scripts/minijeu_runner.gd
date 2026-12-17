extends Minijeu

const JOUEUR_SOL := 580.0
const TOTAL_BONUS := 10
const BONUS_REQUIS := 6
const OBSTACLES := [
	preload("res://prefabs/minijeux/runner/runner_obstacle_sol.tscn"),
	preload("res://prefabs/minijeux/runner/runner_obstacle_haut.tscn")
]
const BONUS := preload("res://prefabs/minijeux/runner/runner_bonus.tscn")

@export_range(0.0, 1.0, 0.05) var acceleration_demon_par_eclat := 0.15
@export_range(0.0, 1.0, 0.05) var agrandissement_demon_par_blessure := 0.15
@export_range(0.1, 2.0, 0.05) var duree_agrandissement_demon := 0.35

@onready var joueur: Area2D = $Joueur
@onready var demon: Node2D = $Demon
@onready var sprite_demon: AnimatedSprite2D = $Demon/AnimatedSprite2D
@onready var taille_demon_initiale: Vector2 = demon.scale
@onready var elements: Node2D = $Elements
@onready var lumiere: TextureRect = $Lumiere
@onready var info: Label = $Interface/Info
@onready var vie_demon: ProgressBar = $Interface/VieDemon
@onready var message: Label = $Interface/Message

var generes := 0
var resolus := 0
var collectes := 0
var blessures := 0
var prochain := 1.5
var vitesse := 320.0
var fin_en_cours := false
var temps := 0.0
var agrandissement: Tween


func _ready() -> void:
	sprite_demon.animation_finished.connect(_animation_demon_terminee)
	_vol_demon()
	_actualiser_interface()


func _physics_process(delta: float) -> void:
	if _termine or fin_en_cours or Transition.occupe:
		return
	temps += delta
	demon.position.y = JOUEUR_SOL + sin(temps * 6.0) * 5.0
	for trace in $Traces.get_children():
		trace.position.x -= vitesse * delta
		if trace.position.x < -160.0:
			trace.position.x += 1600.0
	prochain -= delta
	if prochain <= 0.0 and generes < TOTAL_BONUS:
		_generer_sequence()
		prochain = randf_range(2.8, 3.2)


func _generer_sequence() -> void:
	generes += 1
	vitesse = 320.0 + (generes - 1) * 4.0
	var type_obstacle := randi_range(0, 1)
	var distance_bonus := randf_range(95.0, 120.0) if type_obstacle == 0 else randf_range(175.0, 205.0)
	_placer(OBSTACLES[type_obstacle], Vector2(1320, JOUEUR_SOL), vitesse)
	_placer(BONUS, Vector2(1320 + distance_bonus, JOUEUR_SOL - randf_range(100.0, 130.0)), vitesse)
	if randf() < 0.75:
		var type_suivant := randi_range(0, 1)
		_placer(OBSTACLES[type_suivant], Vector2(1320 + distance_bonus + randf_range(320.0, 370.0), JOUEUR_SOL), vitesse)
	_actualiser_interface()


func _placer(scene: PackedScene, position_element: Vector2, vitesse_element: float) -> void:
	var element: Area2D = scene.instantiate()
	element.position = position_element
	element.vitesse = vitesse_element
	element.limite = joueur.position.x - 65.0 if element.bonus else -80.0
	element.touche.connect(_sur_touche)
	element.depasse.connect(_sur_depasse)
	elements.add_child(element)


func _sur_touche(element: Area2D) -> void:
	if _termine or fin_en_cours:
		return
	if element.bonus:
		collectes += 1
		resolus += 1
		message.text = "Un éclat consume le démon."
		_actualiser_interface()
		if collectes >= BONUS_REQUIS:
			_finir(true)
			return
		_reaction_demon(&"hurt")
		_verifier_fin()
	else:
		blessures += 1
		message.text = "La bête te lacère !"
		demon.position.x = 80.0 + blessures * 25.0
		_agrandir_demon()
		_reaction_demon(&"attack")
		_actualiser_interface()
		if blessures >= 3:
			_finir(false)


func _sur_depasse(element: Area2D) -> void:
	if _termine or fin_en_cours or not element.bonus:
		return
	resolus += 1
	message.text = "Un éclat t'échappe."
	_actualiser_interface()
	_verifier_fin()


func _verifier_fin() -> void:
	if resolus >= TOTAL_BONUS:
		_finir(false)


func _actualiser_interface() -> void:
	info.text = "ÉCLATS %d / %d    ·    APPARUS %d / %d    ·    BLESSURES %d / 3" % [collectes, BONUS_REQUIS, generes, TOTAL_BONUS, blessures]
	vie_demon.value = BONUS_REQUIS - collectes
	lumiere.modulate.a = 0.12 + 0.88 * float(collectes) / BONUS_REQUIS


func _vol_demon() -> void:
	sprite_demon.speed_scale = 1.0 + collectes * acceleration_demon_par_eclat
	sprite_demon.play("default")


func _reaction_demon(nom: StringName) -> void:
	sprite_demon.stop()
	sprite_demon.speed_scale = 1.0
	sprite_demon.play(nom)


func _animation_demon_terminee() -> void:
	if not fin_en_cours and sprite_demon.animation in [&"hurt", &"attack"]:
		_vol_demon()


func _agrandir_demon() -> void:
	if agrandissement and agrandissement.is_running():
		agrandissement.kill()
	agrandissement = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	agrandissement.tween_property(demon, "scale", taille_demon_initiale * (1.0 + blessures * agrandissement_demon_par_blessure), duree_agrandissement_demon)


func _finir(reussi: bool) -> void:
	if fin_en_cours or _termine:
		return
	fin_en_cours = true
	joueur.actif = false
	for element in elements.get_children():
		element.actif = false
	if reussi:
		message.text = "Le démon se consume. La porte apparaît."
		_reaction_demon(&"death")
		await sprite_demon.animation_finished
		var disparition := create_tween().set_parallel(true)
		disparition.tween_property(demon, "modulate:a", 0.0, 0.8)
		disparition.tween_property(demon, "position:x", -100.0, 0.8)
		await disparition.finished
	else:
		message.text = "La lumière s'éteint. La bête te rattrape."
		if sprite_demon.animation == &"attack" and sprite_demon.is_playing():
			await sprite_demon.animation_finished
		else:
			await get_tree().create_timer(0.8).timeout
	terminer(reussi, collectes)
