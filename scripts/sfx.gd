extends Node
## Autoload « Sfx » : effets courts avec variation de hauteur.

const E := "res://assets/sound/effects/"
const A := "res://assets/sound/effects/ambiance/"
const P := "res://assets/sound/effects/pas/"

const CLOCHES := [
	preload(E + "bell_ding1.wav"), preload(E + "bell_ding2.wav"),
	preload(E + "bell_ding3.wav"), preload(E + "bell_ding4.wav"),
]
const CLOCHE_DOUCE := preload(E + "pleasing-bell.wav")
const GONG := preload(E + "gong.wav")
const FANTOME := preload(E + "ghost.wav")

# Les 5 « dark ambiences » servent de stings. Écoute-les et échange si besoin.
const REVELATION := preload(A + "ambience-1.wav")
const ECHEC := preload(A + "ambience-2.wav")
const FAUX := preload(A + "ambience-3.wav")
const ALERTE := preload(A + "ambience-4.wav")

const PAS := {
	"cendres": [preload(P + "gravel.ogg"), preload(P + "leaves01.ogg"), preload(P + "leaves02.ogg")],
	"marais": [preload(P + "mud02.ogg")],
	"marches": [preload(P + "stone01.ogg")],
}

const NB_LECTEURS := 12
var _lecteurs: Array[AudioStreamPlayer] = []
var _index := 0


func _ready() -> void:
	for i in NB_LECTEURS:
		var lecteur := AudioStreamPlayer.new()
		add_child(lecteur)
		_lecteurs.append(lecteur)


func jouer(flux: AudioStream, volume_db := 0.0, variation := 0.06) -> void:
	var lecteur := _lecteurs[_index]
	_index = (_index + 1) % NB_LECTEURS
	lecteur.stream = flux
	lecteur.volume_db = volume_db
	lecteur.pitch_scale = 1.0 + randf_range(-variation, variation)
	lecteur.play()


func pas(surface: String) -> void:
	var liste: Array = PAS.get(surface, PAS["cendres"])
	jouer(liste.pick_random(), -14.0, 0.1)
