extends Node
# RÈGLES — TRI
# Flèche gauche : l'objet le plus bas part dans le bac A.
# Flèche droite : il part dans le bac B.
# Bon bac : +1 point. Mauvais bac ou objet arrivé en bas : une vie en moins.

@export var objet_a: PackedScene
@export var objet_b: PackedScene
## Délai entre deux apparitions : au départ, puis au minimum.
@export var delai_depart := 1.6
@export var delai_min := 0.6
## Vitesse de descente au départ, puis gain à chaque apparition.
@export var vitesse_depart := 70.0
@export var gain_vitesse := 3.0
@export var positions_fixes := [
	Vector2(500,480), 
	Vector2(600,480),
	Vector2(700,480),
	Vector2(800,480),
	Vector2(900,480),
	
]
@onready var main = get_parent()
var vitesse := 0.0
# Objets pas encore triés, du plus ancien (le plus bas) au plus récent.
var file := []




func _ready():
	vitesse = vitesse_depart

	faire_apparaitre()
	faire_apparaitre()
	faire_apparaitre()
	faire_apparaitre()
	faire_apparaitre()
	
	
func mettre_a_jour_positions():
	for i in range(file.size()):
		file[i].position = positions_fixes[i]

func _process(_delta):
	if Input.is_action_just_pressed("ui_left"):
		trier(0)
	if Input.is_action_just_pressed("ui_right"):
		trier(1)


func faire_apparaitre():
	if file.size() >= 5:
		return
	var categorie = randi() % 2
	var e = (objet_a if categorie == 0 else objet_b).instantiate()
	var index = file.size()
	e.position = positions_fixes[index]
	e.vitesse = 0
	e.rate.connect(_on_rate)
	main.get_node("Elements").add_child(e)
	file.append(e)
	vitesse += gain_vitesse


func trier(cote):
	if file.is_empty():
		return
	var e = file.pop_front()
	var bac = main.get_node("BacA" if cote == 0 else "BacB")
	e.envoyer(bac.position)
	if e.categorie == cote:
		main.gagner(1, bac.position)
	else:
		main.perdre_vie(bac.position)
	mettre_a_jour_positions()
	faire_apparaitre()
	

func _on_rate(e):
	file.erase(e)
	main.perdre_vie(e.position)
	e.queue_free()
