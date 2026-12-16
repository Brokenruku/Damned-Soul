class_name Interactif
extends Area2D
## Objet avec lequel le joueur interagit en appuyant sur E.
## Le signal « active » permet de brancher n'importe quelle action
## (la borne d'un minijeu, par exemple).

signal active

@export var libelle := "Borne"

func _ready() -> void:
	$Indication/Nom.text = libelle


func interagir() -> void:
	active.emit()


func set_proche(valeur: bool) -> void:
	$Indication/Invite.visible = valeur
