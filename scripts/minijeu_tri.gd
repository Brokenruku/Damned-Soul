extends Minijeu

const PHRASES := [
	["Je l'ai laissée porter ma faute.", 1],
	["Je n'avais pas le choix.", 0],
	["J'ai eu peur de dire la vérité.", 1],
	["Ce n'était qu'un accident.", 0],
	["Je savais qu'elle serait punie.", 1],
	["Tout le monde aurait fait pareil.", 0],
	["J'ai gardé le silence pour me protéger.", 1],
	["Elle aurait dû se défendre.", 0],
	["Je l'ai abandonnée quand elle m'appelait.", 1],
	["C'était trop tard pour agir.", 0],
	["J'ai choisi de détourner les yeux.", 1],
	["Personne ne m'aurait cru.", 0],
	["J'ai préféré mon salut au sien.", 1],
	["Ce n'était pas vraiment ma faute.", 0],
	["Si je me taisais, c'était pour la protéger.", 0],
	["J'avais peur, alors je l'ai laissée seule.", 1],
	["Elle savait que je ne pouvais pas parler.", 0],
	["Je l'ai entendue m'appeler et j'ai refusé de répondre.", 1]
]

@export var couleur_succes := Color("f2d58a")
@export var couleur_echec := Color("d66a61")

var tirage: Array = []
var numero := 0
var erreurs := 0
var actif := true

@onready var phrase: Label = $Interface/Carte/Phrase
@onready var info: Label = $Interface/Info
@onready var retour_visuel: Label = $Interface/Retour


func _ready() -> void:
	_nouveau_tirage()


func _input(event: InputEvent) -> void:
	if not actif or Transition.occupe:
		return
	if event.is_action_pressed("gauche"):
		get_viewport().set_input_as_handled()
		_trier(0)
	elif event.is_action_pressed("droite"):
		get_viewport().set_input_as_handled()
		_trier(1)


func _nouveau_tirage() -> void:
	tirage = PHRASES.duplicate()
	tirage.shuffle()
	numero = 0
	erreurs = 0
	actif = true
	_afficher()


func _afficher() -> void:
	phrase.text = "« " + tirage[numero][0] + " »"
	info.text = "AVEU OU EXCUSE ?    %d / 10    ·    Erreurs : %d / 3" % [numero + 1, erreurs]


func _trier(cote: int) -> void:
	if not actif or Transition.occupe:
		return
	if cote == tirage[numero][1]:
		retour_visuel.text = "La vérité laisse une trace."
		retour_visuel.modulate = couleur_succes
	else:
		erreurs += 1
		retour_visuel.text = "Ce souvenir résiste."
		retour_visuel.modulate = couleur_echec
	numero += 1
	if erreurs >= 3:
		actif = false
		info.text = "Trois erreurs. Les souvenirs se mélangent à nouveau..."
		await get_tree().create_timer(1.5).timeout
		_nouveau_tirage()
	elif numero == 10:
		actif = false
		terminer(true, 10 - erreurs)
	else:
		_afficher()
