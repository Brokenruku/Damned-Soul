extends Minijeu
## Mini-jeu « La montée » : un tri A / B pour monter un escalier (vu de profil).
##   Flèche gauche (ou A) : l'objet de devant part dans le bac A.
##   Flèche droite (ou D) : il part dans le bac B.
## Bon bac : le personnage monte d'une marche. Mauvais bac : il redescend de MARCHES_PERDUES marches.
## Victoire : atteindre la marche MARCHES. Défaite : le temps DUREE est écoulé.
##
## Réglages : MARCHES, MARCHES_PERDUES, DUREE.

const MARCHES := 80                # marches à monter pour gagner
const MARCHES_PERDUES := 2         # marches perdues à chaque erreur
const DUREE := 30.0                # temps accordé, en secondes

const LARG_MARCHE := 64.0
const HAUT_MARCHE := 44.0
const PIEDS := Vector2(520, 500)   # position à l'écran des pieds du personnage
const NB_OBJETS := 5               # objets visibles dans la file
const ECART := 100.0               # espace entre deux objets de la file
const Y_FILE := 150.0
const BAC_A := Rect2(40, 530, 300, 150)
const BAC_B := Rect2(940, 530, 300, 150)
const TOUCHE_G := Rect2(545, 610, 90, 60)
const TOUCHE_D := Rect2(645, 610, 90, 60)
const COULEUR_A := Color("f2d58a")
const COULEUR_B := Color("a58bdb")
const COULEUR_ERREUR := Color("d66a61")
const COULEUR_TEXTE := Color("fff8e7")
const COULEUR_SOMBRE := Color(0.08, 0.06, 0.12, 0.94)
const TUILE := 64.0                # une dalle de 32 px affichée à l'échelle 2, comme dans les autres décors
const TILESET_MARCHES := "res://assets/tilesets/marches.tres"

var _pos := 0                      # marche atteinte
var _vis := 0.0                    # marche affichée (lissée)
var _temps := 0.0
var _reste := DUREE
var _actif := false
var _file: Array[int] = []         # objets en attente : 0 = A, 1 = B ; le premier est trié en premier
var _serie := 0                    # bons tris d'affilée
var _depuis_montee := 1.0
var _descente := 0.0               # > 0 : le personnage redescend
var _hop := 0.0
var _touche := -1                  # dernière touche appuyée (0 = gauche, 1 = droite)
var _touche_t := 0.0

var _tex_statue: Texture2D = load("res://assets/sprites/Le Passeur/Statue 128x112.png")
var _tex_trone: Texture2D = load("res://assets/sprites/Juge/Throne 96x64.png")
var _tex_tuiles: Texture2D         # image du TileSet marches.tres
var _tuiles: Array[Rect2] = []     # zones des dalles utilisées pour le sol et les marches
var _perso: AnimatedSprite2D
var _couche: CanvasLayer
var _cases: Array[Panel] = []
var _lettres: Array[Label] = []
var _bac_a: Panel
var _bac_b: Panel
var _touche_g: Panel
var _touche_d: Panel
var _barre: ColorRect
var _flash: ColorRect
var _l_marche: Label
var _l_message: Label
var _tween_message: Tween
var _coeur: AudioStreamPlayer


func _ready() -> void:
	# On retire les anciens éléments de la scène : tout est dessiné par ce script.
	for nom in ["Interface", "Fond"]:
		if has_node(nom):
			get_node(nom).queue_free()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_charger_tuiles()
	randomize()
	for i in NB_OBJETS:
		_file.append(randi() % 2)
	_perso = AnimatedSprite2D.new()
	_perso.sprite_frames = load("res://assets/sprites/joueur/animations_joueur.tres")
	_perso.centered = false
	_perso.offset = Vector2(-75, -110)
	_perso.scale = Vector2(2.4, 2.4)
	_perso.position = PIEDS
	_perso.z_index = 5
	_perso.play("idle")
	add_child(_perso)
	_couche = CanvasLayer.new()
	_couche.layer = 5
	add_child(_couche)
	_creer_interface()
	_maj_file()
	_coeur = AudioStreamPlayer.new()
	_coeur.stream = preload("res://assets/sound/effects/ambiance/heartbeat.ogg")
	_coeur.volume_db = -8.0
	add_child(_coeur)
	# Le chrono ne démarre qu'à la fin du fondu d'arrivée.
	while Transition.occupe:
		await get_tree().process_frame
	_actif = true


func _process(delta: float) -> void:
	_temps += delta
	_depuis_montee += delta
	_touche_t = maxf(0.0, _touche_t - delta)
	_descente = maxf(0.0, _descente - delta)
	_hop = maxf(0.0, _hop - delta * 4.5)
	if _actif:
		_reste -= delta
		if _reste < 8.0 and not _coeur.playing:
			_coeur.play()
		if _reste <= 0.0:
			_actif = false
			_reste = 0.0
			_coeur.stop()
			terminer(false, _pos)
	_vis = lerpf(_vis, float(_pos), minf(1.0, delta * 9.0))
	if _actif and _pos >= MARCHES and _vis >= MARCHES - 0.15:
		_actif = false
		_coeur.stop()
		terminer(true, _pos)
	_perso.position = PIEDS - Vector2(0, _hop * 18.0)
	var animation := "idle"
	if _descente > 0.0:
		animation = "down"
	elif _depuis_montee < 0.3:
		animation = "run"
	if _perso.animation != animation:
		_perso.play(animation)
	_maj_hud()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _actif:
		return
	if event.is_action_pressed("gauche"):
		_trier(0)
	elif event.is_action_pressed("droite"):
		_trier(1)


## cote : 0 = bac A (gauche), 1 = bac B (droite).
func _trier(cote: int) -> void:
	if not _actif or _pos >= MARCHES or _file.is_empty():
		return
	_touche = cote
	_touche_t = 0.18
	var categorie: int = _file.pop_front()
	_file.append(randi() % 2)
	_maj_file()
	if categorie == cote:
		_pos += 1
		_serie += 1
		_depuis_montee = 0.0
		_hop = 1.0
		Sfx.pas("marches")
		if _serie % 10 == 0:
			_message("Sans faute ! x%d" % _serie, COULEUR_A)
			Sfx.jouer(Sfx.CLOCHES[randi() % 4], -6.0, 0.02)
	else:
		var perdues := mini(MARCHES_PERDUES, _pos)
		_pos -= perdues
		_serie = 0
		_descente = 0.5
		if perdues > 0:
			_message("−%d marche%s" % [perdues, "s" if perdues > 1 else ""], COULEUR_ERREUR)
		else:
			_message("Raté !", COULEUR_ERREUR)
			Sfx.jouer(Sfx.FAUX, -6.0)
			Sfx.jouer(Sfx.GONG, -8.0)
		_flash.modulate.a = 1.0
		create_tween().tween_property(_flash, "modulate:a", 0.0, 0.4)
		_secouer(6.0)


# ----------------------------------------------------------------------------- dessin de l'escalier

# Position à l'écran du bord gauche / du dessus de la marche i.
func _x(i: float) -> float:
	return PIEDS.x - LARG_MARCHE / 2.0 + (i - _vis) * LARG_MARCHE


func _y(i: float) -> float:
	return PIEDS.y - (i - _vis) * HAUT_MARCHE


func _draw() -> void:
	var f := clampf(_vis / MARCHES, 0.0, 1.0)
	var haut := Color("1a1526").lerp(Color("e8cd8e"), f)
	var bas := Color("120e22").lerp(Color("6a5632"), f)
	draw_polygon(PackedVector2Array([Vector2(-30, -30), Vector2(1310, -30), Vector2(1310, 750), Vector2(-30, 750)]),
			PackedColorArray([haut, haut, bas, bas]))
	var avec_tuiles := _tex_tuiles != null and not _tuiles.is_empty()
	# sol de départ (marche 0)
	if avec_tuiles:
		_bloc(-60.0, _y(0), _x(0) + LARG_MARCHE + 60.0, 0, Color(1.5, 0.8, 0.85))
		draw_rect(Rect2(-60, _y(0), _x(0) + LARG_MARCHE + 60, 6), Color(1.0, 0.7, 0.6, 0.3))
	else:
		var sol := Color("550912ff").darkened(0.3)
		draw_rect(Rect2(-60, _y(0), _x(0) + LARG_MARCHE + 60, 900), sol)
		draw_rect(Rect2(-60, _y(0), _x(0) + LARG_MARCHE + 60, 8), Color("330e10ff").lightened(0.2))
	var i0 := maxi(1, int(floor(_vis)) - 14)
	var i1 := mini(MARCHES, int(ceil(_vis)) + 14)
	for i in range(i0, i1 + 1):
		var largeur := LARG_MARCHE + 1.0 if i < MARCHES else 1800.0
		var avance := float(i) / MARCHES
		if avec_tuiles:
			# les dalles du TileSet, teintées du violet sombre vers l'or à mesure qu'on monte
			_bloc(_x(i), _y(i), largeur, i, Color(1.2, 1.0, 1.5).lerp(Color(2.0, 1.7, 1.2), avance))
			draw_rect(Rect2(_x(i), _y(i), largeur, 6), Color(1.0, 0.96, 0.85, 0.45))   # arête éclairée
			draw_rect(Rect2(_x(i), _y(i) + 6, 3, 900), Color(0.05, 0.03, 0.08, 0.5))  # ombre du contremarche
		else:
			var pierre := Color("2a2234").lerp(Color("b8a070"), avance)
			draw_rect(Rect2(_x(i), _y(i), largeur, 900), pierre.darkened(0.3))
			draw_rect(Rect2(_x(i), _y(i), largeur, 8), pierre.lightened(0.2))
			draw_rect(Rect2(_x(i), _y(i) + 8, 3, 900), pierre.darkened(0.55))

	# le trône du Juge, en haut de l'escalier
	if MARCHES - i0 < 40:
		var e := 3.0
		var pied := Vector2(_x(MARCHES) + 420.0, _y(MARCHES) + 2.0)
		draw_texture_rect_region(_tex_trone, Rect2(pied - Vector2(48.0 * e, 64.0 * e), Vector2(96.0 * e, 64.0 * e)),
				Rect2(0, 0, 96, 64))


# Lit le TileSet marches.tres et garde la zone de chaque dalle.
func _charger_tuiles() -> void:
	var jeu := load(TILESET_MARCHES) as TileSet
	if jeu == null or jeu.get_source_count() == 0:
		return
	var source := jeu.get_source(jeu.get_source_id(0)) as TileSetAtlasSource
	if source == null:
		return
	_tex_tuiles = source.texture
	for n in source.get_tiles_count():
		_tuiles.append(Rect2(source.get_tile_texture_region(source.get_tile_id(n))))


# Remplit de dalles un bloc qui part du point (x, y) et descend jusqu'en bas de l'écran.
# La variante change selon la marche, pour que les dalles ne se répètent pas en colonne.
func _bloc(x: float, y: float, largeur: float, variante: int, teinte: Color) -> void:
	var rangs := int(ceil((750.0 - y) / TUILE))
	for c in int(ceil(largeur / TUILE)):
		var cx := x + c * TUILE
		if cx > 1310.0:
			break
		if cx + TUILE < -30.0:
			continue
		for r in rangs:
			var zone := _tuiles[(variante * 3 + c * 5 + r * 7) % _tuiles.size()]
			draw_texture_rect_region(_tex_tuiles, Rect2(cx, y + r * TUILE, TUILE + 1.0, TUILE + 1.0), zone, teinte)


func _secouer(force: float) -> void:
	var t := create_tween()
	for i in 6:
		t.tween_property(self, "position", Vector2(randf_range(-1, 1), randf_range(-1, 1)) * force * (1.0 - i / 6.0), 0.04)
	t.tween_property(self, "position", Vector2.ZERO, 0.04)


# ----------------------------------------------------------------------------- interface

func _creer_interface() -> void:
	_flash = ColorRect.new()
	_flash.color = Color(0.7, 0.12, 0.1, 0.3)
	_flash.size = Vector2(1280, 720)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.modulate.a = 0.0
	_couche.add_child(_flash)
	_etiquette("La montée", 38, COULEUR_A, Vector2(30, 14), Vector2(300, 50), HORIZONTAL_ALIGNMENT_LEFT)
	_l_marche = _etiquette("", 24, COULEUR_TEXTE, Vector2(30, 62), Vector2(300, 34), HORIZONTAL_ALIGNMENT_LEFT)
	_etiquette("temps", 26, COULEUR_A, Vector2(330, 28), Vector2(90, 30), HORIZONTAL_ALIGNMENT_RIGHT)
	_panneau(Rect2(430, 28, 420, 30), COULEUR_A, COULEUR_SOMBRE, 3)
	_barre = ColorRect.new()
	_barre.position = Vector2(434, 32)
	_barre.size = Vector2(412, 22)
	_barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_couche.add_child(_barre)
	for i in NB_OBJETS:
		_cases.append(_panneau(Rect2(0, 0, 76, 76), COULEUR_SOMBRE, COULEUR_A, 3))
		_lettres.append(_etiquette("A", 44, Color("14101a"), Vector2.ZERO, Vector2(76, 76)))
	_bac_a = _panneau(BAC_A, COULEUR_A, COULEUR_SOMBRE, 3)
	_bac_b = _panneau(BAC_B, COULEUR_B, COULEUR_SOMBRE, 3)
	# les touches gauche / droite, tout en bas au milieu, entre les deux bacs
	_touche_g = _panneau(TOUCHE_G, COULEUR_A, Color(0.14, 0.11, 0.2), 3)
	_touche_d = _panneau(TOUCHE_D, COULEUR_A, Color(0.14, 0.11, 0.2), 3)
	for p in [_bac_a, _bac_b, _touche_g, _touche_d]:
		p.visible = false
	_l_message = _etiquette("", 40, COULEUR_A, Vector2(0, 330), Vector2(1280, 60))
	_l_message.modulate.a = 0.0
	var intro := _etiquette("Trie sans te tromper : monte !", 48, COULEUR_TEXTE, Vector2(0, 260), Vector2(1280, 70))
	create_tween().tween_property(intro, "modulate:a", 0.0, 0.5).set_delay(2.0)


func _etiquette(texte: String, taille: int, couleur: Color, pos: Vector2, dim: Vector2,
		alignement := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = texte
	label.position = pos
	label.size = dim
	label.horizontal_alignment = alignement
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	label.add_theme_color_override("font_outline_color", Color(0.05, 0.04, 0.08, 0.9))
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_couche.add_child(label)
	return label


func _panneau(r: Rect2, bord: Color, fond: Color, epaisseur: int) -> Panel:
	var panneau := Panel.new()
	panneau.position = r.position
	panneau.size = r.size
	var style := StyleBoxFlat.new()
	style.bg_color = fond
	style.border_color = bord
	style.set_border_width_all(epaisseur)
	panneau.add_theme_stylebox_override("panel", style)
	panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_couche.add_child(panneau)
	return panneau


# Range la file d'objets : le premier (le plus grand) est celui qu'on trie.
func _maj_file() -> void:
	for i in NB_OBJETS:
		var taille := 96.0 if i == 0 else 76.0
		var centre := Vector2(640.0 - ECART * (NB_OBJETS - 1) / 2.0 + ECART * i, Y_FILE)
		var panneau := _cases[i]
		panneau.position = centre - Vector2(taille, taille) / 2.0
		panneau.size = Vector2(taille, taille)
		var style: StyleBoxFlat = panneau.get_theme_stylebox("panel")
		style.bg_color = COULEUR_A if _file[i] == 0 else COULEUR_B
		style.border_color = COULEUR_TEXTE if i == 0 else Color("14101a")
		var lettre := _lettres[i]
		lettre.position = panneau.position
		lettre.size = panneau.size
		lettre.text = "←" if _file[i] == 0 else "→"
		lettre.add_theme_font_size_override("font_size", int(taille * 0.55))


func _maj_hud() -> void:
	_l_marche.text = "marche %d / %d" % [_pos, MARCHES]
	var part := clampf(_reste / DUREE, 0.0, 1.0)
	_barre.size.x = 412.0 * part
	_barre.color = COULEUR_ERREUR.lerp(COULEUR_A, clampf(part / 0.4, 0.0, 1.0))
	_allumer(_bac_a, COULEUR_A, _touche == 0 and _touche_t > 0.0)
	_allumer(_bac_b, COULEUR_B, _touche == 1 and _touche_t > 0.0)
	_allumer(_touche_g, COULEUR_A, _touche == 0 and _touche_t > 0.0)
	_allumer(_touche_d, COULEUR_A, _touche == 1 and _touche_t > 0.0)


func _allumer(panneau: Panel, couleur: Color, allume: bool) -> void:
	var style: StyleBoxFlat = panneau.get_theme_stylebox("panel")
	style.border_color = couleur if allume else Color(couleur, 0.55)
	style.set_border_width_all(5 if allume else 3)


func _message(texte: String, couleur: Color) -> void:
	_l_message.text = texte
	_l_message.add_theme_color_override("font_color", couleur)
	_l_message.position.y = 330.0
	_l_message.modulate.a = 1.0
	if _tween_message:
		_tween_message.kill()
	_tween_message = create_tween().set_parallel(true)
	_tween_message.tween_property(_l_message, "position:y", 270.0, 0.9)
	_tween_message.tween_property(_l_message, "modulate:a", 0.0, 0.9)
