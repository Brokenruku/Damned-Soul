extends Node
## Musique d'ambiance (autoload « Musique »).
## lancer()          : démarre la musique en boucle (sans la relancer si elle joue déjà)
## mettre_en_pause() : la met en pause (mini-jeux)
## reprendre()       : la reprend là où elle s'était arrêtée

const FICHIER := "res://assets/sound/other/Musique.ogg"

var _lecteur := AudioStreamPlayer.new()


func _ready() -> void:
	var flux := load(FICHIER) as AudioStreamOggVorbis
	flux.loop = true
	_lecteur.stream = flux
	add_child(_lecteur)


func lancer() -> void:
	if not _lecteur.playing:
		_lecteur.play()


func mettre_en_pause() -> void:
	_lecteur.stream_paused = true


func reprendre() -> void:
	_lecteur.stream_paused = false
