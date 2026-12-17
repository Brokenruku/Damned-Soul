class_name Sortie
extends Area2D
## Passage vers une autre scène. Se déclenche quand le joueur entre dans la zone.
##
## destination      : scène à rejoindre (fichier .tscn)
## point_arrivee    : nom du Marker2D où apparaît le joueur dans cette scène
## drapeau_requis   : drapeau à posséder pour passer (vide = toujours ouvert)
## message_bloque   : réplique affichée quand le passage est fermé

@export_file("*.tscn") var destination := ""
@export var point_arrivee := "Depart"
@export var libelle := "Sortie"
@export var drapeau_requis := ""
@export var message_bloque := "Ce passage est fermé pour le moment."
@export var taille := Vector2(160, 160)
@export var titre_destination := ""


func _ready() -> void:
	var forme: CollisionShape2D = $Forme
	forme.shape.size = taille
	$Visuel.position = -taille / 2.0
	$Visuel.size = taille
	$Visuel/Libelle.text = libelle
	body_entered.connect(_on_body_entered)


func _on_body_entered(corps: Node2D) -> void:
	if not corps.is_in_group("joueur"):
		return
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		Dialogue.dire("", message_bloque)
		return
	if destination == "":
		Dialogue.dire("", "Ce lieu reste à construire.")
		return
	GameState.point_arrivee = point_arrivee
	Transition.aller_vers(destination, 0.35, titre_destination)
