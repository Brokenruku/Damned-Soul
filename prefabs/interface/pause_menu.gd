extends CanvasLayer

@onready var panneau: Control = $Fond
@onready var menu: CanvasLayer = $MenuSauvegarde
@onready var bouton_pause: Button = $BoutonPause


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = true
	panneau.visible = false
	bouton_pause.visible = false
	bouton_pause.pressed.connect(_ouvrir)
	$Fond/Panneau/Contenu/Reprendre.pressed.connect(_reprendre)
	$Fond/Panneau/Contenu/Sauvegardes.pressed.connect(func():
		menu.ouvrir(true)
	)
	$Fond/Panneau/Contenu/MenuPrincipal.pressed.connect(_retour_menu)
	SaveSystem.chargement_effectue.connect(func(_slot):
		_reprendre()
	)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not menu.visible:
		var scene := get_tree().current_scene
		if not _scene_jouable(scene) or Transition.occupe:
			return
		get_viewport().set_input_as_handled()
		if panneau.visible:
			_reprendre()
		else:
			_ouvrir()


func _ouvrir() -> void:
	var scene := get_tree().current_scene
	if not _scene_jouable(scene) or Transition.occupe:
		return
	panneau.visible = true
	bouton_pause.visible = false
	$Fond/Panneau/Contenu/Sauvegardes.visible = scene.scene_file_path.begins_with("res://scenes/lieu_")
	get_tree().paused = true
	$Fond/Panneau/Contenu/Reprendre.grab_focus()


func _reprendre() -> void:
	menu.visible = false
	panneau.visible = false
	get_tree().paused = false
	_actualiser_bouton()


func _retour_menu() -> void:
	panneau.visible = false
	menu.visible = false
	get_tree().paused = false
	GameState.controles_bloques = false
	Transition.aller_vers("res://scenes/MainMenu.tscn", 0.35, "")


func _process(_delta: float) -> void:
	_actualiser_bouton()


func _actualiser_bouton() -> void:
	var scene := get_tree().current_scene
	bouton_pause.visible = _scene_jouable(scene) and not panneau.visible and not menu.visible and not Transition.occupe and not Dialogue.actif and not GameState.controles_bloques


func _scene_jouable(scene: Node) -> bool:
	if scene == null:
		return false
	return scene.scene_file_path.begins_with("res://scenes/lieu_") or scene.scene_file_path.begins_with("res://scenes/minijeux/")
