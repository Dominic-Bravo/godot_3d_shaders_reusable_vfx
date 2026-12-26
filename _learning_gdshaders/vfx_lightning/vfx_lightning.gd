extends MeshInstance3D

func _ready() -> void:
	strike()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		strike()

func strike() -> void:
	var mat := material_override as ShaderMaterial
	mat.set_shader_parameter("reveal", 0.0)
	mat.set_shader_parameter("fade", 1.0)

	var tween := create_tween()
	tween.tween_property(mat, "shader_parameter/reveal", 1.0, 0.08)
	tween.tween_interval(0.15)
	tween.tween_property(mat, "shader_parameter/fade", 0.0, 0.25)
