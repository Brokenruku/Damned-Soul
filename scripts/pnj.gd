class_name Pnj
extends Interactif
## Personnage non joueur. Une pression sur E lance son dialogue.
##
## dialogue_id    : dialogue joué par défaut (identifiant dans dialogues.json)
## dialogue_apres : dialogue joué quand le drapeau « drapeau_apres » est posé
##                  (par exemple après la réussite d'un minijeu)

@export var nom_affiche := "PNJ"
@export var dialogue_id := ""
@export var dialogue_apres := ""
@export var drapeau_apres := ""
@export var dialogues_conditionnels: Dictionary = {}
@export var couleur := Color("6e6a75")


func _ready() -> void:
	super()
	$Indication/Nom.text = nom_affiche
	$Silhouette.modulate = couleur


func interagir() -> void:
	var id := dialogue_id
	if dialogue_apres != "" and GameState.a_drapeau(drapeau_apres):
		id = dialogue_apres
	for drapeau in dialogues_conditionnels:
		if GameState.a_drapeau(str(drapeau)):
			id = str(dialogues_conditionnels[drapeau])
			break
	if id != "":
		await Dialogue.jouer(id)
