class_name Generique
extends CanvasLayer
## Générique de fin : le texte défile sur un fond noir.
## Lancé depuis porte_finale.gd, juste avant le retournement (la vision du faux paradis) :
##     await Generique.lancer(self)
## Maintenir E / Espace / Entrée accélère le défilement.
## Le texte se modifie dans SECTIONS, plus bas.

## Émis à la fin du défilement, juste avant le fondu de sortie.
signal termine
## (interne) le message final est centré à l'écran.
signal _arrive

const VITESSE := 60.0              # pixels par seconde
const VITESSE_RAPIDE := 240.0      # quand on maintient E / Espace / Entrée
const PAUSE_FIN := 4.0             # secondes d'affichage du message final
const LARGEUR := 900.0             # largeur de la colonne de texte
const COULEUR_OR := Color("f2d58a")
const COULEUR_TEXTE := Color("fff8e7")
const COULEUR_DISCRET := Color("b9b1c4")
const POLICE_TITRE := "res://assets/font/FontTitreJeux.ttf"
const POLICE_NOM := "res://assets/font/Nom.ttf"

const SECTIONS := [
	{"titre": "DIRECTION DU JEU", "blocs": [
		{"role": "Direction du jeu", "noms": [
			"ETU004064 — Mendrika Denis RAKOTONDRAINIBE"]},
		{"role": "Direction artistique et créative", "noms": [
			"ETU004078 — Koloina ANDRIAMANAMPISOA",
			"ETU004064 — Mendrika Denis RAKOTONDRAINIBE"]},
	]},
	{"titre": "CONCEPTION DU JEU", "blocs": [
		{"role": "Conception du jeu", "noms": [
			"ETU004071 — RAKOTOARIMALALA Lofoniaina",
			"ETU004064 — Mendrika Denis RAKOTONDRAINIBE",
			"ETU004078 — Koloina ANDRIAMANAMPISOA"]},
		{"role": "Conception des niveaux", "noms": [
			"ETU004071 — RAKOTOARIMALALA Lofoniaina",
			"ETU004078 — Koloina ANDRIAMANAMPISOA"]},
		{"role": "Écriture et scénario", "noms": [
			"ETU004078 — Koloina ANDRIAMANAMPISOA"]},
		{"role": "Conception des algorithmes", "noms": [
			"ETU004071 — RAKOTOARIMALALA Lofoniaina",
			"ETU004064 — Mendrika Denis RAKOTONDRAINIBE"]},
	]},
	{"titre": "DÉVELOPPEMENT", "blocs": [
		{"role": "Développement du jeu", "noms": [
			"ETU004064 — Mendrika Denis RAKOTONDRAINIBE",
			"ETU004071 — RAKOTOARIMALALA Lofoniaina"]},
		{"role": "Programmation principale", "noms": [
			"ETU004071 — RAKOTOARIMALALA Lofoniaina",
			"ETU004064 — Mendrika Denis RAKOTONDRAINIBE"]},
		{"role": "Programmation du gameplay", "noms": [
			"ETU004064 — Mendrika Denis RAKOTONDRAINIBE"]},
	]},
	{"titre": "AUDIO ET MUSIQUE", "blocs": [
		{"role": "Conception sonore", "noms": [
			"ETU004078 — Koloina ANDRIAMANAMPISOA",
			"ETU004071 — RAKOTOARIMALALA Lofoniaina"]},
		{"role": "Composition musicale", "noms": [
			"ETU004078 — Koloina ANDRIAMANAMPISOA"]},
		{"role": "Gestion des droits musicaux", "noms": [
			"ETU004078 — Koloina ANDRIAMANAMPISOA"]},
	]},
	{"titre": "DOUBLAGE ET INTERPRÉTATION VOCALE", "blocs": [
		{"role": "Interprétation des voix", "noms": [
			"Miora",
			"Cousin de Koloina",
			"ETU004078 — Koloina ANDRIAMANAMPISOA"]},
	]},
	{"titre": "RESSOURCES GRAPHIQUES ET ASSETS", "blocs": [
		{"role": "Ressources et packs graphiques utilisés", "noms": [
			"Flying Demon 2D Pixel Art",
			"01_Hellish_Environment_Tilesets",
			"Monster Pack 2 Free",
			"23.7.14 Dark Fantasy Monster Pack 2",
			"Moonstone_Keeper — Eldermoon_Grove, par SUCART",
			"21 DARK Series — NPC's & Thrones"]},
	]},
	{"titre": "TYPOGRAPHIE", "blocs": [
		{"role": "Polices de caractères utilisées", "noms": [
			"IM Fell English SC",
			"Playfair",
			"Alegreya Sans"]},
	]},
	{"titre": "TECHNOLOGIES ET OUTILS", "blocs": [
		{"role": "Moteur de jeu", "noms": [
			"Godot Engine"]},
		{"role": "Technologies graphiques", "noms": [
			"Godot Shading Language (GDScript Shader / GDShader)"]},
	]},
]

const REMERCIEMENTS := [
	"Nous remercions chaleureusement toutes les personnes qui ont contribué, de près ou de loin, à la réalisation de ce projet.",
	"Un merci particulier à celles et ceux qui nous ont accompagnés, soutenus et encouragés tout au long de cette aventure.",
	"Développé avec passion par Fromhardware.",
]

var _ecran := Vector2(1280, 720)
var _racine: Control
var _fond: ColorRect
var _defilant: VBoxContainer
var _bloc_final: VBoxContainer
var _arret_y := 0.0
var _defile := false
var _aide: Label


## Joue le générique et attend la fin du défilement.
static func lancer(parent: Node) -> void:
	var generique := Generique.new()
	parent.get_tree().root.add_child.call_deferred(generique)
	await generique.termine


func _ready() -> void:
	layer = 150   # au-dessus du dialogue (50) et de la transition (100), sous le menu pause (190)
	_ecran = get_viewport().get_visible_rect().size
	_racine = Control.new()
	add_child(_racine)
	_racine.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fond = ColorRect.new()
	_fond.color = Color.BLACK
	_fond.modulate.a = 0.0
	_racine.add_child(_fond)
	_fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_defilant = VBoxContainer.new()
	_defilant.custom_minimum_size = Vector2(LARGEUR, 0)
	_defilant.add_theme_constant_override("separation", 0)
	_defilant.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_racine.add_child(_defilant)
	_defilant.position = Vector2((_ecran.x - LARGEUR) / 2.0, _ecran.y)
	_construire()
	_aide = _etiquette("Maintiens E pour accélérer", 18, COULEUR_DISCRET, "")
	_aide.modulate.a = 0.5
	_aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_racine.add_child(_aide)
	_aide.position = Vector2(_ecran.x - 330.0, _ecran.y - 40.0)
	_aide.size = Vector2(300, 24)
	_derouler()


func _process(delta: float) -> void:
	if not _defile:
		return
	var vitesse := VITESSE_RAPIDE if Input.is_action_pressed("interagir") else VITESSE
	_defilant.position.y -= vitesse * delta
	if _defilant.position.y <= _arret_y:
		_defilant.position.y = _arret_y
		_defile = false
		_aide.visible = false
		_arrive.emit()


func _derouler() -> void:
	# 1. fondu vers le noir
	create_tween().tween_property(_fond, "modulate:a", 1.0, 1.2)
	await get_tree().create_timer(1.2, false).timeout
	# 2. on attend que la mise en page soit calculée, puis on défile jusqu'au message final
	await get_tree().process_frame
	await get_tree().process_frame
	_arret_y = _ecran.y / 2.0 - (_bloc_final.position.y + _bloc_final.size.y / 2.0)
	_defile = true
	await _arrive
	await get_tree().create_timer(PAUSE_FIN, false).timeout
	# 3. on rend la main (la vision arrive dessous), puis le générique s'efface
	termine.emit()
	var sortie := create_tween()
	sortie.tween_property(_racine, "modulate:a", 0.0, 1.5)
	await sortie.finished
	queue_free()


# ----------------------------------------------------------------------------- contenu

func _construire() -> void:
	_ajouter("DAMNED SOULS", 88, COULEUR_OR, POLICE_TITRE, 10.0)
	_ajouter("Générique de fin", 34, COULEUR_TEXTE, "", 14.0)
	_ajouter("Un jeu développé par Fromhardware", 28, COULEUR_DISCRET, "", 140.0)
	for section in SECTIONS:
		_ajouter(section["titre"], 44, COULEUR_OR, POLICE_TITRE, 40.0)
		for bloc in section["blocs"]:
			_ajouter(bloc["role"], 26, COULEUR_DISCRET, "", 10.0)
			for nom in bloc["noms"]:
				_ajouter(nom, 30, COULEUR_TEXTE, POLICE_NOM, 4.0)
			_espace(_defilant, 36.0)
		_espace(_defilant, 90.0)
	_ajouter("REMERCIEMENTS", 44, COULEUR_OR, POLICE_TITRE, 40.0)
	for phrase in REMERCIEMENTS:
		_ajouter(phrase, 28, COULEUR_TEXTE, "", 24.0)
	_espace(_defilant, 360.0)
	# message final : c'est lui qui s'arrête au centre de l'écran
	_bloc_final = VBoxContainer.new()
	_bloc_final.add_theme_constant_override("separation", 0)
	_bloc_final.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_defilant.add_child(_bloc_final)
	_ajouter("MERCI D'AVOIR JOUÉ À DAMNED SOULS", 56, COULEUR_OR, POLICE_TITRE, 40.0, _bloc_final)
	_ajouter("Chaque voyage a une fin, mais chaque fin marque le commencement de quelque chose de nouveau.", 28,
			COULEUR_TEXTE, "", 40.0, _bloc_final)
	_ajouter("Fromhardware", 40, COULEUR_OR, POLICE_TITRE, 20.0, _bloc_final)
	_ajouter("Fin du jeu.", 26, COULEUR_DISCRET, "", 0.0, _bloc_final)
	_espace(_defilant, 120.0)


func _ajouter(texte: String, taille: int, couleur: Color, police: String, espace_apres: float,
		parent: Control = null) -> void:
	var cible: Control = parent if parent != null else _defilant
	cible.add_child(_etiquette(texte, taille, couleur, police))
	if espace_apres > 0.0:
		_espace(cible, espace_apres)


func _etiquette(texte: String, taille: int, couleur: Color, police: String) -> Label:
	var label := Label.new()
	label.text = texte
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	if police != "":
		label.add_theme_font_override("font", load(police))
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _espace(parent: Control, hauteur: float) -> void:
	var vide := Control.new()
	vide.custom_minimum_size = Vector2(0, hauteur)
	vide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(vide)
