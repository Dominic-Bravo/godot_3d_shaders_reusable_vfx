extends MeshInstance3D

@export var duration := 0.5
@onready var dust: GPUParticles3D = $Dust

func _ready() -> void:
	# give each shockwave its own copy of the material
	material_override = material_override.duplicate()
	set_progress(0.0)
	dust.restart()

	var tween := create_tween()
	tween.tween_method(set_progress, 0.0, 1.0, duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# wait for both the ring and the dust, then remove
	await get_tree().create_timer(max(duration, dust.lifetime) + 0.1).timeout
	queue_free()

func set_progress(value: float) -> void:
	material_override.set_shader_parameter("progress", value)
	
	
#setup 
#const SHOCKWAVE := preload("res://shockwave.tscn")  # change to your path
#
#func spawn_shockwave() -> void:
#	var wave := SHOCKWAVE.instantiate()
#	get_parent().add_child(wave)
#	wave.global_position = global_position + Vector3(0, 0.05, 0)
