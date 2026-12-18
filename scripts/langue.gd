extends Node
## Langue du jeu (autoload « Langue »).
##
## Le choix se fait dans le menu principal (voir selecteur_langue.gd) et il est retenu
## entre deux parties (user://langue.cfg). Le jeu lit ensuite le bon fichier de dialogues :
##   fr -> res://dialogues/dialogues.json      (français, fichier de référence)
##   mg -> res://dialogues/dialogues_mg.json   (malgache)
## Pour ajouter une langue : une ligne dans LANGUES et un fichier de dialogues du même format.

signal langue_changee(code: String)

const LANGUES := {"fr": "Français", "mg": "Malagasy"}
const FICHIERS_DIALOGUES := {
	"fr": "res://dialogues/dialogues.json",
	"mg": "res://dialogues/dialogues_mg.json",
}
const SAUVEGARDE := "user://langue.cfg"

var code := "fr"


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SAUVEGARDE) == OK:
		var lu := str(config.get_value("jeu", "langue", "fr"))
		if LANGUES.has(lu):
			code = lu


func definir(nouveau: String) -> void:
	if not LANGUES.has(nouveau) or nouveau == code:
		return
	code = nouveau
	var config := ConfigFile.new()
	config.set_value("jeu", "langue", code)
	config.save(SAUVEGARDE)
	langue_changee.emit(code)


func fichier_dialogues() -> String:
	return FICHIERS_DIALOGUES[code]
