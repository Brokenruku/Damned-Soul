extends CanvasLayer

signal ferme

@export var autoriser_sauvegarde := false

@onready var panneau: PanelContainer = $Panneau
@onready var lignes: VBoxContainer = $Panneau/Contenu/Lignes
@onready var message: Label = $Panneau/Contenu/Message


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	SaveSystem.erreur_survenue.connect(_afficher_erreur)
	SaveSystem.sauvegarde_effectuee.connect(func(_slot): actualiser())
	$Panneau/Contenu/Fermer.pressed.connect(fermer)
	actualiser()


func ouvrir(sauvegarde_autorisee: bool = false) -> void:
	autoriser_sauvegarde = sauvegarde_autorisee
	actualiser()
	visible = true
	$Panneau/Contenu/Fermer.grab_focus()


func fermer() -> void:
	visible = false
	ferme.emit()


func actualiser() -> void:
	for enfant in lignes.get_children():
		enfant.queue_free()
	for slot in range(4):
		var ligne := HBoxContainer.new()
		ligne.custom_minimum_size = Vector2(760, 56)
		var infos := Label.new()
		infos.custom_minimum_size = Vector2(500, 52)
		infos.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		infos.text = ("%s  ·  %s" % [
			"AUTOSAVE" if slot == 0 else "EMPLACEMENT %d" % slot,
			SaveSystem.texte_slot(slot)
		])
		ligne.add_child(infos)
		var charger := Button.new()
		charger.custom_minimum_size = Vector2(90, 42)
		charger.text = "CHARGER"
		charger.disabled = not SaveSystem.slot_existe(slot)
		charger.pressed.connect(_charger_slot.bind(slot))
		ligne.add_child(charger)
		if autoriser_sauvegarde:
			var sauvegarder := Button.new()
			sauvegarder.custom_minimum_size = Vector2(96, 42)
			sauvegarder.text = "SAUVER"
			sauvegarder.disabled = slot == 0 and not SaveSystem.slot_existe(0)
			sauvegarder.pressed.connect(_sauvegarder_slot.bind(slot))
			ligne.add_child(sauvegarder)
		var supprimer := Button.new()
		supprimer.custom_minimum_size = Vector2(96, 42)
		supprimer.text = "EFFACER"
		supprimer.disabled = not SaveSystem.slot_existe(slot)
		supprimer.pressed.connect(_supprimer_slot.bind(slot))
		ligne.add_child(supprimer)
		lignes.add_child(ligne)
	message.text = ""


func _charger_slot(slot: int) -> void:
	if SaveSystem.charger(slot):
		fermer()
		get_tree().paused = false


func _sauvegarder_slot(slot: int) -> void:
	if SaveSystem.sauvegarder(slot, true):
		message.text = "Sauvegarde terminée."
		actualiser()
		message.text = "Sauvegarde terminée."


func _supprimer_slot(slot: int) -> void:
	if SaveSystem.supprimer(slot):
		message.text = "Emplacement effacé."
		actualiser()
		message.text = "Emplacement effacé."


func _afficher_erreur(texte: String) -> void:
	message.text = texte
	message.modulate = Color(1.0, 0.6, 0.55)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		fermer()
