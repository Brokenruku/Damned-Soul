extends RefCounted
class_name HitFlash

static func flash(node: CanvasItem, duration: float = 0.18) -> void:
	if not is_instance_valid(node):
		return
	var shader: Shader = load("res://shaders/hit_flash.gdshader")
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("amount", 1.0)
	var ancien: Material = node.material
	node.material = material
	var tween: Tween = node.create_tween().bind_node(node)
	tween.tween_property(material, "shader_parameter/amount", 0.0, maxf(0.01, duration))
	tween.tween_callback(func() -> void:
		if is_instance_valid(node):
			node.material = ancien
	)

static func dissolve(node: CanvasItem, duration: float = 0.6) -> void:
	if not is_instance_valid(node):
		return
	var shader: Shader = load("res://shaders/dissolve.gdshader")
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("progress", 0.0)
	node.material = material
	var tween: Tween = node.create_tween().bind_node(node)
	tween.tween_property(material, "shader_parameter/progress", 1.0, maxf(0.01, duration))
