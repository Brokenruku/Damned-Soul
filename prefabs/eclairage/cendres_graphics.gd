extends Node2D

const OUTLINE: Shader = preload("res://shaders/outline.gdshader")

func _ready() -> void:
	Dialogue.layer = 110
	Transition.layer = 120
	var lieu: Node2D = get_parent()
	_outlines(lieu)
	var tuiles: TileMapLayer = lieu.get_node("TombesEtRuines")
	var ombres: Node2D = $OccluderLayer
	for lueur: PointLight2D in lieu.get_node("Lueurs").get_children():
		lueur.enabled = true
		lueur.energy = 1.7
		lueur.blend_mode = PointLight2D.BLEND_MODE_ADD
		lueur.color = Color(0.38, 0.58, 1.0)
		lueur.shadow_enabled = true
		lueur.shadow_color = Color(0.035, 0.025, 0.065, 0.6)
		lueur.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
		lueur.shadow_filter_smooth = 2.0
		lueur.texture_scale = 2.8
	var positions: Array[Vector2i] = tuiles.get_used_cells()
	var ajout: int = 0
	for cellule: Vector2i in positions:
		var donnees: TileData = tuiles.get_cell_tile_data(cellule)
		if donnees == null or donnees.get_collision_polygons_count(0) == 0:
			continue
		var source: int = tuiles.get_cell_source_id(cellule)
		if source == 1 and (cellule.x % 2 != 0 or cellule.y % 2 != 0):
			continue
		for index: int in donnees.get_collision_polygons_count(0):
			var points: PackedVector2Array = donnees.get_collision_polygon_points(0, index)
			if points.is_empty():
				continue
			var occluder: LightOccluder2D = LightOccluder2D.new()
			occluder.position = tuiles.map_to_local(cellule) * tuiles.scale
			var polygon: OccluderPolygon2D = OccluderPolygon2D.new()
			var forme: PackedVector2Array = PackedVector2Array()
			for point: Vector2 in points:
				forme.append(point * tuiles.scale)
			polygon.polygon = forme
			polygon.closed = true
			occluder.occluder = polygon
			ombres.add_child(occluder)
			ajout += 1
	print("Cendres : ", ajout, " ombres de tuiles.")

func _process(_delta: float) -> void:
	var time := Time.get_ticks_msec() * 0.001
	var index := 0
	for lueur: PointLight2D in get_parent().get_node("Lueurs").get_children():
		var scintillement := sin(time * 7.0 + index * 1.9) * 0.16 + sin(time * 12.3 + index) * 0.08
		lueur.energy = 1.7 + scintillement
		index += 1

func _exit_tree() -> void:
	Dialogue.layer = 50
	Transition.layer = 100

func _outlines(lieu: Node2D) -> void:
	for nom: String in ["Passeur", "AmePerdue"]:
		var entite: Node = lieu.get_node(nom)
		var sprite: AnimatedSprite2D = entite.get_node_or_null("AnimatedSprite2D")
		if sprite:
			var material: ShaderMaterial = ShaderMaterial.new()
			material.shader = OUTLINE
			sprite.material = material
		var indication: Label = entite.get_node_or_null("Indication/Nom")
		if indication:
			indication.modulate = Color(1.6, 1.5, 1.2)
	for nom: String in ["Lanterne", "TombeSansNom"]:
		var objet: Node2D = lieu.get_node(nom)
		var indication: Label = objet.get_node("Indication/Nom")
		indication.modulate = Color(1.6, 1.5, 1.2)
		var contour: Line2D = Line2D.new()
		contour.points = PackedVector2Array([Vector2(-17, 0), Vector2(0, -30), Vector2(17, 0), Vector2(0, 30), Vector2(-17, 0)])
		contour.width = 2.0
		contour.default_color = Color(0.95, 0.75, 0.43, 0.48)
		objet.get_node("Visuel").add_child(contour)
