extends Node3D

@export var vfx_scene: PackedScene
@export var pool_size: int = 12
@export var surface_offset: float = 0.05

@onready var _camera: Camera3D = $Camera3D
@onready var _spawn_marker: Marker3D = $SpawnMarker

var _pool: Array[GPUParticles3D] = []
var _cursor: int = 0
var _loaded_scene: PackedScene = null

func _ready() -> void:
	_rebuild_pool()

func _unhandled_input(event: InputEvent) -> void:
	# If you swapped vfx_scene in the Inspector while running
	if vfx_scene != _loaded_scene:
		_rebuild_pool()

	if event.is_action_pressed("ui_accept"): # Space / Enter
		spawn_at(_spawn_marker.global_position, Vector3.UP)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_spawn_at_mouse(event.position)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_reset_all()

func _rebuild_pool() -> void:
	for p in _pool:
		if is_instance_valid(p):
			p.queue_free()
	_pool.clear()
	_cursor = 0
	_loaded_scene = vfx_scene

	if vfx_scene == null:
		push_warning("VfxTestWorld: Assign a VFX PackedScene to 'vfx_scene' in the Inspector.")
		return

	for i in pool_size:
		var inst := vfx_scene.instantiate()
		var particles := inst as GPUParticles3D
		if particles == null:
			particles = inst.find_child("*", true, false) as GPUParticles3D
		if particles == null:
			push_error("VfxTestWorld: vfx_scene must be or contain a GPUParticles3D node.")
			inst.queue_free()
			return

		inst.top_level = true
		add_child(inst)
		particles.emitting = false
		_pool.append(particles)

func spawn_at(pos: Vector3, normal: Vector3 = Vector3.UP) -> void:
	if _pool.is_empty():
		return

	var p := _pool[_cursor]
	_cursor = (_cursor + 1) % _pool.size()

	p.global_position = pos + normal * surface_offset
	p.restart()
	p.emitting = true

func _spawn_at_mouse(screen_pos: Vector2) -> void:
	var origin := _camera.project_ray_origin(screen_pos)
	var dir := _camera.project_ray_normal(screen_pos)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 200.0)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)

	if hit.has("position"):
		spawn_at(hit["position"], hit["normal"])

func _reset_all() -> void:
	for p in _pool:
		p.emitting = false
