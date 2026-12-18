extends Node2D

const LUMIERE_DOUCE := preload("res://assets/lights/light_radial_soft.png")
const SKIN_SSS := preload("res://shaders/materials/skin_sss_2d.gdshader")


func _ready() -> void:
	Dialogue.layer = 110
	Transition.layer = 120
	var lieu: Node2D = get_parent()
	_ajouter_occluders_arbres(lieu)
	_ajouter_occluders_pont_barque(lieu)
	_appliquer_materiaux(lieu)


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
	var ombres := $OccluderLayer
	var compte := 0
	for enfant in decor.get_children():
		if enfant is StaticBody2D:
			var poly := OccluderPolygon2D.new()
			var pts := PackedVector2Array()
			for i in range(8):
				var angle := i * TAU / 8.0
				pts.append(Vector2(cos(angle) * 20.0, sin(angle) * 14.0 - 4.0))
			poly.polygon = pts
			poly.closed = true
			var occ := LightOccluder2D.new()
			occ.position = enfant.position
			occ.occluder = poly
			ombres.add_child(occ)
			compte += 1
	print("Marais : ", compte, " occluders d'arbres ajoutés.")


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
