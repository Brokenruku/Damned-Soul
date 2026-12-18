extends Node2D

func _ready() -> void:
	Dialogue.layer = 110
	Transition.layer = 120
	var scene: Node2D = get_parent()
	_ajouter_occluders_collisions(scene)
	_appliquer_effets(scene)
	_ajouter_lueurs_torches(scene)

func _exit_tree() -> void:
	Dialogue.layer = 50
	Transition.layer = 100

func _ajouter_occluders_collisions(scene: Node2D) -> void:
	var corps := scene.get_node_or_null("Node2D/StaticBody2D")
	if corps == null:
		return
	for enfant in corps.get_children():
		if not enfant is CollisionShape2D:
			continue
		var forme := enfant as CollisionShape2D
		var rectangle := forme.shape as RectangleShape2D
		if rectangle == null:
			continue
		var poly := OccluderPolygon2D.new()
		poly.polygon = PackedVector2Array([
			Vector2(-rectangle.size.x * 0.5, -rectangle.size.y * 0.5),
			Vector2(rectangle.size.x * 0.5, -rectangle.size.y * 0.5),
			Vector2(rectangle.size.x * 0.5, rectangle.size.y * 0.5),
			Vector2(-rectangle.size.x * 0.5, rectangle.size.y * 0.5)
		])
		poly.closed = true
		var occ := LightOccluder2D.new()
		occ.position = forme.position
		occ.occluder = poly
		$OccluderLayer.add_child(occ)

func _ajouter_lueurs_torches(noeud: Node) -> void:
	if noeud is TileMapLayer:
		var couche := noeud as TileMapLayer
		for cellule in couche.get_used_cells_by_id(22):
			var lumiere := PointLight2D.new()
			lumiere.texture = preload("res://assets/lights/light_radial_soft.png")
			lumiere.color = Color(0.4, 0.6, 1.0)
			lumiere.energy = 1.7
			lumiere.enabled = true
			lumiere.blend_mode = PointLight2D.BLEND_MODE_ADD
			lumiere.texture_scale = 2.75
			lumiere.shadow_enabled = true
			lumiere.shadow_color = Color(0.035, 0.055, 0.12, 0.62)
			lumiere.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
			lumiere.shadow_filter_smooth = 2.0
			lumiere.position = to_local(couche.to_global(couche.map_to_local(cellule))) + Vector2(0, -30 * couche.scale.y)
			add_child(lumiere)
	for enfant in noeud.get_children():
		_ajouter_lueurs_torches(enfant)

func _process(_delta: float) -> void:
	var time := Time.get_ticks_msec() * 0.001
	var index := 0
	for enfant in get_children():
		if enfant is PointLight2D and absf(enfant.color.b - 1.0) < 0.01 and is_equal_approx(enfant.color.g, 0.6):
			enfant.energy = 1.7 + sin(time * 7.2 + index * 2.1) * 0.17 + sin(time * 11.8 + index) * 0.07
			index += 1

func _appliquer_effets(scene: Node2D) -> void:
	var outline := load("res://shaders/effects/outline.gdshader") as Shader
	var skin := load("res://shaders/materials/skin_sss_2d.gdshader") as Shader
	var metal := load("res://shaders/materials/metal_pbr_2d.gdshader") as Shader
	var aura := load("res://shaders/effects/glow_aura.gdshader") as Shader
	for nom: String in ["Gardienne", "Juge"]:
		var entite := scene.get_node_or_null(nom)
		var sprite := entite.get_node_or_null("AnimatedSprite2D") if entite else null
		if sprite:
			var mat := ShaderMaterial.new()
			mat.shader = outline
			mat.set_shader_parameter("color", Color(1.0, 0.82, 0.52, 0.46))
			sprite.material = mat
	var joueur := scene.get_node_or_null("Joueur/AnimatedSprite2D") as AnimatedSprite2D
	if joueur:
		var mat := ShaderMaterial.new()
		mat.shader = skin
		joueur.material = mat
	for nom: String in ["TemoinExcuse", "TemoinAveu", "Reflet"]:
		var objet := scene.get_node_or_null(nom)
		if objet and objet.has_node("Visuel"):
			var contour := Line2D.new()
			contour.points = PackedVector2Array([Vector2(-17, 0), Vector2(0, -28), Vector2(17, 0), Vector2(0, 28), Vector2(-17, 0)])
			contour.width = 2.0
			contour.default_color = Color(1.0, 0.78, 0.45, 0.44)
			objet.get_node("Visuel").add_child(contour)
	var porte := scene.get_node_or_null("Porte")
	if porte:
		var mat_portail := ShaderMaterial.new()
		mat_portail.shader = metal
		for nom: String in ["Lisere", "JointCentral", "OrnementGauche", "OrnementDroite"]:
			var detail := porte.get_node_or_null(nom) as CanvasItem
			if detail:
				detail.material = mat_portail
	for nom: String in ["SceauAncien", "RefletAuSol"]:
		var objet := scene.get_node_or_null(nom)
		if objet:
			var mat_aura := ShaderMaterial.new()
			mat_aura.shader = aura
			mat_aura.set_shader_parameter("aura_color", Color(1.0, 0.72, 0.38, 1.0))
			mat_aura.set_shader_parameter("intensity", 0.3)
			objet.material = mat_aura
