class_name Lieu
extends Node2D
## Scène de base d'un lieu ; ses dimensions sont définies dans sa scène.
## Chaque lieu du jeu est une scène qui utilise ce script.
##
## Le script gère :
##   - le placement du joueur sur le bon repère à l'arrivée ;
##   - le dialogue d'arrivée (joué une seule fois) ;
##   - le lancement du minijeu avec une borne ;
##   - une petite barre d'information (titre du lieu et objets).
##
## Repères attendus dans la scène (noeuds nommés) :
##   Joueur  : instance de joueur.tscn
##   Depart  : Marker2D, position par défaut du joueur
##   Borne   : (facultatif) Interactif pour relancer le minijeu

@export var nom_lieu := "lieu"
@export var titre := "Lieu"
@export var couleur_fond := Color("F3EFE6")
@export var dialogue_arrivee := ""
@export var dialogue_victoire := ""
@export_file("*.tscn") var minijeu_scene := ""
@export var minijeu_nom := ""
@export var drapeaux_minijeu_requis := PackedStringArray()
@export_multiline var message_minijeu_bloque := "Il reste des souvenirs à découvrir."
@export_multiline var objectif_initial := ""
@export var drapeaux_objectif := PackedStringArray()
@export_multiline var objectif_suivant := ""
@export var drapeau_objectif_final := ""
@export_multiline var objectif_final := ""
@onready var _label_hud: Label = $CadreLieu/Interface/Info
@onready var _label_objectif: Label = $CadreLieu/Interface/Objectif


func _ready() -> void:
	Musique.lancer()
	RenderingServer.set_default_clear_color(couleur_fond)
	_maj_hud()
	_maj_objectif()
	_placer_joueur()
	SaveSystem.notifier_arrivee()
	if has_node("Borne"):
		get_node("Borne").active.connect(lancer_minijeu)
	GameState.objet_ajoute.connect(_on_objet_ajoute)
	GameState.drapeau_pose.connect(_on_drapeau_pose)
	_sequence_arrivee()


func _sequence_arrivee() -> void:
	# Attend la fin du fondu d'ouverture avant de commencer.
	var arbre := get_tree()
	await arbre.process_frame
	if arbre.current_scene != self:
		return
	while Transition.occupe:
		await arbre.process_frame
		if arbre.current_scene != self:
			return
	if dialogue_arrivee != "" and not GameState.a_drapeau("vu_" + nom_lieu):
		GameState.poser_drapeau("vu_" + nom_lieu)
		var id := dialogue_arrivee
		if nom_lieu == "cendres" and GameState.tours > 0:
			id = "cendres_boucle"
		await Dialogue.jouer(id)
	if dialogue_victoire != "" and GameState.minijeu_reussi(minijeu_nom) and not GameState.a_drapeau("victoire_vue_" + minijeu_nom):
		GameState.poser_drapeau("victoire_vue_" + minijeu_nom)
		await Dialogue.jouer(dialogue_victoire)


## Lance le minijeu du lieu (appelée à l'arrivée ou par la borne).
func lancer_minijeu() -> void:
	if minijeu_scene == "" or Dialogue.actif or Transition.occupe:
		return
	if GameState.minijeu_reussi(minijeu_nom):
		Dialogue.dire("", "Ce défi est déjà réussi.")
		return
	for drapeau in drapeaux_minijeu_requis:
		if not GameState.a_drapeau(drapeau):
			Dialogue.dire("", message_minijeu_bloque)
			return
	GameState.minijeu_en_cours = minijeu_nom
	GameState.lieu_retour = scene_file_path
	Transition.aller_vers(minijeu_scene)


func _placer_joueur() -> void:
	var joueur := get_node_or_null("Joueur")
	if joueur == null:
		push_warning("Aucun noeud « Joueur » dans ce lieu.")
		return
	var repere := GameState.point_arrivee
	if repere != "" and has_node(repere):
		joueur.position = get_node(repere).position
	elif has_node("Depart"):
		joueur.position = get_node("Depart").position
	GameState.point_arrivee = ""


func _maj_hud() -> void:
	var objets := ", ".join(PackedStringArray(GameState.inventaire))
	var texte := titre
	if objets != "":
		texte += "   |   " + objets
	_label_hud.text = texte


func _on_objet_ajoute(_nom: String) -> void:
	_maj_hud()


func _on_drapeau_pose(_nom: String) -> void:
	_maj_objectif()


func _maj_objectif() -> void:
	var texte := objectif_initial
	if drapeau_objectif_final != "" and GameState.a_drapeau(drapeau_objectif_final):
		texte = objectif_final
	elif not drapeaux_objectif.is_empty():
		var nombre := 0
		for drapeau in drapeaux_objectif:
			if GameState.a_drapeau(drapeau):
				nombre += 1
		if nombre == drapeaux_objectif.size():
			texte = objectif_suivant
		elif drapeaux_objectif.size() > 1:
			texte += "  (%d / %d)" % [nombre, drapeaux_objectif.size()]
	_label_objectif.text = texte
	_label_objectif.visible = texte != ""
