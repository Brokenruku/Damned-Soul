class_name Minijeu
extends Node2D
## Classe de base de tous les minijeux.
##
## Contrat : un minijeu est une scène autonome qui hérite de cette classe et
## appelle terminer(reussi, score) quand la partie est finie.
## Le reste (enregistrement du résultat, écran de fin, retour au lieu) est géré ici.
##
## Pour tester un minijeu seul : ouvrez sa scène et lancez-la avec F6.

## Nom utilisé si aucun lieu n'a fixé GameState.minijeu_en_cours (test seul).
@export var nom_minijeu := "minijeu"

var _termine := false

func _ready() -> void:
	Musique.mettre_en_pause()


func terminer(reussi: bool, score: int) -> void:
	if _termine:
		return
	_termine = true
	var nom := GameState.minijeu_en_cours
	if nom == "":
		nom = nom_minijeu
	GameState.enregistrer_minijeu(nom, reussi, score)
	Musique.reprendre()
	_afficher_resultat(reussi, score)
	await get_tree().create_timer(1.6).timeout
	retour()


func retour() -> void:
	GameState.minijeu_en_cours = ""
	if GameState.lieu_retour != "":
		Transition.aller_vers(GameState.lieu_retour)
	else:
		get_tree().reload_current_scene()


func _afficher_resultat(reussi: bool, score: int) -> void:
	$Resultat.visible = true
	Sfx.jouer(Sfx.CLOCHES[3] if reussi else Sfx.ECHEC, -4.0, 0.0)
	$Resultat/Reussite.visible = reussi
	$Resultat/Echec.visible = not reussi
	var texte: Label = $Resultat/Texte
	if reussi:
		texte.text = "Défi réussi !"
	else:
		texte.text = "Défi raté…"
	texte.text += "\nScore : " + str(score)
