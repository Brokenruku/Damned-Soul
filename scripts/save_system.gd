extends Node

signal erreur_survenue(message: String)
signal sauvegarde_effectuee(slot: int)
signal chargement_effectue(slot: int)
signal sauvegarde_supprimee(slot: int)

const VERSION := 1
const DOSSIER := "user://sauvegardes"
const SLOT_AUTOSAVE := 0
const PREMIER_SLOT_MANUEL := 1
const DERNIER_SLOT_MANUEL := 3

var _restauration_en_cours := false
var _position_en_attente: Vector2
var _scene_attendue := ""
var _timer_autosave: Timer


func _ready() -> void:
	_ouvrir_dossier()
	_timer_autosave = Timer.new()
	_timer_autosave.one_shot = true
	_timer_autosave.wait_time = 0.35
	_timer_autosave.timeout.connect(_executer_autosauvegarde)
	add_child(_timer_autosave)
	GameState.drapeau_pose.connect(_planifier_autosauvegarde)
	GameState.objet_ajoute.connect(_planifier_autosauvegarde)


func _process(_delta: float) -> void:
	if _scene_attendue == "":
		return
	if Transition.occupe:
		return
	var scene := get_tree().current_scene
	if scene == null or scene.scene_file_path != _scene_attendue:
		return
	var joueur := scene.get_node_or_null("Joueur") as Node2D
	if joueur == null:
		return
	var camera := joueur.get_node_or_null("Camera2D") as Camera2D
	var position := _position_en_attente
	if camera:
		position.x = clampf(position.x, camera.limit_left, camera.limit_right)
		position.y = clampf(position.y, camera.limit_top, camera.limit_bottom)
	joueur.position = position
	if camera:
		camera.reset_smoothing()
		camera.force_update_scroll()
	_scene_attendue = ""
	_restauration_en_cours = false


func notifier_arrivee() -> void:
	_planifier_autosauvegarde("")


func _planifier_autosauvegarde(_nom: String = "") -> void:
	if _restauration_en_cours or _timer_autosave == null:
		return
	var scene := get_tree().current_scene
	if scene == null:
		return
	if not scene.scene_file_path.begins_with("res://scenes/lieu_"):
		return
	_timer_autosave.start()


func _executer_autosauvegarde() -> void:
	if Transition.occupe:
		_timer_autosave.start()
		return
	var scene := get_tree().current_scene
	if scene == null or not scene.scene_file_path.begins_with("res://scenes/lieu_"):
		return
	sauvegarder(SLOT_AUTOSAVE, false)


func sauvegarder(slot: int, manuel: bool = true) -> bool:
	if not _slot_valide(slot):
		_signaler_erreur("Emplacement de sauvegarde invalide.")
		return false
	_ouvrir_dossier()
	var donnees := _creer_donnees(manuel)
	if donnees.is_empty():
		_signaler_erreur("Aucune scène de monde ne peut être sauvegardée ici.")
		return false
	var chemin := _chemin(slot)
	var temporaire := chemin + ".tmp"
	var sauvegarde := chemin + ".bak"
	var dir := DirAccess.open(DOSSIER)
	if dir == null:
		_signaler_erreur("Impossible d'ouvrir le dossier des sauvegardes.")
		return false
	var fichier := FileAccess.open(temporaire, FileAccess.WRITE)
	if fichier == null:
		_signaler_erreur("Impossible d'écrire la sauvegarde temporaire.")
		return false
	fichier.store_string(JSON.stringify(donnees, "\t"))
	fichier.flush()
	fichier.close()
	if FileAccess.file_exists(sauvegarde):
		dir.remove_absolute(ProjectSettings.globalize_path(sauvegarde))
	if FileAccess.file_exists(chemin):
		if dir.copy_absolute(ProjectSettings.globalize_path(chemin), ProjectSettings.globalize_path(sauvegarde)) != OK:
			push_warning("Copie de secours de sauvegarde impossible.")
		if dir.remove_absolute(ProjectSettings.globalize_path(chemin)) != OK:
			_signaler_erreur("Impossible de remplacer la sauvegarde précédente.")
			return false
	if dir.rename_absolute(ProjectSettings.globalize_path(temporaire), ProjectSettings.globalize_path(chemin)) != OK:
		_signaler_erreur("Impossible de finaliser la sauvegarde.")
		if not FileAccess.file_exists(chemin) and FileAccess.file_exists(sauvegarde):
			dir.copy_absolute(ProjectSettings.globalize_path(sauvegarde), ProjectSettings.globalize_path(chemin))
		return false
	sauvegarde_effectuee.emit(slot)
	return true


func charger(slot: int) -> bool:
	if Transition.occupe:
		_signaler_erreur("Attendez la fin de la transition avant de charger.")
		return false
	var donnees := lire_slot(slot)
	if donnees.is_empty():
		_signaler_erreur("Cet emplacement est vide ou corrompu.")
		return false
	var scene_chemin := str(donnees.get("scene", ""))
	if not _scene_monde_valide(scene_chemin):
		_signaler_erreur("La scène enregistrée n'est pas valide.")
		return false
	_restauration_en_cours = true
	if not _appliquer_etat(donnees):
		_restauration_en_cours = false
		return false
	_scene_attendue = scene_chemin
	_position_en_attente = _position_depuis_donnees(donnees.get("position_joueur", []))
	get_tree().paused = false
	Transition.aller_vers(scene_chemin, 0.35, str(donnees.get("titre", "")))
	chargement_effectue.emit(slot)
	return true


func supprimer(slot: int) -> bool:
	if not _slot_valide(slot):
		return false
	var dir := DirAccess.open(DOSSIER)
	if dir == null:
		return false
	for suffix in ["", ".bak", ".tmp"]:
		var chemin: String = _chemin(slot) + suffix
		if FileAccess.file_exists(chemin):
			dir.remove_absolute(ProjectSettings.globalize_path(chemin))
	var supprime := not slot_existe(slot)
	if supprime:
		sauvegarde_supprimee.emit(slot)
	return supprime


func slot_existe(slot: int) -> bool:
	return not lire_slot(slot).is_empty()


func lire_slot(slot: int) -> Dictionary:
	if not _slot_valide(slot):
		return {}
	var donnees := _lire_fichier(_chemin(slot))
	if not donnees.is_empty():
		return donnees
	var secours := _lire_fichier(_chemin(slot) + ".bak")
	if not secours.is_empty():
		push_warning("La sauvegarde principale du slot %d était illisible ; la copie de secours est utilisée." % slot)
		var dir := DirAccess.open(DOSSIER)
		if dir:
			dir.remove_absolute(ProjectSettings.globalize_path(_chemin(slot)))
			dir.copy_absolute(ProjectSettings.globalize_path(_chemin(slot) + ".bak"), ProjectSettings.globalize_path(_chemin(slot)))
		return secours
	return {}


func texte_slot(slot: int) -> String:
	var donnees := lire_slot(slot)
	if donnees.is_empty():
		return "Vide"
	var titre := str(donnees.get("titre", "Damned Soul"))
	var tours := int(donnees.get("etat", {}).get("tours", 0))
	var horodatage := int(donnees.get("date_unix", 0))
	var date := Time.get_datetime_dict_from_unix_time(horodatage)
	var libelle_date := "%04d-%02d-%02d  %02d:%02d" % [date.year, date.month, date.day, date.hour, date.minute]
	return "%s  ·  Boucle %d  ·  %s" % [titre, tours + 1, libelle_date]


func _creer_donnees(manuel: bool) -> Dictionary:
	var scene := get_tree().current_scene
	if scene == null:
		return {}
	var scene_chemin := scene.scene_file_path
	if not scene_chemin.begins_with("res://scenes/lieu_"):
		scene_chemin = GameState.lieu_retour
		if not _scene_monde_valide(scene_chemin):
			return {}
	var position := Vector2.ZERO
	var joueur := scene.get_node_or_null("Joueur") as Node2D
	if joueur:
		position = joueur.position
	var titre := ""
	if scene is Lieu:
		titre = scene.titre
	elif scene_chemin == "res://scenes/lieu_1_marche.tscn":
		titre = "LES CENDRES"
	elif scene_chemin == "res://scenes/lieu_2_riviere.tscn":
		titre = "LE MARAIS DES REGRETS"
	elif scene_chemin == "res://scenes/lieu_3_colline.tscn":
		titre = "LES MARCHES DE LA LUMIÈRE"
	return {
		"version": VERSION,
		"date_unix": int(Time.get_unix_time_from_system()),
		"manuel": manuel,
		"scene": scene_chemin,
		"titre": titre,
		"position_joueur": [position.x, position.y],
		"etat": GameState.exporter_etat()
	}


func _appliquer_etat(donnees: Dictionary) -> bool:
	var etat = donnees.get("etat")
	if not etat is Dictionary:
		_signaler_erreur("Le bloc d'état de la sauvegarde est invalide.")
		return false
	return GameState.importer_etat(etat)


func _lire_fichier(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {}
	var fichier := FileAccess.open(chemin, FileAccess.READ)
	if fichier == null:
		return {}
	var contenu := fichier.get_as_text()
	fichier.close()
	var json := JSON.new()
	if json.parse(contenu) != OK:
		return {}
	var donnees = json.data
	if not donnees is Dictionary:
		return {}
	var dictionnaire := donnees as Dictionary
	if int(dictionnaire.get("version", -1)) != VERSION:
		push_warning("Version de sauvegarde non prise en charge : %s" % str(dictionnaire.get("version")))
		return {}
	if not dictionnaire.get("etat") is Dictionary or not _scene_monde_valide(str(dictionnaire.get("scene", ""))):
		return {}
	return dictionnaire


func _position_depuis_donnees(valeur) -> Vector2:
	if not valeur is Array or valeur.size() != 2:
		return Vector2.ZERO
	var x := float(valeur[0])
	var y := float(valeur[1])
	if not is_finite(x) or not is_finite(y):
		return Vector2.ZERO
	return Vector2(x, y)


func _scene_monde_valide(chemin: String) -> bool:
	return chemin.begins_with("res://scenes/lieu_") and chemin.ends_with(".tscn") and ResourceLoader.exists(chemin)


func _slot_valide(slot: int) -> bool:
	return slot >= SLOT_AUTOSAVE and slot <= DERNIER_SLOT_MANUEL


func _chemin(slot: int) -> String:
	return DOSSIER.path_join("slot_%d.json" % slot)


func _ouvrir_dossier() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))


func _signaler_erreur(message: String) -> void:
	push_warning(message)
	erreur_survenue.emit(message)
