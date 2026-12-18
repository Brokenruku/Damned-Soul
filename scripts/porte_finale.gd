extends Interactif

var occupe := false
@onready var choix: CanvasLayer = $Choix


func interagir() -> void:
	if occupe:
		return
	if not GameState.minijeu_reussi("tri"):
		await Dialogue.dire("Le Juge", "Tu ne franchiras pas cette porte sans regarder ton passé.")
		return
	occupe = true
	if not GameState.minijeu_reussi("runner"):
		GameState.controles_bloques = true
		await Dialogue.jouer("runner_intro")
		GameState.controles_bloques = false
		GameState.minijeu_en_cours = "runner"
		GameState.lieu_retour = get_tree().current_scene.scene_file_path
		Transition.aller_vers("res://scenes/minijeux/minijeu_runner.tscn")
		return
	GameState.controles_bloques = true
	if GameState.a_drapeau("flamme_partagee"):
		await Dialogue.jouer("juge_partage")
	elif GameState.a_drapeau("flamme_gardee"):
		await Dialogue.jouer("juge_garde")
	await Dialogue.jouer("juge_question")
	choix.visible = true
	$Choix/Fond/Avouer.grab_focus()


func _nier() -> void:
	choix.visible = false
	await Dialogue.jouer("fin_refus")
	choix.visible = true
	$Choix/Fond/Avouer.grab_focus()


func _avouer() -> void:
	choix.visible = false
	var scene := get_tree().current_scene
	var interface := scene.get_node_or_null("CadreLieu/Interface") if scene else null
	if interface:
		interface.visible = false
	GameState.poser_drapeau("aveu")
	await Dialogue.jouer("fin_aveu")
	await Generique.lancer(self)    
	Sfx.jouer(Sfx.REVELATION, -4.0, 0.0)
	$Vision.visible = true
	$Vision/Lumiere.modulate.a = 0.0
	var revelation := create_tween()
	revelation.tween_property($Vision/Lumiere, "modulate:a", 1.0, 0.9)
	await revelation.finished
	await Dialogue.jouer("faux_paradis")
	$Vision/Obscurite.visible = true
	$Vision/Obscurite.modulate.a = 0.0
	var extinction := create_tween()
	extinction.tween_property($Vision/Obscurite, "modulate:a", 1.0, 1.1)
	await extinction.finished
	await Dialogue.jouer("reve")
	GameState.tours += 1
	GameState.reinitialiser()
	Transition.aller_vers("res://scenes/lieu_1_marche.tscn", 0.8)
