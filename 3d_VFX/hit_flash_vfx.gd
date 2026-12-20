extends Node3D

@onready var mesh: MeshInstance3D = $MeshInstance3D
var _flash_tween: Tween

func _ready() -> void:
	if mesh.material_override is ShaderMaterial:
		mesh.material_override = mesh.material_override.duplicate()
		
func trigger_hit(duration: float = 0.12) -> void:
	var mat := mesh.material_override as ShaderMaterial
	if mat == null:
		return
		
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()
		
	mat.set_shader_parameter("flash_amount", 1.0)
	_flash_tween = create_tween()
	_flash_tween.tween_method(
		func(val: float) -> void: 
			mat.set_shader_parameter("flash_amount", val), 1.0, 0.0, duration
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			trigger_hit()
