extends Button


func _on_pressed() -> void:
	GameState.reinitialiser()
	GameState.tours = 0
	Transition.aller_vers("res://scenes/lieu_1_marche.tscn")
