extends Node2D

func _ready() -> void:
	var lieu: Node2D = get_parent()
	var tuiles: TileMapLayer = lieu.get_node("TombesEtRuines")
	var ombres: Node2D = $OccluderLayer
	for lueur: PointLight2D in lieu.get_node("Lueurs").get_children():
		lueur.enabled = true
		lueur.energy = 0.72
		lueur.shadow_enabled = true
		lueur.shadow_color = Color(0.035, 0.025, 0.065, 0.6)
		lueur.shadow_filter = PointLight2D.SHADOW_FILTER_PCF5
		lueur.shadow_filter_smooth = 2.0
		lueur.texture_scale = 1.65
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
