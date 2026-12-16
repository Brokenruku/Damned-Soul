extends CanvasLayer
## Changement de scène avec fondu (autoload « Transition »).
## Usage : Transition.aller_vers("res://scenes/lieu_1_marche.tscn")

## Vrai pendant le fondu : le joueur ne peut pas bouger.
var occupe := false

@onready var _rideau: ColorRect = $Rideau


func aller_vers(chemin: String, duree: float = 0.35) -> void:
	if occupe:
		return
	occupe = true
	var fermeture := create_tween()
	fermeture.tween_property(_rideau, "modulate:a", 1.0, duree)
	await fermeture.finished

	var erreur := get_tree().change_scene_to_file(chemin)
	if erreur != OK:
		push_error("Scène introuvable : " + chemin)
	await get_tree().process_frame
	await get_tree().process_frame

	var ouverture := create_tween()
	ouverture.tween_property(_rideau, "modulate:a", 0.0, duree)
	await ouverture.finished
	occupe = false
