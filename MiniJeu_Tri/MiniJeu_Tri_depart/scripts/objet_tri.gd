extends Node2D
# OBJET À TRIER — descend lentement ; il faut le trier avant le bas.

signal rate(objet)

## 0 = va dans le bac de gauche, 1 = va dans le bac de droite.
@export var categorie := 0
## Vitesse de descente, en pixels par seconde.
@export var vitesse := 70.0
## Hauteur au-delà de laquelle l'objet est raté.
@export var limite_basse := 540.0

var trie := false


func _process(delta):
	if trie:
		return
	position.y += vitesse * delta
	if position.y > limite_basse:
		trie = true
		rate.emit(self)


# Envoie l'objet vers un bac, puis le supprime.
func envoyer(destination):
	trie = true
	var t = create_tween()
	t.tween_property(self, "position", destination, 0.25)
	t.tween_callback(queue_free)
