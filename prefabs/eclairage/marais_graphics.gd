extends Node2D

const LUMIERE_DOUCE := preload("res://assets/lights/light_radial_soft.png")
const SKIN_SSS := preload("res://shaders/materials/skin_sss_2d.gdshader")
const OUTLINE := preload("res://shaders/effects/outline.gdshader")
const GLOW_AURA := preload("res://shaders/effects/glow_aura.gdshader")


func _ready() -> void:
	Dialogue.layer = 110
	Transition.layer = 120
	var lieu: Node2D = get_parent()
	_ajouter_occluders_arbres(lieu)
	_ajouter_occluders_pont_barque(lieu)
	_appliquer_materiaux(lieu)
	_appliquer_feedback(lieu)


func _appliquer_feedback(lieu: Node2D) -> void:
	var sprite_mila := lieu.get_node_or_null("Mila/AnimatedSprite2D") as AnimatedSprite2D
	if sprite_mila:
		var mat := ShaderMaterial.new()
		mat.shader = OUTLINE
		mat.set_shader_parameter("color", Color(0.65, 0.88, 0.98, 0.45))
		sprite_mila.material = mat
	var sceau := lieu.get_node_or_null("SceauAncien") as Node2D
	if sceau:
		var mat_aura := ShaderMaterial.new()
		mat_aura.shader = GLOW_AURA
		for enfant in sceau.get_children():
			if enfant is CanvasItem:
				enfant.material = mat_aura
	for nom: String in ["Ruban", "Voix"]:
		var obj := lieu.get_node_or_null(nom) as Node2D
		if obj and obj.has_node("Visuel"):
			var contour := Line2D.new()
			contour.points = PackedVector2Array([Vector2(-15, 0), Vector2(0, -27), Vector2(15, 0), Vector2(0, 27), Vector2(-15, 0)])
			contour.width = 2.0
			contour.default_color = Color(0.75, 0.95, 0.85, 0.55)
			obj.get_node("Visuel").add_child(contour)


func _appliquer_materiaux(lieu: Node2D) -> void:
	var sprite_joueur := lieu.get_node_or_null("Joueur/AnimatedSprite2D") as AnimatedSprite2D
	if sprite_joueur:
		var mat := ShaderMaterial.new()
		mat.shader = SKIN_SSS
		sprite_joueur.material = mat


func _exit_tree() -> void:
	Dialogue.layer = 50
	Transition.layer = 100


func _ajouter_occluders_arbres(lieu: Node2D) -> void:
	var decor := lieu.get_node_or_null("DecorMarais")
	if decor == null:
		return
	var compte := _parcourir_occluders(decor)
	print("Marais : ", compte, " occluders d'arbres ajoutés.")


func _parcourir_occluders(noeud: Node) -> int:
	var compte := 0
	for enfant in noeud.get_children():
		if enfant is StaticBody2D:
			var poly := OccluderPolygon2D.new()
			var pts := PackedVector2Array()
			for i in range(8):
				var angle := i * TAU / 8.0
				pts.append(Vector2(cos(angle) * 20.0, sin(angle) * 14.0 - 4.0))
			poly.polygon = pts
			poly.closed = true
			var occ := LightOccluder2D.new()
			occ.position = enfant.global_position
			occ.occluder = poly
			$OccluderLayer.add_child(occ)
			compte += 1
		else:
			compte += _parcourir_occluders(enfant)
	return compte


func _ajouter_occluders_pont_barque(lieu: Node2D) -> void:
	var barque := lieu.get_node_or_null("BarqueAbandonnee")
	if barque:
		var poly := OccluderPolygon2D.new()
		poly.polygon = PackedVector2Array([
			Vector2(-90, 0), Vector2(-60, -24), Vector2(45, -24),
			Vector2(90, 0), Vector2(45, 24), Vector2(-60, 24)
		])
		poly.closed = true
		var occ := LightOccluder2D.new()
		occ.position = barque.position
		occ.rotation = barque.rotation
		occ.occluder = poly
		$OccluderLayer.add_child(occ)
