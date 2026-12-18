extends Node

@export var force: float = 2.5
@export var duree: float = 0.18

var _camera: Camera2D
var _temps: float = 0.0
var _intensite: float = 0.0
var _duree: float = 0.0

func _ready() -> void:
	_camera = get_parent().get_node("Joueur/Camera2D")
	_camera.position_smoothing_speed = 6.0
	_camera.drag_horizontal_enabled = true
	_camera.drag_vertical_enabled = true
	_camera.drag_left_margin = 0.08
	_camera.drag_right_margin = 0.08
	_camera.drag_top_margin = 0.08
	_camera.drag_bottom_margin = 0.08
	GameState.drapeau_pose.connect(_sur_drapeau)

func _sur_drapeau(nom: String) -> void:
	if nom == "lanterne_trouvee":
		shake(force, duree)

func shake(intensite: float = 2.5, duree_tremblement: float = 0.18) -> void:
	_intensite = intensite
	_temps = maxf(duree_tremblement, 0.01)
	_duree = _temps

func _process(delta: float) -> void:
	if _temps <= 0.0:
		return
	_temps = maxf(0.0, _temps - delta)
	var intensite: float = _intensite * _temps / _duree
	_camera.offset = Vector2(randf_range(-intensite, intensite), randf_range(-intensite, intensite))
	if _temps == 0.0:
		_camera.offset = Vector2.ZERO
