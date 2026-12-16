extends Interactif

@export var dialogue_id := ""
@export var drapeau_requis := ""
@export var dialogue_bloque := ""
@export var drapeau_apres := ""
@export var dialogue_apres := ""


func interagir() -> void:
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		if dialogue_bloque != "":
			await Dialogue.jouer(dialogue_bloque)
		else:
			push_warning("Dialogue de condition manquant pour " + name)
		return
	var id := dialogue_id
	if drapeau_apres != "" and GameState.a_drapeau(drapeau_apres) and dialogue_apres != "":
		id = dialogue_apres
	if id == "":
		push_warning("Dialogue manquant pour " + name)
		return
	await Dialogue.jouer(id)
