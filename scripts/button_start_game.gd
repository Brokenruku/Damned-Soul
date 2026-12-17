extends Button

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	# À la fin de DamnedSoulIntro.ogg, la musique d'ambiance démarre.
	var intro: AudioStreamPlayer2D = owner.get_node("AudioStreamPlayer2D")
	intro.finished.connect(Musique.lancer)


func _on_pressed() -> void:
	# Si on clique avant la fin de l'intro, la musique démarre quand même.
	Musique.lancer()
	GameState.reinitialiser()
	GameState.tours = 0
	Transition.aller_vers("res://scenes/lieu_1_marche.tscn")


func _on_mouse_entered() -> void:
	animated_sprite_2d.visible = true


func _on_mouse_exited() -> void:
	animated_sprite_2d.visible = false
