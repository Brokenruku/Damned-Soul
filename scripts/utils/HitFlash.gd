extends RefCounted
class_name HitFlashEffects


static func flash(node: Node2D, duration: float = 0.08, color: Color = Color(1, 1, 1)) -> void:
	if not is_instance_valid(node):
		return
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/effects/hit_flash.gdshader")
	mat.set_shader_parameter("amount", 1.0)
	mat.set_shader_parameter("flash_color", color)
	var prev: Material = node.material
	node.material = mat
	var tw := node.create_tween().bind_node(node)
	tw.tween_property(mat, "shader_parameter/amount", 0.0, maxf(0.01, duration))
	tw.tween_callback(func() -> void:
		if is_instance_valid(node):
			node.material = prev
	)
