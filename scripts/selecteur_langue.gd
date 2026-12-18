extends HBoxContainer
## Deux boutons « Français » / « Malagasy » dans le menu principal.
## Le choix est mémorisé par l'autoload Langue et sert pour tous les dialogues du jeu.


func _ready() -> void:
	add_theme_constant_override("separation", 12)
	var groupe := ButtonGroup.new()
	for lang in Langue.LANGUES:
		var bouton := Button.new()
		bouton.text = Langue.LANGUES[lang]
		bouton.toggle_mode = true
		bouton.button_group = groupe
		bouton.button_pressed = lang == Langue.code
		bouton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bouton.add_theme_font_size_override("font_size", 24)
		bouton.pressed.connect(Langue.definir.bind(lang))
		add_child(bouton)
