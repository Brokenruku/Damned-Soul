extends CanvasLayer
## Changement de scène avec fondu (autoload « Transition »).
## Usage : Transition.aller_vers("res://scenes/lieu_2_riviere.tscn", 0.35, "LE MARAIS")

## Vrai pendant le fondu : le joueur ne peut pas bouger.
var occupe := false

## Temps pendant lequel le nom du lieu reste affiché.
@export_range(0.5, 5.0, 0.1) var duree_titre := 1.6

@onready var _rideau: ColorRect = $Rideau
@onready var _titre: Label = $Titre


func aller_vers(chemin: String, duree: float = 0.35, titre: String = "LES CENDRES") -> void:
	if occupe:
		return
	occupe = true
	var fermeture := create_tween()
	fermeture.tween_property(_rideau, "modulate:a", 1.0, duree)
	await fermeture.finished

	if titre != "":
		_titre.text = titre
		var apparition := create_tween()
		apparition.tween_property(_titre, "modulate:a", 1.0, 0.5)
		await apparition.finished
		await get_tree().create_timer(duree_titre).timeout

	var erreur := get_tree().change_scene_to_file(chemin)
	if erreur != OK:
		push_error("Scène introuvable : " + chemin)
	await get_tree().process_frame
	await get_tree().process_frame

	var ouverture := create_tween().set_parallel(true)
	ouverture.tween_property(_rideau, "modulate:a", 0.0, duree)
	ouverture.tween_property(_titre, "modulate:a", 0.0, duree)
	await ouverture.finished
	occupe = false
