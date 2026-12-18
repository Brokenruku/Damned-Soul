extends Node2D

@export var energie_min := 1.45
@export var energie_max := 1.95
@export var vitesse_scintillement := 7.0

@onready var lumiere: PointLight2D = $Lumiere

var _phase := randf() * TAU

func _ready() -> void:
	lumiere.enabled = true
	lumiere.blend_mode = PointLight2D.BLEND_MODE_ADD

func _process(delta: float) -> void:
	_phase = fmod(_phase + delta * vitesse_scintillement, TAU)
	var scintillement := (sin(_phase) + sin(_phase * 2.37) * 0.35) * 0.5 + 0.5
	lumiere.energy = lerpf(energie_min, energie_max, clampf(scintillement, 0.0, 1.0))
