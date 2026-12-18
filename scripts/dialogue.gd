extends CanvasLayer
## Boîte de dialogue globale (autoload « Dialogue »).
##
## Usage :
##   await Dialogue.jouer("id_du_dialogue")        # lit res://dialogues/dialogues.json
##   await Dialogue.dire("Nom", "Une réplique")    # réplique rapide, sans fichier
##
## Les répliques se modifient dans dialogues/dialogues.json, sans toucher au code.
## La langue choisie au menu (autoload Langue) ajoute par-dessus le fichier de sa langue
## (ex. dialogues_mg.json) : un dialogue absent de ce fichier reste en français.

signal dialogue_fini

const FICHIER := "res://dialogues/dialogues.json"

@export_range(0.01, 1.0, 0.01) var duree_fondu_voix := 0.12

## Vrai pendant qu'un dialogue est affiché : le joueur ne peut pas bouger.
var actif := false

var _donnees: Dictionary = {}
var _lignes: Array = []
var _index := 0
var _effets: Dictionary = {}
@onready var _panneau: PanelContainer = $Panneau
@onready var _label_nom: Label = $Panneau/Contenu/Nom
@onready var _label_texte: Label = $Panneau/Contenu/Texte
@onready var _modele_voix: AudioStreamPlayer = $Voix
var _voix: AudioStreamPlayer
var _fondu_voix: Tween
var _tween: Tween


func _ready() -> void:
	_charger()
	Langue.langue_changee.connect(func(_code: String) -> void: _charger())
	_panneau.visible = false


func jouer(id: String) -> void:
	if not _donnees.has(id):
		push_warning("Dialogue introuvable : " + id)
		return
	var d: Dictionary = _donnees[id]
	await _jouer_donnees(d.get("nom", ""), d.get("lignes", []), d)


func dire(nom: String, texte: String) -> void:
	await _jouer_donnees(nom, [texte], {})


func _jouer_donnees(nom: String, lignes: Array, effets: Dictionary) -> void:
	if actif or lignes.is_empty():
		return
	actif = true
	_lignes = lignes
	_effets = effets
	_index = 0
	_label_nom.text = nom
	_label_nom.visible = nom != ""
	_panneau.visible = true
	_afficher_ligne()
	await dialogue_fini


func _afficher_ligne() -> void:
	_arreter_voix()
	var ligne = _lignes[_index]
	var texte: String
	if ligne is String:
		texte = ligne
	elif ligne is Dictionary:
		if ligne.get("texte") is String:
			texte = ligne["texte"]
		else:
			push_error("Texte invalide pour la réplique %d du dialogue." % (_index + 1))
			texte = "[Réplique invalide]"
		if ligne.has("voix"):
			if ligne["voix"] is String and not ligne["voix"].is_empty():
				_jouer_voix(ligne["voix"])
			else:
				push_error("Chemin de voix invalide pour la réplique %d du dialogue." % (_index + 1))
	else:
		push_error("Format invalide pour la réplique %d du dialogue." % (_index + 1))
		texte = "[Réplique invalide]"
	_label_texte.text = texte
	_label_texte.visible_ratio = 0.0
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_label_texte, "visible_ratio", 1.0, maxf(0.2, texte.length() * 0.02))


func _jouer_voix(chemin: String) -> void:
	if not ResourceLoader.exists(chemin):
		push_error("Voix introuvable ou non importée : " + chemin)
		return
	var audio := ResourceLoader.load(chemin)
	if not audio is AudioStream:
		push_error("La ressource n'est pas un fichier audio : " + chemin)
		return
	_voix = _modele_voix.duplicate() as AudioStreamPlayer
	_voix.stream = audio
	_voix.volume_linear = 0.0
	_voix.autoplay = false
	add_child(_voix)
	_voix.finished.connect(_voix.queue_free)
	_voix.play()
	_fondu_voix = create_tween().bind_node(_voix)
	_fondu_voix.tween_property(_voix, "volume_linear", _modele_voix.volume_linear, duree_fondu_voix)


func _arreter_voix() -> void:
	if not is_instance_valid(_voix):
		return
	if _fondu_voix and _fondu_voix.is_valid():
		_fondu_voix.kill()
	var ancienne_voix := _voix
	_voix = null
	var fondu := create_tween().bind_node(ancienne_voix)
	fondu.tween_property(ancienne_voix, "volume_linear", 0.0, duree_fondu_voix)
	fondu.tween_callback(ancienne_voix.queue_free)


func _input(event: InputEvent) -> void:
	if not actif:
		return
	if event.is_action_pressed("interagir"):
		get_viewport().set_input_as_handled()
		if _label_texte.visible_ratio < 1.0:
			_tween.kill()
			_label_texte.visible_ratio = 1.0
		else:
			_index += 1
			if _index >= _lignes.size():
				_terminer()
			else:
				_afficher_ligne()


func _terminer() -> void:
	_arreter_voix()
	_panneau.visible = false
	actif = false
	# Effets facultatifs décrits dans le fichier JSON.
	if _effets.has("pose_drapeau"):
		GameState.poser_drapeau(str(_effets["pose_drapeau"]))
	if _effets.has("donne_objet"):
		GameState.ajouter_objet(str(_effets["donne_objet"]))
	dialogue_fini.emit()


func _charger() -> void:
	_donnees = _lire(FICHIER)
	var fichier_langue: String = Langue.fichier_dialogues()
	if fichier_langue != FICHIER:
		_donnees.merge(_lire(fichier_langue), true)


func _lire(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		push_warning("Fichier de dialogues introuvable : " + chemin)
		return {}
	var fichier := FileAccess.open(chemin, FileAccess.READ)
	var resultat = JSON.parse_string(fichier.get_as_text())
	if resultat is Dictionary:
		return resultat
	push_error(chemin + " est invalide : vérifiez les virgules et les guillemets.")
	return {}
