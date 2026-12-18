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
		var style := StyleBoxFlat.new()
		style.bg_color = Color("a52a2a")   # couleur du bouton quand il est choisi
		style.set_corner_radius_all(6)
		bouton.add_theme_stylebox_override("pressed", style)
		bouton.add_theme_stylebox_override("hover_pressed", style)
		bouton.add_theme_color_override("font_pressed_color", Color.WHITE)       # couleur du texte
		bouton.add_theme_color_override("font_hover_pressed_color", Color.WHITE)
		add_child(bouton)
