extends Button

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	if owner:
		var intro := owner.find_child("*AudioStreamPlayer*", true, false)
		if intro and intro.has_signal("finished"):
			intro.finished.connect(Musique.lancer)

func _on_pressed() -> void:
	Musique.lancer()
	GameState.reinitialiser()
	GameState.tours = 0
	Transition.aller_vers("res://scenes/lieu_1_marche.tscn")

func _on_mouse_entered() -> void:
	animated_sprite_2d.visible = true

func _on_mouse_exited() -> void:
	animated_sprite_2d.visible = false
