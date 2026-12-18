extends Node

@export var zoom_base := Vector2(0.95, 0.95)
@export var smoothing_speed := 6.0
@export var drag_margin := 0.15
@export var mouse_parallax_amount := 8.0
@export var mouse_parallax_smoothing := 5.0

var _camera: Camera2D
var _shake_strength := 0.0
var _shake_duration := 0.0
var _shake_time := 0.0
var _mouse_offset := Vector2.ZERO
var _zoom_punch_offset := Vector2.ZERO
var _focus_offset := Vector2.ZERO
var _tween_zoom: Tween
var _tween_focus: Tween


func _ready() -> void:
	_camera = get_parent().get_node_or_null("Joueur/Camera2D")
	if _camera == null:
		_camera = get_node_or_null("Camera2D")
	if _camera == null:
		return
	_camera.position_smoothing_enabled = true
	_camera.position_smoothing_speed = smoothing_speed
	_camera.drag_horizontal_enabled = true
	_camera.drag_vertical_enabled = true
	_camera.drag_left_margin = drag_margin
	_camera.drag_right_margin = drag_margin
	_camera.drag_top_margin = drag_margin
	_camera.drag_bottom_margin = drag_margin
	_camera.zoom = zoom_base
	GameState.drapeau_pose.connect(_on_drapeau_pose)


func _on_drapeau_pose(nom: String) -> void:
	if nom in ["souvenir_ruban", "souvenir_voix", "indice_excuse", "indice_aveu"]:
		shake(3.0, 0.25)
		zoom_punch(0.03, 0.28)
	elif nom == "minijeu_tri_reussi":
		shake(4.0, 0.35)
		zoom_punch(0.05, 0.32)


func micro_parallaxe_souris(delta: float, amount: float = mouse_parallax_amount, smoothing: float = mouse_parallax_smoothing) -> Vector2:
	if _camera == null:
		return Vector2.ZERO
	var viewport := get_viewport()
	if viewport == null:
		return Vector2.ZERO
	var size := viewport.get_visible_rect().size
	if size.x <= 0.0 or size.y <= 0.0:
		return Vector2.ZERO
	var norm := (viewport.get_mouse_position() / size - Vector2(0.5, 0.5)) * 2.0
	var target := norm.clamp(Vector2(-1, -1), Vector2(1, 1)) * amount
	_mouse_offset = _mouse_offset.lerp(target, clampf(delta * smoothing, 0.0, 1.0))
	return _mouse_offset


func shake(strength: float, duration: float) -> void:
	_shake_strength = strength
	_shake_duration = maxf(duration, 0.01)
	_shake_time = _shake_duration


func zoom_punch(amount: float, duration: float) -> void:
	if _camera == null:
		return
	if _tween_zoom and _tween_zoom.is_running():
		_tween_zoom.kill()
	_zoom_punch_offset = Vector2(amount, amount)
	_tween_zoom = create_tween().bind_node(self).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween_zoom.tween_property(self, "_zoom_punch_offset", Vector2.ZERO, maxf(duration, 0.05))


func focus_on(target: Vector2, duration: float) -> void:
	if _camera == null:
		return
	if _tween_focus and _tween_focus.is_running():
		_tween_focus.kill()
	var delta_pos := target - _camera.global_position
	_tween_focus = create_tween().bind_node(self).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween_focus.tween_property(self, "_focus_offset", delta_pos, maxf(duration * 0.5, 0.05))
	_tween_focus.tween_property(self, "_focus_offset", Vector2.ZERO, maxf(duration * 0.5, 0.05))


func _process(delta: float) -> void:
	if _camera == null:
		return
	var shake_offset := Vector2.ZERO
	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		var t := _shake_time / _shake_duration
		var current := _shake_strength * (t * t)
		shake_offset = Vector2(randf_range(-current, current), randf_range(-current, current))
	var mouse_off := micro_parallaxe_souris(delta)
	_camera.offset = mouse_off + shake_offset + _focus_offset
	_camera.zoom = zoom_base + _zoom_punch_offset
