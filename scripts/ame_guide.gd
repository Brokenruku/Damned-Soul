extends Pnj


func _ready() -> void:
	if not GameState.a_drapeau("flamme_partagee"):
		queue_free()
		return
	super()
